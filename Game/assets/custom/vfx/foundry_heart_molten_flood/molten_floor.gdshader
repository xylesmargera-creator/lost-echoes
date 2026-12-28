shader_type canvas_item;
render_mode unshaded;

uniform vec2 origin = vec2(0.76, 0.5);
uniform float depth = 0.21;
uniform float age = 0.0;
uniform float radius = 0.0;
uniform float visibility = 0.0;
uniform float cooling = 0.0;

float hash21(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise21(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1, 0)), f.x),
        mix(hash21(i + vec2(0, 1)), hash21(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
    vec2 p = vec2(UV.x - origin.x, (UV.y - origin.y) * depth);
    float distance_to_source = length(p);
    vec2 direction = p / max(0.018, distance_to_source);
    vec2 drift = p * vec2(27.0, 20.0) - direction * age * (1.7 - cooling);
    float weave = noise21(drift * 0.90 + vec2(5.7, 8.1));
    float wrinkles = noise21(drift * 3.9 + vec2(weave * 3.2, 1.7));
    float uneven = (noise21(vec2(UV.x * 36.0, UV.y * 6.8) - direction * age * 0.34) - 0.44) * 0.034
        + (wrinkles - 0.5) * 0.015;
    float boundary = radius - distance_to_source + uneven;
    float liquid = smoothstep(-0.009, 0.007, boundary);
    float leading = exp(-abs(boundary) * 79.0);
    float transverse = 0.5 + 0.5 * sin(distance_to_source * 141.0 - age * 9.0 + weave * 4.2);
    float crust = noise21(drift * 1.47 + vec2(wrinkles * 0.82, weave * 1.63));
    float veins = 1.0 - smoothstep(0.059, 0.22, abs(crust - 0.56));
    float thin = 1.0 - smoothstep(0.056, 0.16, abs(wrinkles - 0.54));
    float heat = max(0.24 + veins * (0.48 + 0.25 * transverse), thin * weave * 0.51);
    heat = max(heat, leading * (0.87 + 0.12 * transverse));
    heat *= 1.0 - cooling * 0.78;
    vec3 cool_crust = vec3(0.28, 0.04, 0.012);
    vec3 red = mix(cool_crust, vec3(0.93, 0.16, 0.01), smoothstep(0.04, 0.43, heat));
    vec3 orange = mix(red, vec3(1.0, 0.47, 0.026), smoothstep(0.35, 0.75, heat));
    vec3 lava = mix(orange, vec3(1.0, 0.87, 0.28), smoothstep(0.65, 0.98, heat));
    float crust_island = smoothstep(0.76, 0.91, crust) * (1.0 - leading);
    lava = mix(lava, cool_crust, crust_island * (0.38 + cooling * 0.46));
    float floor_edge = smoothstep(0.0, 0.055, UV.y) * (1.0 - smoothstep(0.93, 1.0, UV.y));
    COLOR = vec4(lava, liquid * floor_edge * visibility * (0.83 + 0.16 * heat));
}

