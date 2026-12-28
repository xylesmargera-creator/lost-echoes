shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float burn = 0.0;
float hash21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise21(vec2 p) {
    vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0)), f.x), f.y);
}
void fragment() {
    vec4 c = textureLod(screen_texture, SCREEN_UV, 0.0);
    if (c.a > 0.0001) { c.rgb /= c.a; }
    float field = UV.y + (noise21(UV * vec2(13.0, 21.0)) - 0.5) * 0.16
                       + (noise21(UV * vec2(41.0, 67.0)) - 0.5) * 0.055;
    float line = 1.12 - burn * 1.30;
    float burned = smoothstep(line - 0.028, line + 0.028, field);
    float edge = 1.0 - smoothstep(0.0, 0.075, abs(field - line));
    float core = 1.0 - smoothstep(0.0, 0.020, abs(field - line));
    c.rgb = mix(c.rgb, vec3(1.0, 0.20, 0.015), edge * 0.98);
    c.rgb += vec3(1.0, 0.55, 0.07) * edge * 0.48;
    c.rgb = mix(c.rgb, vec3(1.0, 0.90, 0.46), core * 0.78);
    c.a *= 1.0 - burned;
    COLOR = c;
}
