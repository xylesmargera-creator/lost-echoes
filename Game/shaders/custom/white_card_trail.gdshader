shader_type canvas_item;
render_mode blend_add;
uniform float intensity : hint_range(0.0, 1.0) = 0.65;

// Preserve the original brush alpha and native line/particle tint/fade.
// Removing hue here also neutralizes the lightly pink imported inner brush.
varying vec4 trail_tint;

void vertex() {
    trail_tint = COLOR;
}

void fragment() {
    vec4 brush = texture(TEXTURE, UV);
    float value = max(brush.r, max(brush.g, brush.b));
    COLOR = vec4(vec3(value * intensity), brush.a) * trail_tint;
}
