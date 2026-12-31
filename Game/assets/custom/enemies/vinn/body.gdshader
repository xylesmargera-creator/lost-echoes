shader_type canvas_item;
render_mode unshaded;
uniform vec2 center;
uniform vec4 boots;
uniform vec2 hair;
uniform vec2 motion;
uniform vec2 trail;
uniform float charge;
uniform float impact;
uniform float bend;
uniform float tilt;
uniform vec2 palm;
varying vec2 bind_pixel;
vec2 rotate(vec2 p,float a){float c=cos(a),s=sin(a);return mat2(vec2(c,s),vec2(-s,c))*p;}
void vertex(){
    vec2 p=VERTEX;
    bind_pixel=p;
    vec2 d=p-center;
    // Rigid boot islands. Blend leg rotations within the knees and hips.
    float split=mix(center.x+3.,(boots.x+boots.z)*.5,smoothstep(770.,1100.,p.y));
    bool rear=p.x>split;
    vec2 boot=rear ? boots.zw : boots.xy;
    vec2 target=rear ? vec2(177.5,2.) : vec2(-224.5,-5.);
    vec2 correction=target-(boot-center);
    vec2 knee=vec2(mix(boot.x,center.x,.35),966.);
    vec2 hip=vec2(center.x+(rear?87.:-87.),631.);
    vec2 joint=vec2(.51*correction.x+bend,.52*correction.y);
    // Keep the entire front and rear boots rigid below their cuffs.
    float lower=smoothstep(671.,788.,p.y);
    vec2 thigh=rotate(p-hip,-joint.x/338.)+hip;
    vec2 shin=rotate(p-knee,-(correction.x-joint.x)/335.)+knee+joint;
    vec2 leg=mix(thigh,shin,smoothstep(871.,1034.,p.y));
    d+=mix((leg-p)*lower,correction,smoothstep(1145.,1268.,p.y));
    float lean=1.-smoothstep(530.,875.,p.y);
    float rib=1.-smoothstep(410.,680.,p.y);
    vec2 pivot=vec2(center.x,630.);
    d+=motion*lean+(rotate(p-pivot,tilt)-(p-pivot))*rib;
    // Follow-through at the tips with fixed roots. No offset along the jaw or glasses.
    float ends=smoothstep(hair.x,hair.x+122.,p.x)*(1.-smoothstep(hair.y+28.,hair.y+96.,p.y));
    float hem=(1.-smoothstep(62.,168.,abs(p.y-492.)))*smoothstep(109.,185.,abs(p.x-center.x));
    d+=trail*(ends+.29*hem);
    VERTEX=d;
}
void fragment(){
    vec4 c=texture(TEXTURE,UV);
    float gain=exp(-length(bind_pixel-palm)/224.);
    vec3 bounced=vec3(1.,.026,.028)*charge*gain*(.35+c.r*.8);
    c.rgb+=bounced;
    c.rgb=mix(c.rgb,vec3(1.,.83,.72),impact*.64);
    COLOR=c;
}
