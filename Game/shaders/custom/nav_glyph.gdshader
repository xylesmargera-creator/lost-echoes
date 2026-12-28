shader_type canvas_item;
uniform float item_glow : hint_range(0.0, 1.0) = 0.0;
varying float glyph_y;
void vertex() { glyph_y=VERTEX.y; }
void fragment() {
    float fade=smoothstep(24.0,56.0,glyph_y);
    vec3 tint=mix(vec3(0.97,0.98,1.0),mix(vec3(0.60,0.72,1.0),vec3(0.66,0.55,0.91),smoothstep(40.0,58.0,glyph_y)),fade);
    vec3 amber=mix(vec3(1.0,0.92,0.48),vec3(1.0,0.55,0.14),fade);
    if (item_glow > 0.0) {
        tint=mix(tint,amber,0.66+0.34*item_glow) * (0.88+0.12*item_glow);
    }
    COLOR.rgb*=tint;
}
