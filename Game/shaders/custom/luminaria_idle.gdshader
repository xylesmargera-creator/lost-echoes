// Luminaria idle. The mesh is bound in the original 3440 x 2016 sprite space.
// Frame 01 supplies the resting pose, frame 04 supplies the ivory shutters.
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D sealed_eyes : source_color, filter_linear, repeat_disable;
uniform float seconds = 0.0;
varying vec4 tint;

vec2 turn(vec2 p, vec2 about, float angle) {
    vec2 d = p - about;
    float c = cos(angle), s = sin(angle);
    return about + vec2(c*d.x - s*d.y, s*d.x + c*d.y);
}

// Hinge around the root in the image plane, then turn into depth. The roots
// carry less weight than the tips. The three vanes have different lever lengths.
vec2 hinge(vec2 p, vec2 root, float sweep, float depth, float resting) {
    vec2 q = turn(p, root, sweep);
    float z = (q.x - root.x) * (sin(resting + depth) - sin(resting));
    q.x = root.x + (q.x - root.x) * cos(resting + depth) / cos(resting);
    return root + (q-root) * (4900.0 / (4900.0 + z));
}

void vertex() {
    tint = COLOR;
    vec2 local = VERTEX - vec2(1720., 0.);
    float side = sign(local.x);
    vec2 p = vec2(abs(local.x),local.y);
    float u=p.x, y=p.y;
    float cycle=TAU*seconds/9.6;
    float beat=2.0*cycle;
    float lift=sin(beat-.40) + .105*sin(2.0*beat+.30);
    float breath=sin(beat+.06);
    float slow=sin(cycle-.35);
    float delay=beat - .16*side - .54*smoothstep(230.,1680.,u);
    float depth=sin(delay-.78);
    float spread=sin(delay+.33) + .14*sin(cycle+.65*side);
    float radius=smoothstep(209.,760.,u);

    // Silhouette separates at the roots. Orient the weights along the slopes
    // of the bone ridges so that the eyes stay embedded in the shell.
    float upper=1.-smoothstep(912.,1222.,y+.39*(u-700.));
    float bottom=smoothstep(1165.,1535.,y-.08*(u-720.));
    vec2 high=hinge(p,vec2(210.,1100.),-.042*spread,.035*depth,.22);
    vec2 outer=hinge(p,vec2(235.,1165.),-.023*sin(delay-.53),.046*sin(delay-.91),.26);
    vec2 low=hinge(p,vec2(236.,1220.),.026*sin(delay-.89),.037*sin(delay-1.42),.30);
    vec2 wing=mix(mix(outer,high,upper),low,bottom);
    vec2 d=radius*(wing-p);
    float strand=sin(delay-1.2-.0015*y+.42*side);
    float tendril=smoothstep(850.,1320.,u)*smoothstep(1370.,1840.,y);
    d+=tendril*vec2(10.0*strand,13.0*cos(delay-1.6));
    // Hair has a fixed crown, a delayed mid-length and a lighter curling end.
    float length_along=smoothstep(150.,740.,u);
    float hair=length_along*(1.-smoothstep(540.,845.,u))*
               smoothstep(855.,1060.,y)*(1.-smoothstep(1525.,1750.,y));
    float tail=beat-1.6*length_along-.003*(y-1160.)+.45*side;
    d+=hair*vec2(13.*sin(tail-.6),19.*sin(tail)+5.*sin(cycle+side));

    // Shoulder, elbow and wrist are separate links. Rotate distal joints
    // first so that the upper arm transports the complete chain.
    float lead=beat-.63+.17*side;
    float raise=sin(lead)+.18*sin(cycle-.48*side);
    vec2 hand=turn(p,vec2(652.,1730.),-.076*sin(lead-.53)-.009);
    vec2 fore=turn(mix(p,hand,smoothstep(570.,713.,u)),vec2(312.,1590.),-.066*raise-.015);
    vec2 arm=turn(mix(p,fore,smoothstep(1320.,1575.,y)),vec2(214.,1230.),-.022*sin(lead+.23));
    float along=smoothstep(315.,680.,u);
    float w_arm=smoothstep(115.,403.,u)*(1.-smoothstep(883.,1210.,u))
              * smoothstep(1150.+40.*along,1540.+145.*along,y);
    d=mix(d,arm-p,w_arm);

    // Tiny inclination above the neck, with the face, two eyes and bangs
    // kept rigid together. Keep the bottom of the torso behind the rift.
    float head=(1.-smoothstep(185.,384.,u))*(1.-smoothstep(1090.,1245.,y));
    vec2 neck=turn(local,vec2(0.,1145.),.013*sin(cycle+.32)-.004*sin(beat-.15));
    float chest=(1.-smoothstep(115.,338.,u))*smoothstep(1050.,1270.,y)*(1.-smoothstep(1510.,1740.,y));
    d+=chest*vec2(.013*u,-3.6)*breath;
    vec2 shift=vec2(6.*slow,-26.*lift-4.0*sin(cycle+.86));
    shift.y+=radius*(1.-w_arm)*6.*sin(delay-1.);
    shift.y-=head*4.*sin(beat-.81);
    VERTEX+=shift+vec2(d.x*side,d.y)+head*(neck-local);
}

