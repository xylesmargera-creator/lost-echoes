shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;

uniform float t;
uniform float lead;
uniform float clamp_force;
uniform float sting;
uniform float eye_wake;
uniform float fall;
uniform float thread;
varying float arc;
varying float phase;
varying float thickness;
varying vec3 world_n;
varying vec3 local_p;
varying float spin;
varying float tip;

// Radians along a loop in a tilted plane. The tip swings wide until it has
// cleared the shield. The base is still behind the sphere during the catch.
vec3 spine(float q){
    float far_e=1.-clamp_force;
    float wave=sin(q*2.7-t*5.4)*far_e;
    float r=185.+far_e*(30.+14.*cos(q*2.1-.4)+10.*wave)+4.*sin(4.*q-t*6.);
    float c=cos(q);
    float s=sin(q);
    float nod=smoothstep(-1.3,-.08,q)*(1.-smoothstep(.2,1.52,q));
    float high=far_e*nod*(47.+32.*cos(t*5.8+q));
    float tilt=.56+.07*cos(q+.75)+.095*far_e*sin(q*2.-t*3.);
    vec3 loc=vec3(-r*c,r*(-tilt*s+.222*c+.04+.047*sin(3.*q-t*3.4))+high,r*sqrt(1.-tilt*tilt)*s);
    loc.y+=28.*sin(2.4*q+1.)*far_e;
    loc.z+=19.*cos(q*1.35);
    loc.x-=30.*far_e*nod;
    return loc;
}
float shape(float q, float ang,float u) {
    float crest=ang*5.+q*7.5+.68*sin(q*6.2+ang);
    return 1.+.063*cos(crest)+.027*sin(3.*ang-q*4.5)+.026*sin(ang*8.+q*14.);
}
void vertex(){
    float s=(lead+1.49)*UV.x;
    float q=lead-s;
    vec3 p=spine(q);
    vec3 tang=normalize(spine(q+.004)-spine(q-.004));
    vec3 side=normalize(cross(tang,vec3(0.,0.,1.)));
    vec3 face=normalize(cross(side,tang));
    float ang=(UV.y-.5)*TAU;
    float taper=pow(smoothstep(.0,1.02,s),.42)*smoothstep(-1.49,-.50,q);
    float channel=.24*sin(s*3.37-t*1.7)+.21*cos(s*5.-.7);
    float radius=taper*(35.+3.35*sin(2.6*s-2.8*t)+4.8*clamp_force+3.*sting);
    float bias=sin(PI*smoothstep(0.,.78,s));
    p+=side*15.*bias*sin(q*2.5+t*2.)*(1.-clamp_force);
    float twist=s*3.1+.36*sin(s*6.3-2.*t)-t*.75;
    if(thread>0.){
        float theta=thread*2.1+twist;
        float offset=radius*(.88+.11*smoothstep(.1,.6,s))+
            (6.+5.*sin(.75*s+t))*sin(s*2.+thread+2.*t)*taper*(1.-clamp_force*.87);
        p+=offset*(side*sin(theta)+face*cos(theta));
        radius*=.104+.055*cos(.5*thread+s*6.);
    }
    vec3 norm=face*cos(ang)+side*sin(ang);
    float edge=radius*shape(s,ang,twist);
    VERTEX=p+norm*edge;
    local_p=VERTEX;
    world_n=(MODELVIEW_MATRIX*vec4(norm,0.)).xyz;
    phase=ang;
    arc=s;
    spin=channel;
    thickness=taper;
    tip=q;
}

