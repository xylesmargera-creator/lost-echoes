shader_type canvas_item;
render_mode unshaded;

// Coordinates are in the combat UI's reference pixels. Draw the rail, five
// individual glass lenses and the light spilling around them in a single pass.
uniform vec4 player_tint : source_color;
uniform vec4 idol_tint : source_color;
uniform int decided = 0;
uniform int player_bits = 0;
uniform bool requesting = false;
uniform bool mic_turn = false;
uniform int last_group = 0;
uniform float ignition : hint_range(0.0,1.0) = 0.0;
uniform float fury = 0.0;
uniform int hovered = -1;

float edge(float d) {
    return 1.0 - smoothstep(-0.95, 0.95, d);
}
float oval(vec2 p, vec2 radius) {
    float q = length(p/radius);
    return exp(-q*q);
}
vec4 over(vec4 dst, vec3 src, float coverage) {
    float a = clamp(coverage, 0.0, 1.0);
    return vec4(src*a + dst.rgb*(1.0-a), a + dst.a*(1.0-a));
}
void fragment() {
    vec2 p = UV * vec2(640.0,260.0) - vec2(320.0,62.0);
    vec2 a = abs(p);
    int seat = int(clamp(floor(p.x/106.0 + 2.5), 0.0, 4.0));
    vec2 q = p - vec2(float(seat-2)*106.0,0.0);
    float trans = smoothstep(.08*float(seat),.58+.08*float(seat),fury);
    float flare = 4.0*trans*(1.0-trans);
    vec2 h = abs(q);
    float facet = max(h.x+h.y,.94*max(h.x,h.y)+.22*min(h.x,h.y))*.88;
    float d = mix(length(q),facet,trans) - flare*4.0;
    bool lit = seat < decided;
    bool focus = (requesting && seat == decided) || (mic_turn && !lit);
    float flash = seat >= last_group && lit ? ignition : 0.0;
    float hover = seat == hovered ? 1.0 : 0.0;
    vec3 pearl = vec3(.95,.965,1.0);
    vec3 ink = vec3(.025,.014,.068);
    vec3 gold = vec3(1.0,.822,.47);
    vec3 tint = lit ? (((player_bits >> seat) & 1) == 1 ? player_tint.rgb : idol_tint.rgb) : pearl;
    vec4 c = vec4(0.0);
    // A soft recess keeps the request legible against bright stage art.
    if (requesting) {
        vec2 v = p-vec2(0.0,101.0);
        c = over(c,ink,oval(v,vec2(59.0,60.0))*.96);
        float wing = abs(v.x)-63.0;
        float cut = abs(v.y+2.0)-max(0.0,4.0-.12*wing);
        if (wing>0.0 && wing<36.0) {
            c = over(c,ink,edge(cut-2.0));
            c = over(c,vec3(.83,.78,.96),edge(cut)*(.83-wing*.021));
        }
    }
    // Tapered silver truss, dark enamel inlay and end caps.
    float rail = max(abs(p.y)-10.0,abs(p.y)+.42*(a.x-291.0));
    c = over(c,ink,edge(rail-3.0));
    c = over(c,mix(vec3(.29,.25,.43),pearl,.44+.41*cos(p.y*.45+3.1)),edge(rail));
    c = over(c,vec3(.095,.064,.175),edge(rail+2.5));
    c = over(c,vec3(.53,.44,.69),edge(rail+6.6)*.52);
    c = over(c,pearl,edge(abs(a.x-258.0)+a.y*.64-4.1)*.92);
    vec3 rim = focus ? gold : mix(vec3(.66,.62,.82),tint,lit ? .69 : .13);
    if (trans > 0.0) {
        float tip = max(abs(h.x-18.0+q.y*.09)-5.8-.13*q.y, abs(q.y+32.0)-14.0);
        float edgeLight = min(tip,max(abs(h.x-22.0)-7.2,abs(q.y+45.0)-1.4));
        c = over(c,ink,trans*edge(edgeLight-2.0));
        c = over(c,mix(pearl,tint,.42),trans*edge(edgeLight));
        c = over(c,ink,trans*edge(edgeLight+1.6));
        c = over(c,idol_tint.rgb,trans*edge(abs(p.y)-1.5)*edge(a.x-276.0)*.82);
    }
    // Die-cast housing, dark rubber seal and polished upper bevel.
    c = over(c,ink,edge(d-36.5));
    float bevel = .48 + .36*cos(atan(q.y,q.x)*2.0+1.6) - .21*q.y/36.0;
    c = over(c,mix(ink,rim,clamp(bevel+.16,0.0,1.0)),edge(d-33.8));
    c = over(c,mix(ink,rim,.14),edge(d-31.0));
    c = over(c,ink,edge(d-28.0));
    c = over(c,rim,edge(abs(d-27.0)-.86)*.87);
    if (focus || hover>0.0) {
        c = over(c,rim,edge(abs(d-33.0)-1.4)*.96);
    }
    // Raised lens. White unclaimed seats are soft, lit seats have coloured
    // cores, reflected light in the glass and a persistent halo.
    float core = oval(q-vec2(0.0,3.0),vec2(17.0,19.0));
    vec3 glass = mix(tint*(lit ? .42 : .59), tint, .12+.86*core);
    glass += tint*(.15*edge(abs(d-20.2)-1.4)+.04*cos(d*1.76));
    glass += vec3(.32)*oval(q-vec2(-7.0,-13.5),vec2(14.0,5.4));
    glass += vec3(.85)*oval(q-vec2(-9.0,-12.0),vec2(4.0,3.3));
    glass += vec3(.24)*oval(q-vec2(7.0,16.0),vec2(9.0,2.1));
    glass += trans*(.13*sign(q.x)*sign(q.y)*tint+vec3(.11)*edge(abs(h.x-h.y)-1.0));
    c = over(c,glass,edge(d-24.2));
    flash = max(flash,flare);
    float halo = oval(q, vec2(34.0))*(lit ? .72 : .17) + .19*hover*oval(q,vec2(37.0));
    float spill = max(0.0,1.0-smoothstep(38.0,53.0,abs(q.x)));
    halo *= spill;
    c.rgb += tint*halo*(.18+.75*smoothstep(21.0,32.0,d));
    c.a = max(c.a,halo);
    if (flash > 0.0) {
        vec2 u = p - vec2(float(seat-2)*106.0,0.0);
        float rays = oval(u,vec2(91.0,3.6)) + oval(u,vec2(4.6,54.0));
        float glare = flash * (.92*oval(u,vec2(46.0)) + .93*rays);
        c.rgb += mix(tint,pearl,.47)*glare;
        c.a = max(c.a,min(1.0,glare));
    }
    COLOR = vec4(c.rgb/max(.001,c.a),c.a);
}