// A fast leading edge, brief contact and a slower release. Waves travel
// in opposite directions on successive passes. Eyes on the face never blink.
float blink(float phase,float span) {
    return smoothstep(0.,.20*span,phase)*(1.-smoothstep(.31*span,.66*span,phase));
}
float shutter(vec2 p, vec2 center, vec2 size, float angle, float delay, float side) {
    vec2 v=p-center;
    if(abs(v.x)>size.x+12. || abs(v.y)>size.x+12.)return 0.;
    float t=mod(seconds,9.6);
    float f=max(blink(t-.81-delay-.16*side,1.),blink(t-6.37+delay+.19*side,.85));
    if(f<.001)return 0.;
    vec2 q=turn(v,vec2(0.),-angle)/size;
    float region=1.-smoothstep(.79,1.08,dot(q,q));
    // The upper plate covers slightly more of the aperture than the lower one.
    float gap=abs(q.y-.09*f)+.32*q.x*q.x;
    float edge=1.09-1.165*f;
    return region*smoothstep(edge-.043,edge+.043,gap);
}
void fragment() {
    vec2 p=UV*vec2(3440.,2016.);
    float side=step(1720.,p.x);
    p.x=min(p.x,3440.-p.x);
    vec4 art=texture(TEXTURE,UV);
    float seal=0.;
    if(p.y<1000.) {
        seal=max(seal,shutter(p,vec2(674.,348.),vec2(191.,94.),.78,.07,side));
        seal=max(seal,shutter(p,vec2(902.,497.),vec2(119.,66.),.62,.17,side));
        seal=max(seal,shutter(p,vec2(796.,590.),vec2(91.,42.),.62,.21,side));
        seal=max(seal,shutter(p,vec2(911.,728.),vec2(136.,60.),.63,.32,side));
        seal=max(seal,shutter(p,vec2(1102.,740.),vec2(216.,106.),.56,.40,side));
        seal=max(seal,shutter(p,vec2(1292.,917.),vec2(108.,52.),.65,.49,side));
    }
    if(p.y>780.) {
        seal=max(seal,shutter(p,vec2(518.,1001.),vec2(178.,90.),.56,.52,side));
        seal=max(seal,shutter(p,vec2(824.,1194.),vec2(104.,43.),-.18,.66,side));
        seal=max(seal,shutter(p,vec2(1007.,1291.),vec2(171.,65.),-.02,.72,side));
        seal=max(seal,shutter(p,vec2(555.,1422.),vec2(68.,38.),-.75,.78,side));
        seal=max(seal,shutter(p,vec2(532.,1529.),vec2(165.,80.),-.73,.87,side));
    }
    vec2 registration=vec2((side*2.-1.)*3.,-11.0);
    vec3 ivory=texture(sealed_eyes,UV+registration/vec2(3440.,2016.)).rgb;
    float a=art.a<.03?0.:(art.a>.97?1.:art.a);
    COLOR=vec4(mix(art.rgb,ivory,seal),a)*tint;
}