float sat(float v){return clamp(v,0.,1.);}
float gauss(float v){return exp(-v*v);}
void fragment(){
    vec3 n=normalize(world_n);
    float s=arc;
    float v=phase;
    float x=(fract(s/.895-.26)-.5)*2.;
    float wink=.07+.93*smoothstep(.0,.36,eye_wake+.19*cos(s*1.5));
    float y=v-spin-.18*x;
    float eye_y=y/wink;
    float cap=clamp(1.-abs(x)*1.32,0.,1.);
    float socket=abs(eye_y)-.47*pow(cap,.84)*(1.+.22*cos(PI*x))+.31*max(0.,abs(x)-.77);
    float h=v+.62*sin(s*3.16-1.6)+.072*sin(12.*s+2.*v+3.*t);
    float u=1.36*h+s*2.8-.45*t+.36*sin(4.7*s-v);
    float wrinkle=v*2.55-s*3.2-.66*sin(s*5.+v);
    float slope=sin(u*3.4+.24*sin(u*6.));
    float shell=abs(slope);
    float line=wrinkle+sin(7.*s-2.*v)*.51;
    float bump=.5+.5*cos(line*4.);
    float z=clamp(abs(n.z),.0,1.);
    float light=sat(.29+.50*n.y-.08*n.x+.39*z+.16*bump);
    float cut=smoothstep(.03,.065,socket);
    float muscle=.5+.5*sin(u*3.4+1.);
    float recess=1.-smoothstep(.06,.32,shell);
    vec3 ink=vec3(.039,.008,.087);
    vec3 base=mix(vec3(.09,.012,.22),vec3(.49,.117,.86),light*light);
    base+=vec3(.34,.18,.39)*gauss((slope-.16)*6.)*light;
    float shade=clamp(.24+.65*light+.11*sin(line*4.)+.06*cos(24.*u)+.09*muscle-.15*recess,0.,1.);
    vec3 plate=mix(vec3(.132,.043,.245),vec3(.77,.595,.86),smoothstep(.25,.87,shade));
    plate=mix(plate,vec3(1.,.94,.949),smoothstep(.775,.98,shade));
    plate+=vec3(.097,.083,.061)*smoothstep(.7,.82,bump);
    float ribbon=smoothstep(.23,.275,shell);
    vec3 col=mix(base,plate,ribbon);
    col=mix(col,ink,.68*gauss((shell-.243)*24.));
    col+=vec3(.29,.295,.26)*gauss((shell-.332)*21.);
    col*=.88+.12*smoothstep(.066,.155,abs(cos(11.*u+.45*sin(5.*line))));
    col=mix(col,plate,(1.-smoothstep(.12,.29,socket))*.64);
    col=mix(col,ink,(1.-smoothstep(.01,.05,socket))*.91);
    float radius=length(vec2(x*3.47,eye_y*2.18));
    vec3 sclera=mix(vec3(.038,.002,.071),vec3(.32,.021,.63),gauss(eye_y*4.));
    vec3 iris=mix(vec3(.95,.40,1.),vec3(.37,.005,.76),smoothstep(.13,.825,radius));
    iris+=vec3(.25,.17,.42)*gauss((radius-.72)*9.);
    iris+=vec3(.25,.06,.12)*sin(atan(eye_y,x+.0001)*17.)*.42;
    vec3 eye=mix(sclera,iris,1.-smoothstep(.9,1.,radius));
    eye=mix(eye,vec3(.022,.002,.044),1.-smoothstep(.039,.062,abs(x)+eye_y*eye_y*.297));
    eye+=vec3(1.)*gauss(length(vec2(x+.082,eye_y+.155))*10.);
    if(thread<.5){
        col=mix(col,eye,(1.-smoothstep(-.072,-.025,socket))*smoothstep(.34,.63,s));
        col+=vec3(.42,.075,.65)*gauss(radius*1.24)*(sting+.32)*wink;
        col+=vec3(.49,.295,.58)*gauss((socket-.083)*28.);
    }else{
        col=mix(vec3(.27,.064,.53),vec3(1.,.92,1.),smoothstep(.22,.92,light));
    }
    col=mix(ink,col,smoothstep(.015,.39,z));
    col+=vec3(.6,.11,.99)*pow(1.-z,3.)*smoothstep(.0,.16,z);
    col*=.59+.41*smoothstep(-160.,100.,local_p.z);
    col*=.73+.27*smoothstep(-.64,.35,tip);
    col+=vec3(.22,.094,.36)*sting*(.31+.69*z);
    col+=vec3(.37,.17,.63)*smoothstep(.3,.9,fall);
    // The approved Compatibility palette is in display space. Forward+
    // applies its own output transform, so convert the finished color once.
    vec3 srgb = max(col,vec3(0.));
    ALBEDO = OUTPUT_IS_SRGB ? srgb : mix(srgb / 12.92, pow((srgb + .055) / 1.055, vec3(2.4)), step(vec3(.04045), srgb));
}
