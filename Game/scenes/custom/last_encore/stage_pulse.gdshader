shader_type canvas_item;
render_mode unshaded;

uniform float lift : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    // Lift midtones on the stage plate. Keep deep blacks and bright neon intact.
    vec3 base = COLOR.rgb;
    COLOR.rgb = base + 0.32 * lift * base * (vec3(1.0) - base);
}
