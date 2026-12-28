shader_type canvas_item;
render_mode unshaded;
uniform vec4 tint : source_color;
uniform bool active = false;
void fragment() {
    // Soft energy spill beyond the existing aperture; it never intercepts input.
    vec2 pixel = UV * vec2(276.0, 48.0);
    vec2 d = max(abs(pixel - vec2(138.0, 24.0)) - vec2(115.0, 5.0), vec2(0.0));
    float halo = exp(-length(d) * 0.13);
    float pulse = 0.78 + 0.22 * sin(TIME * 2.0);
    COLOR = vec4(mix(tint.rgb, vec3(1.0), 0.28), active ? halo * 0.75 * pulse : 0.0) * COLOR;
}
