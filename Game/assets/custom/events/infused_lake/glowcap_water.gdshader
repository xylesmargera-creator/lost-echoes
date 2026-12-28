shader_type canvas_item;
render_mode unshaded;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform int mode = 0;

float soft_line(float distance_to_line, float width) {
    return 1.0 - smoothstep(0.0, width, abs(distance_to_line));
}

float square(float value) {
    return value * value;
}

void fragment() {
    float t = progress;
    vec2 uv = UV;
    vec3 cyan = vec3(0.22, 0.80, 1.0);
    vec3 violet = vec3(0.37, 0.25, 0.91);
    float coverage;
    float detail;

    if (mode == 0) {
        // A pair of expanding elliptical ripples under each rising card.
        vec2 p = (uv - vec2(0.5, 0.78)) * vec2(1.0, 4.8);
        float radius = length(p);
        float arc = radius + 0.016 * sin(14.0 * p.x + 7.0 * p.y - t * 15.0);
        float ripple = soft_line(arc - mix(0.06, 0.46, t), 0.027);
        float wake = soft_line(arc - mix(0.03, 0.40, t), 0.049);
        float skim = exp(-square(p.x * 4.1) - square(p.y * 8.0));
        coverage = (0.81 * ripple + 0.38 * wake + 0.29 * skim) * sin(3.14159 * t);
        detail = ripple;
    } else {
        // A local pulse around the Energy gem and a bead falling away from it.
        vec2 p = (uv - vec2(0.5, 0.5)) * vec2(1.0, 1.17);
        float radius = length(p);
        float ring = soft_line(radius - mix(0.065, 0.46, t), 0.052);
        float flash = exp(-radius * radius * 32.0 - square((t - 0.37) * 7.2));
        vec2 drop = (uv - vec2(0.5 + 0.055 * sin(t * 7.0), 0.49 + 0.4 * t * t)) * vec2(1.15, 0.77);
        float bead = exp(-dot(drop, drop) * 1100.0) * smoothstep(0.31, 0.43, t) * (1.0 - smoothstep(0.79, 1.0, t));
        coverage = ring * sin(3.14159 * t) * 0.73 + flash * 0.76 + bead * 0.9;
        detail = flash * 0.62 + ring * 0.52 + bead;
    }

    float fade = smoothstep(0.0, 0.055, t) * (1.0 - smoothstep(0.94, 1.0, t));
    vec3 water = mix(violet, cyan, clamp(detail + 0.24, 0.0, 1.0));
    water = mix(water, vec3(0.79, 0.96, 1.0), pow(clamp(detail, 0.0, 1.0), 4.0));
    COLOR = vec4(water, clamp(coverage * fade, 0.0, 0.92));
}
