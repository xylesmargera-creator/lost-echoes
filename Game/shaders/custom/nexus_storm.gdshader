shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

// World pixels relative to the island. The two-channel field contains the
// approved noise function and the soft union of the two cloud paths.
uniform sampler2D field_tex : filter_linear_mipmap,repeat_enable;
uniform float elapsed=0.;
uniform vec4 bolt=vec4(-86.,-147.,-290.,-151.);
uniform vec4 afterglow=vec4(-86.,-147.,-290.,-151.);
uniform vec4 timing=vec4(-5.,1.,-5.,1.);
varying vec2 world_point;
varying vec2 bulk;
varying vec2 current;
varying vec2 folds;
varying flat vec2 flow;
float cloud(vec2 p) {
    return texture(field_tex,(p+vec2(24.,35.))/72.).r;
}
float hash21(vec2 p) {
    vec3 x=fract(p.xyx*vec3(.1031,.1030,.0973));
    x+=dot(x,x.yzx+33.33);
    return fract((x.x+x.y)*x.z);
}
float neb(vec2 p) {
    vec2 i=floor(p);
    vec2 f=fract(p);
    vec2 w=f*f*f*(f*(f*6.-15.)+10.);
    return mix(mix(hash21(i),hash21(i+vec2(1.,0.)),w.x),
               mix(hash21(i+vec2(0.,1.)),hash21(i+vec2(1.)),w.x),w.y);
}
mat2 spin(float a){
    vec2 v=vec2(cos(a),sin(a));
    return mat2(v,vec2(-v.y,v.x));
}

// Short paths inside the cloud, with an illuminated volume either side.
// The smaller branches leave the main channel at its actual displaced point.
float shift_y(float x,float seed) {
    return 32.*(neb(vec2(5.1*x,seed))-.5)
        +16.*(neb(vec2(11.9*x,seed+7.13))-.5)
        +8.5*(neb(vec2(23.1*x,seed+33.))-.5)
        +5.*(neb(vec2(46.3*x,seed-5.3))-.5)
        +2.6*(neb(vec2(92.6*x,seed+2.6))-.5);
}
float arc(vec2 v,float width,float scale,float seed) {
    float x=v.x/width;
    float y=abs(v.y-shift_y(x,seed)*scale);
    float taper=smoothstep(.01,.21,x)*(1.-smoothstep(.76,1.,x));
    return taper*(.91*exp(-y*1.07/scale)+.33*exp(-y*.21)+.073*exp(-y*.031));
}
vec2 discharge(vec2 p,vec2 a,vec2 b,float age,float seed) {
    if(age<-.64||age>1.3)return vec2(0.);
    vec2 h=normalize(b-a);
    float size=length(b-a);
    vec2 v=vec2(dot(p-a,h),dot(p-a,vec2(-h.y,h.x)));
    float fork=step(.16,age);
    float z=seed+fork*2.37;
    float glow=exp(-abs(age)*5.8)+.75*exp(-abs(age-.216)*7.)+.22*exp(-abs(age+.21)*6.);
    vec2 loc=(v-vec2(size*(.42+.2*fork),0.))/vec2(110.,73.);
    float flash=glow*exp(-dot(loc,loc));
    float strength=exp(-abs(age)*16.)+.63*exp(-abs(age-.216)*12.);
    if(strength<.012 || abs(v.y)>102. || v.x<0. || v.x>size)
        return vec2(0.,flash);
    vec2 r=spin(-.48)*(v-vec2(.34*size,shift_y(.34,z)));
    r.y+=.67*shift_y(0.,z+40.);
    vec2 s=spin(.64)*(v-vec2(.58*size,shift_y(.58,z)));
    s.y+=.49*shift_y(0.,z+24.);
    float threads=arc(v,size,1.,z)+.65*arc(r,.44*size,.67,z+40.)+.53*arc(s,.37*size,.49,z+24.);
    return vec2(strength*threads,flash);
}

