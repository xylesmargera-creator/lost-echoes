shader_type canvas_item;
render_mode unshaded;

uniform sampler2D aperture : filter_linear, repeat_disable;
uniform float seconds = 0.0;
const vec2 PIXEL = vec2(1.0 / 1672.0, 1.0 / 941.0);
const vec2 DIRECTIONS[8] = {
    vec2(1.0, 0.0), vec2(-1.0, 0.0), vec2(0.0, 1.0), vec2(0.0, -1.0),
    vec2(0.707, 0.707), vec2(-0.707, 0.707), vec2(0.707, -0.707), vec2(-0.707, -0.707)
};

vec2 sway(vec2 uv, vec2 center, vec2 radius, vec2 travel, float period, float phase) {
    vec2 delta = (uv - center) / radius;
    float falloff = exp(-dot(delta, delta) * 1.45);
    float wave = seconds * 6.2831853 / period + phase;
    return travel * vec2(sin(wave), cos(wave - 0.34)) * falloff;
}

void fragment() {
    float opening = texture(aperture, UV).a;
    vec2 displacement = sway(UV, vec2(0.15, 0.24), vec2(0.23, 0.18), vec2(7.5, 6.5), 16.3, 0.8)
        + sway(UV, vec2(0.79, 0.15), vec2(0.18, 0.23), vec2(7.0, 6.0), 17.8, 3.2)
        + sway(UV, vec2(0.26, 0.61), vec2(0.25, 0.20), vec2(6.6, 5.2), 14.6, 1.9)
        + sway(UV, vec2(0.21, 0.87), vec2(0.21, 0.17), vec2(5.2, 4.7), 16.7, 4.4);
    vec2 art_uv = UV + displacement * PIXEL;
    // Keep an aperture fixed while the broad, canvas-edge reflections sway.
    art_uv = mix(art_uv, UV, max(opening, texture(aperture, art_uv).a));
    vec3 stationary = texture(TEXTURE, art_uv).rgb;
    if (opening > 0.002) {
        // Carry nearby slate tones a short way into a seam. The restraint on
        // brightness keeps a bright shard rim out of the stationary underpaint.
        vec3 surroundings = vec3(0.0);
        float weight = 0.0;
        for (int ring = 1; ring <= 3; ring++) {
            float radius = float(ring * ring) * 2.6;
            for (int j = 0; j < 8; j++) {
                vec2 neighbor = UV + DIRECTIONS[j] * radius * PIXEL;
                vec3 candidate = texture(TEXTURE, neighbor).rgb;
                float brightness = max(max(candidate.r, candidate.g), candidate.b);
                float usable = (1.0 - texture(aperture, neighbor).a)
                    * (1.0 - smoothstep(0.115, 0.215, brightness)) / float(ring * ring);
                surroundings += candidate * usable;
                weight += usable;
            }
        }
        float edge_ink = min(0.69, weight * 0.42) * opening;
        float original = 1.0 - opening;
        vec3 tone = (stationary * original + surroundings / max(0.001, weight) * edge_ink) / max(0.001, original + edge_ink);
        COLOR = vec4(tone, original + edge_ink);
    } else {
        COLOR = vec4(stationary, 1.0);
    }
}
