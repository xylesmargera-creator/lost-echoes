shader_type canvas_item;
render_mode unshaded;

uniform sampler2D amethyst : source_color, filter_linear;
uniform float crystallise : hint_range(0.0, 1.0) = 0.0;
varying vec4 tint;

void vertex() {
    tint = COLOR;
}

void fragment() {
    vec2 p = UV - 0.5;
    float fold = smoothstep(0.04, 0.88, crystallise);
    vec2 card_uv = 0.5 + p * mix(vec2(1.0), vec2(1.4, 1.13), fold);
    vec4 card = texture(TEXTURE, card_uv);
    vec4 gem = texture(amethyst, vec2(0.493, 0.499) + p * vec2(0.84, 0.96));

    // The upper and lower corners close into an angular silhouette as the
    // suit and artwork refract through the facets of the new crystal.
    float profile = abs(p.x + p.y * 0.12) * 1.12 + abs(p.y) * 0.86;
    float boundary = mix(1.06, 0.39, fold);
    float shape = 1.0 - smoothstep(boundary - 0.007, boundary + 0.007, profile);
    float plane = UV.y + p.x * 0.48;
    float front = mix(1.31, -0.31, crystallise);
    float coat = smoothstep(-0.15, 0.11, plane - front);
    float seam = exp(-85.0 * abs(plane - front)) * shape * card.a;
    float enamel = smoothstep(0.32, 0.92, crystallise);
    float gray = dot(card.rgb, vec3(0.25, 0.54, 0.21));
    vec3 violet = vec3(0.19, 0.031, 0.36) + gray * vec3(0.66, 0.44, 0.83);
    violet += max(gem.rgb - 0.26, 0.0) * gem.a * 0.40;
    vec3 card_color = mix(card.rgb, violet, coat) + seam * vec3(0.75, 0.37, 0.96);

    float card_alpha = card.a * shape * (1.0 - enamel);
    float gem_alpha = gem.a * enamel;
    float alpha = card_alpha + gem_alpha;
    vec3 light = (card_color * card_alpha + gem.rgb * gem_alpha) / max(alpha, 0.001);
    COLOR = tint * vec4(light, alpha);
}
