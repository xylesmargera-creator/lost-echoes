shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform vec4 shadow_tint : source_color;
uniform vec4 face_tint : source_color;
uniform vec4 bevel_tint : source_color;
varying float turn;
varying float cut;
varying float opacity;

void vertex() {
    float index = float(INSTANCE_ID);
    cut = fract(index * 0.618034 + 0.21);
    turn = TIME * (1.1 + 0.7 * cut) + index * 2.4 + INSTANCE_CUSTOM.x;
    opacity = COLOR.a;
}

float edge_distance(vec2 p, vec2 a, vec2 b) {
    vec2 side = normalize(b - a);
    vec2 v = p - a;
    return side.x * v.y - side.y * v.x;
}

void fragment() {
    // Foreshorten each splinter as it rolls from broad face to narrow edge.
    vec2 p = UV;
    p.x = (p.x - 0.5) / (0.28 + 0.72 * abs(cos(turn))) + 0.5;
    vec2 a = vec2(0.13 + cut * 0.20, 0.97);
    vec2 b = vec2(0.15, 0.31 + cut * 0.19);
    vec2 c = vec2(0.85 - cut * 0.16, 0.03);
    vec2 d = vec2(0.81 - cut * 0.09, 0.57 + cut * 0.17);
    float bc = edge_distance(p,b,c);
    float cd = edge_distance(p,c,d);
    float interior = min(min(edge_distance(p,a,b),bc),min(cd,edge_distance(p,d,a)));
    float aa = max(fwidth(interior) * 0.55,0.001);
    float coverage = smoothstep(-aa,aa,interior);

    float split = edge_distance(p,a,c);
    float facet = smoothstep(-aa,aa,split);
    float facing = 0.5 + 0.5 * cos(turn + 0.6);
    float value = mix(0.10 + 0.36 * (1.0-facing),0.38 + 0.62 * facing,facet);
    vec3 glass = mix(shadow_tint.rgb,face_tint.rgb,value);
    // Opposite faces catch a narrow reflection at different angles.
    float flash = abs(p.y - p.x * 0.42 - 0.25 - sin(turn + facet*1.6));
    float reflection = 1.0-smoothstep(0.025,0.05+aa,flash);
    float bevel = 1.0-smoothstep(0.018,0.045+aa,min(bc,cd));
    float light = max(reflection*0.89,bevel*(0.68+0.32*facing));
    COLOR = vec4(mix(glass,bevel_tint.rgb,light),coverage*opacity);
}
