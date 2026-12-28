shader_type canvas_item;
render_mode blend_add;

uniform float width = 0.0;
uniform float intensity = 0.32;
uniform float softness = 1.0;

void fragment() {
    float distance_alpha = texture(TEXTURE, UV).a;
    float feather = width <= 0.0 ? 0.0 : smoothstep(1.0 - width, 1.0 - width + width * softness, distance_alpha);
    COLOR = vec4(COLOR.rgb, feather * COLOR.a * intensity);
}
