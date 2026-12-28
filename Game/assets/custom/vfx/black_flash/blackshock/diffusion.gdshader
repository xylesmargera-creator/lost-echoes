shader_type canvas_item;
render_mode unshaded;

uniform vec4 tint : source_color = vec4(.73, .31, 1.0, 1.0);
uniform float spread = .07;
varying float echo_opacity;

void vertex() {
    echo_opacity = COLOR.a;
}

void fragment() {
    float haze = 0.0;
    for (int i = -4; i <= 4; i++) {
        float tap = float(i) / 4.0;
        float x = UV.x + spread * tap;
        float inside = step(0.0, x) * step(x, 1.0);
        haze += texture(TEXTURE, vec2(clamp(x, 0.0, 1.0), UV.y)).a * (1.0 - .68 * abs(tap)) * inside;
    }
    vec4 source = texture(TEXTURE, UV);
    // Keep detail in the interior of a launch echo; gold only catches its edge.
    float rim = (1.0 - source.a) * .32;
    vec3 dyed = mix(source.rgb * tint.rgb, tint.rgb * .72, .44 + rim);
    float opacity = mix(1.0, .66, smoothstep(.55, .81, tint.g));
    COLOR = vec4(dyed, echo_opacity * tint.a * min(1.0, haze * .20) * opacity);
}
