shader_type canvas_item;
render_mode unshaded;
uniform vec2 border[16];
uniform int count;
uniform vec2 pivot;
uniform vec2 tex;
uniform vec2 z_slope;
uniform vec2 gaze;
uniform vec2 lamp;
uniform float power;
uniform float turn;
uniform float raw;
uniform float span;
uniform float amount;
uniform float red;
uniform float phase;
varying vec3 homogeneous;
void vertex(){
    vec2 pos=UV*tex;
    float k=1./(1.-dot(pos-pivot,z_slope));
    homogeneous=vec3(pos*k,k);
}
void fragment(){
    vec2 pos=homogeneous.xy/homogeneous.z;
    vec2 xy=pos-pivot;
    float best=1.e10;
    vec2 n=vec2(0.);
    float course=0.;
    for(int i=0;i<count;i++){
        vec2 a=border[i];
        vec2 v=border[(i+1)%count]-a;
        vec2 ap=pos-a;
        float u=clamp(dot(ap,v)/dot(v,v),0.,1.);
        vec2 e=ap-v*u;
        float ds=dot(e,e);
        if(ds<best){
            best=ds;
            n=normalize(vec2(-v.y,v.x));
            course=u+float(i);
        }
    }
    float d=sqrt(max(0.,best))*span;
    float pace=dot(xy,vec2(.92,.44))*span;
    float arc=pace-turn;
    float dist=length(pos-lamp)*span;
    float pulse=exp(-dist*.012);
    float side=.5+.5*dot(n,normalize(vec2(.43+gaze.x*.57,-.65+gaze.y*.27)));
    float light=pow(abs(sin(course*2.63+phase+gaze.x*1.07)),7.);
    float edge=1.-smoothstep(.0,2.0,d);
    float inside=1.-smoothstep(1.,6.2,d);
    float bevel=exp(-abs(d-3.86)*1.7);
    float silver=.06+.21*side+.47*light+1.12*pulse;
    vec2 shift=vec2(gaze.x*12.,gaze.y*7.)/span;
    vec2 src=pos+shift*mix(.35*smoothstep(0.,58.,d),1.53,raw);
    src+=n*inside*(1.8+4.*raw)/span;
    vec3 world=texture(TEXTURE,src/tex).rgb;
    float gray=dot(world,vec3(.26,.64,.1));
    world=mix(world,vec3(gray)*vec3(.83,.93,1.08),.1+raw*.33);
    vec3 ice=vec3(.80,.89,1.);
    vec3 heat=vec3(.8,.025,.048);
    float sweep=exp(-abs(arc)*.018)+.7*exp(-abs(arc-69.)*.15);
    vec3 surface=world*power*(.90+.10*gaze.y+.13*gaze.x+smoothstep(0.,70.,d)*.19);
    surface+=ice*(.104*sweep+.048*pulse+.031*exp(-abs(arc+43.)*.16))*(.84+.16*light);
    surface*=1.-inside*(.42+.18*light);
    surface+=mix(ice,heat,red*.76)*(edge*silver+.15*inside*light+bevel*(.12+.37*pulse));
    surface+=ice*(.19+.83*pulse)*exp(-dist*.058);
    surface+=ice*(.073+.25*light)*exp(-abs(arc+24.)*.031)*inside;
    surface+=mix(ice,heat,red*.84)*.09*exp(-.066*d)*light;
    COLOR=vec4(surface,amount*COLOR.a);
}