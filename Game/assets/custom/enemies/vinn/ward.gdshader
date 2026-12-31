shader_type canvas_item;
render_mode unshaded;
uniform float time;
uniform float decay;
uniform float rebound;
uniform vec2 core;
uniform float size;
uniform float mass;
uniform float arc;
uniform float spread;
uniform float shock;
uniform float pulse;
uniform float life;
float gauss(float x){return exp(-x*x);}
float cut(vec2 n,float a){return .5+.5*dot(n,vec2(cos(a),sin(a)));}
float blade(float x,float w){return 1.-smoothstep(.0,max(.52,w),abs(x));}
void fragment(){
    vec2 p=UV*vec2(620.,560.)-vec2(310.,430.)-core;
    float r=length(p);
    vec2 n=p/max(.05,r);
    float a=atan(p.y,p.x+.00001);
    float f=time*60.;
    float d=r-size;
    vec3 ruby=vec3(1.,.017,.063);
    vec3 dark=vec3(.014,.002,.023);
    vec3 white=vec3(1.,.68,.56);
    float shade=clamp(r/max(size,.01),0.,1.);
    float contact=gauss((r-size+1.)/1.1);
    float spin=a-time*4.4;
    float lips=(.5+.5*cos(spin*2.+3.4*shade));
    float light=cut(n,1.31);
    float red=(.17+.59*light)*pow(shade,3.);
    vec3 orb=dark+ruby*(red+(.11+.70*lips)*gauss((shade-.80-.043*sin(spin*3.))/.052)+.76*contact);
    orb+=vec3(.75,.11,.08)*contact*light;
    float fill=mass*(1.-smoothstep(-.4,.4,d));
    // The mini singularity's black-red corona turns into a broken wavefront.
    float fissure=.45+.26*cos(a*3.+time*2.7)+.25*sin(a*7.-time*2.1);
    float arc_hot=pow(cut(n,3.54+.34*sin(2.4*time)),4.);
    float arc_cold=pow(cut(n,6.17+.35*sin(time*1.7)),6.);
    float fence=clamp(.05+.76*arc_hot+.66*arc_cold+.88*pulse,0.,1.);
    float breaks=smoothstep(.22,.62,fissure+.36*arc_hot);
    float strength=mix(1.,fence*(.22+.78*breaks),spread);
    float wobble=sin(5.*a+2.*time)*1.8+1.6*sin(3.*a-.8*time);
    float edge=d+wobble*spread;
    float line=blade(edge,1.45+1.2*arc_hot+2.9*pulse)*strength;
    float glow=gauss(edge/(5.2+6.*pulse))*.55+gauss(edge/18.)*.21;
    float shine=gauss((edge+8.+6.*sin(a*2.-time*2.1))/1.18)*smoothstep(.5,.91,fissure)*spread;
    float shell=(1.-smoothstep(-1.,0.,edge))*smoothstep(-36.,0.,edge)*(.32+.45*arc_hot)*spread;
    float wave=gauss((r-238.*smoothstep(82.,104.,f))/2.4)*gauss((f-93.)/6.)*(.25+.75*breaks);
    float slit=gauss(p.y/1.43)*gauss(p.x/170.)+gauss(p.x/2.)*gauss(p.y/44.);
    float hit=gauss((length(p+vec2(150.,34.))-470.*rebound)/4.)*exp(-5.*rebound)*smoothstep(-42.,-1.,-d);
    float ember=shock*(slit+.77*gauss(r/69.));
    float hot=line+.42*shine+ember+.9*hit+wave;
    vec3 col=mix(ruby,dark,.72*spread*shell);
    col=mix(col,orb,fill);
    col=mix(col,ruby,clamp(hot,0.,1.));
    col=mix(col,white,clamp(hot*(.18+.65*max(pulse,arc_hot))+.81*ember,0.,1.));
    float alpha=fill+hot+strength*(glow+shell)+arc*gauss(d/24.)*.21;
    alpha*=1.-smoothstep(.07,.53,decay+.12*sin(4.*a+time*3.)*step(0.,decay));
    COLOR=vec4(col,life*clamp(alpha,0.,1.));
}