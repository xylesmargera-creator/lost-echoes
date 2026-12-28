shader_type canvas_item;
render_mode unshaded;

uniform sampler2D shard_texture : filter_linear, repeat_disable;
uniform vec4 glow_color : source_color;
uniform vec2 sample_scale;
uniform vec2 atlas_offset;
uniform vec2 atlas_scale;

float coverage(vec2 uv) {
    vec2 inset = min(uv, 1.0 - uv);
    float bounds = smoothstep(0.0, 0.018, min(inset.x, inset.y));
    return bounds * texture(shard_texture, atlas_offset + clamp(uv, 0.0, 1.0) * atlas_scale).a;
}

void fragment() {
    vec2 uv = (UV - 0.5) * sample_scale + 0.5;
    float energy = 0.0;
    for (int i = 0; i < 12; i++) {
        float angle = float(i) * TAU / 12.0;
        vec2 direction = vec2(cos(angle), sin(angle));
        energy += 0.23 * coverage(uv + direction * 0.05);
        energy += 0.13 * coverage(uv + direction * 0.11);
        energy += 0.07 * coverage(uv + direction * 0.18);
        energy += 0.03 * coverage(uv + direction * 0.27);
    }
    COLOR = vec4(glow_color.rgb, (1.0 - exp(-energy)) * glow_color.a);
}
