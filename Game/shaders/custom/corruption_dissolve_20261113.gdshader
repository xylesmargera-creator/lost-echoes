shader_type canvas_item;

uniform float dissolve_progress : hint_range(0.0, 1.0) = 0.0;

float hash21(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float value_noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
    vec4 source = texture(TEXTURE, UV) * COLOR;
    float n = value_noise(UV * 32.0) * 0.7 + value_noise(UV * 67.0 + vec2(4.1, 9.7)) * 0.3;
    float edge = dissolve_progress * 1.35 - 0.17;
    float keep = smoothstep(edge - 0.045, edge + 0.045, n);
    float rim = (1.0 - smoothstep(0.015, 0.09, abs(n - edge))) * step(0.003, dissolve_progress);
    vec3 rgb = mix(source.rgb, vec3(0.72, 0.20, 1.0), rim * 0.85);
    COLOR = vec4(rgb, source.a * max(keep, rim * 0.3));
}
