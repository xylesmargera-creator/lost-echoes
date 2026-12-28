shader_type canvas_item;
render_mode unshaded;

// The reveal encodes the reflected light and the distance to the join in
// vertex color. The unbroken upper rectangle uses white, leaving it untouched.
varying vec2 glass;

void vertex() {
    glass = vec2(1.0) - COLOR.rg;
    COLOR.rgb = vec3(1.0);
}

void fragment() {
    float flight = glass.y;
    float glint = glass.x * smoothstep(0.0, 0.065, flight);
    vec3 shade = vec3(1.0, 1.0 - 0.22 * flight, 1.0 - 0.24 * flight);
    // Keep the sampled alpha. No reflection can extend past its shard.
    COLOR.rgb = mix(COLOR.rgb * shade, vec3(1.0, 0.90, 0.87), glint);
}
