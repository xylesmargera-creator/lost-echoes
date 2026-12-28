shader_type canvas_item;
render_mode unshaded;

// The mesh stores a common rest pivot per face, original atlas coordinates
// and per-face optical variation. Adjacent edges meet exactly at rest.
uniform vec2 span = vec2(1.0);
uniform vec2 direction = vec2(1.0,0.0);
uniform float progress;
varying vec3 side;
varying float pos;
varying vec3 state;
varying vec3 face_normal;
varying float projected;

float ease(float x){x=clamp(x,0.0,1.0);return x*x*(3.0-2.0*x);}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(vec2(c,s),vec2(-s,c));}
void vertex() {
    float corner = float(VERTEX_ID % 3);
    side = vec3(corner==0.0?1.0:0.0,corner==1.0?1.0:0.0,corner==2.0?1.0:0.0);
    vec2 texcoord=UV;
    vec2 pivot=VERTEX/span+0.5;
    vec4 seed=COLOR;
    COLOR=vec4(1.0);
    vec2 across=vec2(-direction.y,direction.x);
    vec2 p=pivot-0.5;
    float wave=dot(p,direction)+0.5;
    float delay=wave*0.145+seed.w*0.044;
    float out1=clamp((progress-0.044-delay)/0.285,0.0,1.0);
    float pull=ease((progress-0.355-0.084*seed.z-0.033*wave)/0.317);
    float away=(1.0-pow(1.0-out1,2.7))*(1.0-pull);
    float drift=sin(3.14159265*min(1.0,out1*0.48+0.52*pull));
    float tumble=away*(0.56+0.73*seed.y);
    float kick=sin((progress-0.864)*22.0)*smoothstep(0.825,0.872,progress)*(1.0-smoothstep(0.872,0.998,progress))*0.022;
    vec2 radial=normalize(p+0.025*direction);
    vec2 displacement=(direction*(0.082+0.115*seed.w)+radial*(0.119+seed.x*0.26))*away;
    displacement+=across*((0.026+0.13*seed.x)*(seed.y-0.52)*drift+0.098*pull*away);
    displacement.y-=0.088*drift+0.066*pull*away;
    vec3 v=vec3(texcoord-pivot,0.0);
    vec3 n=vec3(0.0,0.0,1.0);
    mat2 first=rot(tumble*(seed.x-0.5)*4.3);
    mat2 second=rot(tumble*(seed.w-0.55)*4.1);
    mat2 third=rot((0.22+0.35*pull+1.23*(seed.z-0.56))*tumble);
    v.yz=first*v.yz;n.yz=first*n.yz;
    v.xz=second*v.xz;n.xz=second*n.xz;
    v.xy=third*v.xy;n.xy=third*n.xy;
    float high=away*(seed.z-0.4)*0.43;
    VERTEX=(p+displacement+v.xy*(1.0-0.085*away))*span*(1.0+kick)/(1.0-(v.z+high)*0.35);
    face_normal=n;
    pos=dot(texcoord-0.5,direction)+0.5;
    state=vec3(away,seed.z,seed.w);
    projected=length(MODEL_MATRIX[1].xy)*span.y/1.5;
}
float G(float d,float w){return exp(-d*d/(w*w));}
void fragment(){
    float spread=state.x, depth=state.y;
    vec3 meters=side/max(fwidth(side),vec3(0.0001));
    float d=min(meters.x,min(meters.y,meters.z));
    float width=clamp(projected/135.0,0.68,1.93);
    float bevel=1.0-smoothstep(0.16,1.31*width,d);
    float edge=exp(-d/(width*3.48));
    float split=smoothstep(0.00,0.051,progress-0.135*pos);
    float burn=G(progress-0.103-0.131*pos,0.067);
    float fuse=G(progress-0.799-0.103*(1.0-pos),0.06);
    float end=1.0-smoothstep(0.858,0.997,progress);
    float lit=sin(progress*10.0+face_normal.x*3.5+state.y*12.0)*0.5+0.5;
    vec3 sun=vec3(1.0,0.823,0.485),frost=vec3(0.565,0.742,1.0);
    vec3 silver=mix(frost,sun,smoothstep(-0.4,0.65,face_normal.y+state.z-0.44));
    float refl=pow(abs(dot(face_normal,normalize(vec3(0.43,-0.29,0.83)))),24.0);
    vec4 c=texture(TEXTURE,UV);
    vec2 prism=face_normal.xy*spread*0.006;
    c.r=mix(c.r,texture(TEXTURE,UV+prism).r,spread);
    c.b=mix(c.b,texture(TEXTURE,UV-prism).b,spread);
    c.rgb*=1.0+spread*(-0.15+0.16*face_normal.z);
    c.rgb+=spread*(silver*(0.062+0.16*lit+0.25*refl)+vec3(0.024,0.012,0.05));
    float coat=(0.37+0.44*lit+0.28*depth)*spread;
    c.rgb+=silver*(bevel*(0.26+coat)+0.20*edge)*split*end;
    c.rgb+=mix(frost,sun,0.71)*(bevel*0.93+edge*0.50)*(burn+fuse)*end;
    c.rgb+=vec3(1.0,0.935,0.752)*(0.125*burn+0.132*fuse)*end;
    COLOR=c;
}
