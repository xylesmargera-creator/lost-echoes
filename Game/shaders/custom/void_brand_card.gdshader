shader_type canvas_item;
render_mode unshaded;

varying vec4 card_tint;

void vertex() {
    card_tint = COLOR;
}

float hash2(vec2 point) {
    return fract(sin(dot(point, vec2(127.1, 311.7))) * 43758.5453);
}

float mist(vec2 point) {
    vec2 cell = floor(point);
    vec2 weight = fract(point);
    weight = weight * weight * (3.0 - 2.0 * weight);
    return mix(mix(hash2(cell), hash2(cell + vec2(1.0, 0.0)), weight.x),
        mix(hash2(cell + vec2(0.0, 1.0)), hash2(cell + vec2(1.0)), weight.x), weight.y);
}

float smoke(vec2 point) {
    return .58 * mist(point) + .29 * mist(point * 2.05 + 4.1) + .13 * mist(point * 4.2 + 1.7);
}

void fragment() {
    vec4 face = texture(TEXTURE, UV);
    float time = TIME * .24;
    vec2 point = UV * vec2(4.2, 5.7);
    vec2 drift = vec2(smoke(point + vec2(time, 2.1)), smoke(point + vec2(-1.4, -time)));
    float cloud = smoke(point + drift * 1.8 + vec2(time * .48, time));
    // Let the stain pool along the frame and feather irregularly into the art.
    vec2 border = min(UV, 1.0 - UV);
    float edge = 1.0 - smoothstep(.018, .24, min(border.x, border.y * 1.45));
    float stain = smoothstep(.24, .82, cloud * .78 + edge * .43);
    float reflectedLight = smoothstep(.36, .79, smoke(point * 1.24 - drift * 1.4 + vec2(-time, time * .34)));
    float upper = mix(.58, 1.0, smoothstep(.10, .23, UV.y));
    float lettering = smoothstep(.69, .96, min(face.r, min(face.g, face.b)));
    vec3 color = mix(vec3(.12, .027, .24), vec3(.49, .13, .77), .32 + reflectedLight * .68);
    color = mix(color, vec3(.64, .32, .88), reflectedLight * edge * .36);
    float opacity = (.17 + .34 * stain + .10 * edge) * upper * (1.0 - .69 * lettering);
    COLOR = vec4(color, opacity * face.a) * card_tint;
}
