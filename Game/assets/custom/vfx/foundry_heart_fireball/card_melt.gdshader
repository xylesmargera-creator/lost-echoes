shader_type canvas_item;
render_mode unshaded;

uniform sampler2D card_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 face_origin = vec2(0.0);
uniform vec2 face_size = vec2(1.0);
uniform float progress = 0.0;

float hash21(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise21(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
        mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
    vec2 face = (SCREEN_UV - face_origin) / max(face_size, vec2(0.001));
    float active = smoothstep(0.0, 0.20, progress);
    float rill = pow(noise21(vec2(face.x * 13.0, 4.3)), 2.1);
    float rough = noise21(vec2(face.x * 24.0, face.y * 15.0));
    float front = mix(1.043, -0.20, progress) + active * (0.22 * rill + 0.033 * rough);
    float distance = front - face.y;
    float softened = (1.0 - smoothstep(0.01, 0.25, abs(distance))) * active;
    vec2 warped = SCREEN_UV - face_size * vec2(
        0.009 * sin(face.y * 29.0 + face.x * 15.0) * softened,
        softened * (0.018 + 0.041 * rill));
    vec4 card = textureLod(card_texture, warped, 0.0);
    if (card.a > 0.0001) card.rgb /= card.a;

    float glow = exp(-abs(distance) * 26.0) * active;
    float charred = exp(-abs(distance) * 7.7) * active;
    vec3 iron = vec3(0.35, 0.08, 0.012);
    vec3 lava = mix(vec3(1.0, 0.22, 0.016), vec3(1.0, 0.87, 0.33), glow * glow);
    card.rgb = mix(card.rgb, iron, charred * 0.65);
    card.rgb = mix(card.rgb, lava, glow * 0.96);

    float keep = smoothstep(-0.032, 0.012, distance);
    float outlined = 1.0 - smoothstep(0.8, 1.0, progress);
    COLOR = vec4(card.rgb, card.a * keep * outlined);
}

