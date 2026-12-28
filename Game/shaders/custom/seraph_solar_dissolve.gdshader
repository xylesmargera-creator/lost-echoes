shader_type canvas_item;

uniform float dissolve_progress : hint_range(0.0, 1.0) = 0.0;
varying vec4 item_tint;

void vertex() {
    item_tint = COLOR;
}

float hash_cell(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float soft_noise(vec2 p) {
    vec2 cell = floor(p);
    vec2 f = fract(p);
    vec2 blend = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash_cell(cell), hash_cell(cell + vec2(1.0, 0.0)), blend.x),
               mix(hash_cell(cell + vec2(0.0, 1.0)), hash_cell(cell + vec2(1.0, 1.0)), blend.x), blend.y);
}

void fragment() {
    vec4 source = texture(TEXTURE, UV) * item_tint;
    source.a = source.a < 0.03 ? 0.0 : (source.a > 0.97 ? 1.0 : source.a);
    float grains = soft_noise(UV * vec2(48.0, 32.0)) * 0.7 + soft_noise(UV * vec2(103.0, 71.0)) * 0.3;
    float threshold = mix(-0.08, 1.08, dissolve_progress);
    float edge = grains - threshold;
    float visible = smoothstep(-0.035, 0.035, edge);
    float rim = (1.0 - smoothstep(0.0, 0.09, abs(edge))) * dissolve_progress;
    COLOR = vec4(mix(source.rgb, vec3(1.0, 0.82, 0.35), rim), source.a * visible);
}
