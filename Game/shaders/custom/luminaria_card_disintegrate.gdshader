shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float progress = 0.0;

float hash21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise21(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0)), f.x), f.y);
}
void fragment() {
    vec4 c = textureLod(screen_texture, SCREEN_UV, 0.0);
    if (c.a > 0.0001) c.rgb /= c.a;
    float grain = noise21(UV * vec2(23.0, 31.0));
    float islands = noise21(UV * vec2(63.0, 81.0));
    float field = UV.y * 0.58 + grain * 0.31 + islands * 0.11;
    float threshold = progress * 1.30 - 0.15;
    float keep = smoothstep(threshold, threshold + 0.055, field);
    float edge = (1.0 - smoothstep(0.025, 0.13, abs(field - threshold))) * (1.0 - smoothstep(0.86, 1.0, progress));
    c.rgb = mix(c.rgb, vec3(0.25, 0.025, 0.43), edge * 0.72);
    c.rgb += vec3(0.58, 0.10, 0.85) * edge * 0.90;
    c.a *= keep;
    COLOR = c;
}
