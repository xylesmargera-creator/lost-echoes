shader_type canvas_item;
render_mode unshaded;

uniform vec2 panel_size = vec2(79.0);
uniform vec4 rarity_color : source_color = vec4(1.0);

void fragment() {
    vec2 pixel = UV * panel_size;
    float edge = min(min(pixel.x, pixel.y), min(panel_size.x - pixel.x, panel_size.y - pixel.y));
    // Blend the four edge glows smoothly at corners. A minimum-distance ramp
    // makes diagonal ridges that resemble a thick bevel inside the square.
    vec2 nearest = min(pixel, panel_size - pixel);
    float reach = min(panel_size.x, panel_size.y) * 0.16;
    vec2 glow = exp(-pow(nearest / reach, vec2(2.0)));
    float inward = 1.0 - (1.0 - glow.x) * (1.0 - glow.y);
    // A restrained outer edge and a continuous inward fade. No inset outline,
    // concentric rectangles or colour wash over the separate item artwork.
    float border = 1.0 - smoothstep(0.75, 1.5, edge);
    float opacity = max(0.50 * inward, 0.80 * border);
    COLOR = vec4(rarity_color.rgb, rarity_color.a * opacity) * COLOR;
}
