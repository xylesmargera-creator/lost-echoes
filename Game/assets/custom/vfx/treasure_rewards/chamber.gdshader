shader_type canvas_item;
render_mode unshaded;
uniform float t;
uniform float h;
uniform float a;
uniform float b;
uniform vec4 tint:source_color;
uniform float tail;
uniform float lip;
float g(float q){return exp(-q*q);}
float beam(float k,float vel,float lane){
    float x=lane*k+vel*t;
    float w=sin(x)+sin(1.63*x+1.02)+.45*sin(4.41*x-vel*t);
    return smoothstep(.18,2.1,w);
}
void fragment(){
    vec2 p=UV*vec2(1920.,1080.);
    p.x-=960.;
    vec2 c=p-vec2(0.,382.);
    float x=p.x;
    float y=lip-p.y;
    float open=smoothstep(1.05,1.43,t);
    float show=open*(smoothstep(.75,1.66,tail));
    float held=smoothstep(.03,.46,a)*(1.-smoothstep(.0,.35,b));
    float pre=smoothstep(-.30,.025,a);
    float pulse=g((a-.08)*5.5);
    float pop=g((h-.016)*8.);
    float halo=g(length(c/vec2(440.,355.)));
    float vignette=smoothstep(.4,1.45,length(UV*2.-1.));
    float under=g(x/357.)*(g((p.y-98.)/125.)+.97*g((p.y-698.)/208.));
    float dark=.09+.16*vignette+show*(.16+.19*vignette+.27*halo+.45*under);
    float cone=y+68.;
    float u=x/max(1.,cone+275.);
    float lanes=.10+.40*beam(27.,2.,u)+.29*beam(53.,-2.85,u)+.21*beam(143.,1.4,u);
    float limit=1.-smoothstep(300.+.2*y,390.+.5*y,abs(x));
    float shaft=lanes*max(0.,1.-y*.00135)*g(u*1.35)*smoothstep(-2.,32.,y)*limit;
    float mouth=g(x/285.)*g((y-15.)/39.)*(1.-smoothstep(309.,362.,abs(x)))*smoothstep(-2.,5.,y);
    float splash=g(x/330.)*g(y/98.);
    float bounce=g((abs(x)-461.)/339.)*g((y+83.)/79.);
    float seam=g((y-15.)/5.)*(1.-smoothstep(306.,371.,abs(x)))*g((t-.815)*11.);
    float intensity=.31+.44*pre+.46*pulse+.19*pop-.36*smoothstep(.0,.33,b);
    float tilt=atan(c.y,c.x+.0001);
    float rays=(.47*beam(6.,-1.6,tilt)+.53*beam(13.,2.05,tilt))*smoothstep(45.,122.,length(c))*g(length(c)/321.);
    vec3 hue=tint.rgb;
    vec3 light=(show*intensity)*(hue*(shaft*(.60+pulse*.89)+.46*splash+.27*bounce+mouth)+vec3(1.,.92,.76)*(.53*mouth+.065*splash));
    light+=vec3(1.,.58,.12)*seam;
    light+=(hue*halo*.27+mix(hue,vec3(1.),.14)*rays*(.36+.7*pop))*held;
    light+=(hue*.56+vec3(.39))*pop*halo;
    light*=1.-.77*under*held;
    light*=1.-.74*g(x/292.)*(1.-smoothstep(145.,280.,p.y))*held;
    float opacity=clamp(dark+max(max(light.r,light.g),light.b)*.55,.14,1.);
    COLOR=vec4((vec3(.015,.012,.055)*dark+light)/opacity,opacity);
}