void vertex(){
    world_point=(UV-.5)*vec2(1180.,800.);
    vec2 gyre=(world_point+vec2(89.,5.))*vec2(.74,1.08);
    bulk=spin(.048*elapsed)*gyre;
    current=spin(.096*elapsed)*gyre;
    folds=spin(.128*elapsed)*gyre;
    // Bounded advection keeps long sessions in the same noise field.
    flow=vec2(60.*sin(elapsed/60.),smoothstep(.0,.56,elapsed));
}

void fragment(){
    vec2 p=world_point;
    float t=flow.x;
    vec2 q=bulk, v=current, f=folds;
    float a=cloud(.0098*q+vec2(33.7,12.85)+vec2(-.029,.018)*t);
    float b=cloud(.0127*v+vec2(-9.72,7.33)+.97*a+vec2(.016,.03)*t);
    vec2 bias=vec2(a,b)-.5;
    float c=cloud(.019*v+vec2(7.7,-6.5)+bias*2.46+vec2(.029,-.012)*t);
    float d=cloud(.034*f+vec2(c,a)*2.46+vec2(18.,-7.)-.043*t);
    float e=cloud(.074*f+vec2(b,d)*1.61+vec2(.071,-.034)*t);
    float twist=.69*(c-.5)+.39*(d-.52)+.18*(e-.5);
    vec2 winds=p+93.*bias+vec2(twist,-twist)*47.;
    float rim=textureLod(field_tex,.5+winds/vec2(1536.,1110.),0.).g;
    float mass=pow(rim,2.075);
    float border=(1.-smoothstep(508.,588.,abs(p.x)))*(1.-smoothstep(283.,396.,abs(p.y)));
    float eye=smoothstep(89.,155.,length(p*vec2(.98,1.10)));
    float label=1.-.78*exp(-dot((p-vec2(0.,118.))/vec2(96.,54.),(p-vec2(0.,118.))/vec2(96.,54.)));
    float fade=flow.y*eye*label*border;
    float plume=.38*a+.75*b+.78*c+.52*d+.28*e;
    float opacity=smoothstep(.65,1.66,plume);
    float knots=pow(max(0.,plume-.76),2.12);
    float lace=pow(1.-clamp(abs(.53-c+.34*(d-.52)+.28*(e-.46)),0.,1.),8.);
    float dark=smoothstep(.42,.79,.78*(1.-c)+.47*a-.27*(e-.4));
    float fold=smoothstep(.36,.79,.57*(1.-a)+.41*(1.-b)+.35*(d-.45));
    float curl=smoothstep(.24,.79,b+.41*twist);
    float glow=mix(.40,1.22,curl);
    vec2 spark=discharge(p,bolt.xy,bolt.zw,elapsed-timing.x,timing.y);
    spark+=discharge(p,afterglow.xy,afterglow.zw,elapsed-timing.z,timing.w);
    vec3 violet=vec3(.358,.140,.623);
    vec3 plum=vec3(.204,.057,.345);
    vec3 dusk=vec3(.033,.077,.219);
    vec3 iris=vec3(.695,.383,.997);
    vec3 colour=mix(plum,violet,.34+.61*lace);
    // Low ash and navy haze behind softly lit ridges.
    float hollow=smoothstep(.22,.80,.62*dark+.34*fold+.20*(1.-curl));
    float soot=(.16+.31*fold+.38*dark)*(.46+.54*opacity);
    float alpha=.12*rim+mass*soot;
    vec3 shade=mix(vec3(.006,.003,.014),dusk,.63*fold*(1.-dark*.72));
    vec3 vapor=shade*alpha+colour*rim*.136*opacity;
    vapor+=colour*mass*glow*(.118+.39*knots+.16*lace)*(.97-.55*dark);
    vapor+=iris*knots*mass*lace*.126*(1.-dark);
    // Navy in the troughs only. Leave the high, thunderlit folds violet.
    vapor*=mix(vec3(1.),vec3(.50,.64,.78),hollow);
    vapor+=vec3(.017,.036,.101)*rim*fold*(1.-hollow)*(.45+.51*lace);
    vapor+=mix(violet,iris,.43)*spark.y*rim*(.23+knots*.60+lace*.21);
    vapor+=vec3(.78,.57,1.)*spark.x*min(1.,rim*1.69)*(.88-.3*dark);
    COLOR=vec4(vapor*fade,clamp(fade*alpha,.0,1.));
}
