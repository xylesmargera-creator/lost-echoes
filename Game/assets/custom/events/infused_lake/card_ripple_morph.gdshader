shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform sampler2D original_card : filter_linear, repeat_disable;
uniform sampler2D replacement_card : filter_linear, repeat_disable;
uniform float progress : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    float t = progress;
    vec2 p = UV;
    float crest_y = mix(-0.18, 1.18, t);
    float bend = 0.067 * sin(p.x * 8.0 - 5.0 * t) + 0.027 * sin(p.x * 17.0 + 8.0 * t);
    float distance_to_crest = p.y - crest_y + bend + 0.12 * (p.x - 0.5);
    float wake = distance_to_crest * 5.2;
    float strength = exp(-wake * wake) * smoothstep(0.0, 0.15, t) * (1.0 - smoothstep(0.84, 1.0, t));

    // The same refraction warps the portrait, the frame and its transparent outline.
    float horizontal = 0.069 * sin(distance_to_crest * 34.0 - t * 8.0) + 0.030 * sin(p.y * 19.0 - t * 5.0);
    float vertical = 0.044 * sin(p.x * 9.0 + distance_to_crest * 24.0 + t * 5.0);
    vec2 warped_uv = p + strength * vec2(horizontal, vertical);

    vec4 old_ink = texture(original_card, warped_uv);
    vec4 new_ink = texture(replacement_card, warped_uv);
    float changed = 1.0 - smoothstep(-0.039, 0.055, distance_to_crest);
    vec4 card = mix(old_ink, new_ink, changed);

    // Color the refracted ink along the wave without drawing beyond the card's alpha.
    float reflection = distance_to_crest * 34.0;
    float caustic = exp(-reflection * reflection) * strength;
    float shimmer = (0.62 + 0.38 * cos(p.x * 22.0 + p.y * 38.0 - t * 17.0)) * caustic;
    card.rgb = mix(card.rgb, vec3(0.54, 0.87, 1.0) * card.a, shimmer * 0.50);
    COLOR = card;
}
