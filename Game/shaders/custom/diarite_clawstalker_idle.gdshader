shader_type canvas_item;
render_mode unshaded;
uniform float seconds;
uniform vec2 design_size;
varying vec4 tint;
const float cycle = 6.28318530718;
vec2 hinge(vec2 v,vec2 origin,float rad) {
    vec2 p=v-origin;
    return origin+mat2(vec2(cos(rad),sin(rad)),vec2(-sin(rad),cos(rad)))*p;
}
// Eight seconds. Two unequal breaths and one quick pincer check.
void vertex(){
    tint=COLOR;
    vec2 p=VERTEX;
    float w=seconds*cycle/8.0;
    float inhale=sin(2.0*w-0.31)+0.085*sin(4.0*w-1.6);
    float gather=exp(-19.0*(1.0-cos(w-1.48)));
    float release=exp(-28.0*(1.0-cos(w-2.08)));
    float flex=exp(-5.3*(1.0-cos(w-4.45)));
    float drift=sin(w+.36);
    // Upper and lower halves meet at the joint just behind the gold tooth.
    float split=mix(671.0,581.0,smoothstep(164.0,335.0,p.x));
    split=mix(split,553.0,smoothstep(316.0,364.0,p.x));
    float jaw=smoothstep(split-23.0,split+18.0,p.y)*(1.0-smoothstep(380.0,436.0,p.x));
    float gape=-.058-.028*sin(2.0*w-.91)-.136*gather-.087*flex+.034*release;
    vec2 bone=mix(p,hinge(p,vec2(405.,556.),gape),jaw);
    float wrist=(1.0-smoothstep(433.,528.,p.x))*(1.0-smoothstep(702.,750.,p.y));
    // Keep an open channel between the front claw and leftmost planted foot.
    wrist*=1.0-smoothstep(440.,495.,p.x+max(0.,p.y-614.)*.53);
    vec2 hand=mix(bone,hinge(bone,vec2(451.,493.),.036*sin(2.*w-.9)+.052*gather-.031*release+.026*flex),wrist);
    float arm=(1.0-smoothstep(538.,588.,p.x))*(1.0-smoothstep(526.,613.,p.y)*smoothstep(448.,499.,p.x));
    arm*=1.0-smoothstep(696.,752.,p.y)*smoothstep(350.,450.,p.x);
    hand=mix(hand,hinge(hand,vec2(567.,493.),.067*sin(2.*w-.43)+.029*drift+.074*gather-.034*release),arm);
    // Carapace and all crystal tips share a single rigid transform.
    vec2 shell=hinge(hand,vec2(802.,455.),-.010*drift-.008*inhale+.006*gather);
    shell+=vec2(8.7*drift-5.*flex-4.*gather,-14.*inhale+2.7*drift+4.*release);
    float leg=smoothstep(417.,489.,p.x+max(0.,p.y-620.)*.59);
    float base=mix(528.,437.,smoothstep(645.,887.,p.x));
    float planted=smoothstep(base,799.,p.y)*leg;
    // Each knee flexes between the translating shoulder and the anchored toe.
    float knee=sin(3.14159265*planted);
    float away=mix(-1.,1.,smoothstep(746.,875.,p.x));
    VERTEX=mix(shell,p,planted)+vec2(away*knee*(-5.9*inhale+1.6*drift),knee*1.7*drift);
}
void fragment(){
    vec4 c=texture(TEXTURE,UV);
    vec2 p=UV*design_size;
    float w=seconds*cycle/8.0;
    vec2 eye=(p-vec2(626.5,443.5))/vec2(13.,10.);
    c.rgb+=vec3(.16,.095,.011)*exp(-dot(eye,eye))*(1.+sin(w*2.-.3));
    // Light runs only over already illuminated golden facets.
    float glint=exp(-pow(abs((p.x+.47*p.y-1010.)/94.-2.9*sin(w-.4)),2.));
    float amber=smoothstep(.15,.43,c.r-c.b)*smoothstep(.68,.92,c.g);
    c.rgb+=vec3(.043,.065,.09)*glint*amber*(1.-smoothstep(327.,456.,p.y));
    COLOR=tint*c;
}
