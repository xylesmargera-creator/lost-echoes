shader_type canvas_item;

uniform vec2 direction = vec2(1.0, 0.0);
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform bool forming = false;
varying vec4 artwork_tint;

void vertex() {
    artwork_tint = COLOR;
}

void fragment() {
    vec2 across = vec2(-direction.y, direction.x);
    vec2 centered = UV * 2.0 - 1.0;
    float cross_axis = dot(centered, across);
    float head = mix(-1.35, 1.35, progress);
    float distance_behind = head - dot(centered, direction) + 0.073 * sin(cross_axis * 5.0 + progress * 5.0);
    float crest = exp(-(distance_behind * distance_behind) / (0.087 * 0.087));
    float wash = smoothstep(-0.02, 0.16, distance_behind) * (1.0 - smoothstep(0.22, 0.71, distance_behind));
    float strength = smoothstep(0.0, 0.14, progress) * (1.0 - smoothstep(0.85, 1.0, progress));

    vec2 ripple = across * 0.018 * sin(cross_axis * 17.0 - progress * 21.0) * wash * strength;
    vec4 island = texture(TEXTURE, UV + ripple);
    vec3 cyan = vec3(0.05, 0.51, 0.91);
    vec3 recolored = island.rgb * vec3(0.24, 0.53, 0.86) + cyan * 0.43;
    vec3 rgb = mix(island.rgb, recolored, wash * strength * 0.88);
    rgb = mix(rgb, vec3(0.68, 0.96, 1.0), crest * strength * 0.94);
    float coverage = forming ? mix(smoothstep(-0.06, 0.07, distance_behind), 1.0, smoothstep(0.89, 1.0, progress)) : 1.0;
    COLOR = vec4(rgb, island.a * coverage) * artwork_tint;
}
