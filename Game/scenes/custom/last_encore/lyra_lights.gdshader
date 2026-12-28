shader_type canvas_item;
render_mode unshaded;

uniform vec4 support : source_color;

// Keep the silhouettes and white cores. Tint both the bright tube and its
// spill from the same colour as the newly locked audience seat.
void fragment() {
    vec3 pixel = COLOR.rgb;
    float peak = max(pixel.r, max(pixel.g, pixel.b));
    float low = min(pixel.r, min(pixel.g, pixel.b));
    vec3 glow = mix(support.rgb * peak, vec3(peak), smoothstep(.60, .98, low));
    COLOR.rgb = mix(pixel, glow, smoothstep(.13, .33, peak));
}
