shader_type canvas_item;
render_mode unshaded;

float hash(float n) {
    return fract(sin(n * 57.31) * 43758.55);
}

float fork(float y, float ticks) {
    float index = floor(y);
    return mix(hash(index + ticks), hash(index + ticks + 1.0), fract(y)) - .5;
}

void fragment() {
    vec2 p = UV;
    float ticks = floor(TIME * 12.0);
    float clip = texture(TEXTURE, UV).a * COLOR.a;
    float left_path = .16 + .052 * sin(p.y * 7.0) + .23 * fork(p.y * 11.0, ticks * 27.0);
    float right_path = .84 - .07 * sin(p.y * 7.8) + .21 * fork(p.y * 13.0, ticks * 31.0 + 34.0);
    float cross_path = .29 + p.x * .49 + .106 * fork(p.x * 11.0, ticks * 3.0);
    float vertical = smoothstep(.13, .22, p.y) * (1.0 - smoothstep(.92, .985, p.y));
    float horizontal = smoothstep(.065, .17, p.x) * (1.0 - smoothstep(.83, .95, p.x));
    float side = min(abs(p.x - left_path), abs(p.x - right_path));
    float cross_dist = abs(p.y - cross_path) * 1.52;
    float halo = max(exp(-side * 41.0) * vertical, exp(-cross_dist * 39.0) * horizontal);
    float core = max((1.0 - smoothstep(.005, .020, side)) * vertical,
        (1.0 - smoothstep(.003, .015, cross_dist)) * horizontal);
    float gold = max(exp(-abs(p.x - left_path - .016) * 165.0) * vertical,
        exp(-abs(p.y - cross_path + .011) * 175.0) * horizontal);
    gold *= .68 + .32 * hash(floor(p.y * 22.0) + ticks);
    vec3 tint = mix(vec3(.69, .27, 1.0), vec3(.047, .007, .071), core);
    tint = mix(tint, vec3(1.0, .86, .26), gold);
    float lightning = min(.96, max(halo * .82, core * .95) + gold * .15);
    float rise = smoothstep(.15, .97, p.y);
    float violet = rise * (.26 + .30 * rise) * (1.0 - lightning);
    vec3 purple_veil = mix(vec3(.44, .12, .70), vec3(.24, .047, .42), rise);
    float opacity = lightning + violet;
    COLOR = vec4((tint * lightning + purple_veil * violet) / max(.001, opacity), opacity * clip);
}
