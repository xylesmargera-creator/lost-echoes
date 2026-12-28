shader_type canvas_item;
render_mode unshaded;

uniform bool ground = false;
uniform float age = 0.0;
uniform float fill = 0.0;
uniform float opacity = 0.0;

float grain(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
    vec2 a = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(grain(a), grain(a + vec2(1, 0)), f.x),
        mix(grain(a + vec2(0, 1)), grain(a + vec2(1, 1)), f.x), f.y);
}

vec3 hot_metal(float heat) {
    vec3 iron = vec3(0.17, 0.038, 0.017);
    vec3 rim = mix(iron, vec3(0.90, 0.13, 0.018), smoothstep(0.06, 0.44, heat));
    vec3 core = mix(rim, vec3(1.0, 0.58, 0.052), smoothstep(0.38, 0.82, heat));
    return mix(core, vec3(1.0, 0.93, 0.45), smoothstep(0.79, 1.05, heat));
}

void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    if (ground) {
        vec2 puddle = p / vec2(max(0.05, fill), 0.81);
        float radius = length(puddle);
        float rags = noise(puddle * vec2(11.2, 5.8) + vec2(0.0, age * 0.35));
        float edge = radius + (rags - 0.5) * 0.26;
        vec2 currents = puddle * vec2(9.0, 3.5) - normalize(puddle + vec2(0.001)) * age * 1.95;
        float crust = noise(currents * 0.71) + 0.25 * noise(currents * 2.8);
        float seams = smoothstep(0.060, 0.162, abs(crust - 0.63));
        float runoff = 0.68 + 0.31 * noise(currents + vec2(2.0, 3.4));
        float heat = mix(runoff, 0.12, seams * smoothstep(0.06, 0.55, radius));
        heat *= 1.0 - 0.70 * smoothstep(0.69, 1.02, edge);
        heat *= 0.50 + 0.50 * opacity;
        float metal = 1.0 - smoothstep(0.92, 1.015, edge);
        float haze = 0.26 * (1.0 - smoothstep(0.67, 1.13, edge));
        COLOR = vec4(mix(vec3(0.82, 0.18, 0.025), hot_metal(heat), metal),
            max(metal * 0.96, haze) * opacity);
    } else {
        float y = UV.y;
        float fall = y * 7.9 - age * 12.0;
        float lead = 1.0 - smoothstep(fill - 0.09, fill + 0.018, y);
        float wander = (noise(vec2(fall * 0.56, 4.2)) - 0.5) * (0.11 + y * 0.21);
        float below_mouth = smoothstep(0.015, 0.11, y);
        float x = abs(p.x - below_mouth * (wander + 0.025 * sin(y * 21.0 - age * 18.0)));
        float width = mix(0.36, 0.28, smoothstep(0.0, 0.56, y)) + 0.21 * y * y;
        width += 0.18 * (noise(vec2(fall, sign(p.x) * 2.3)) - 0.5);
        float outline = x / mix(0.265, width, below_mouth);
        float strand = noise(vec2(p.x * 11.0 + y * 2.0, fall * 0.76));
        float lumps = noise(vec2(p.x * 24.0, fall * 1.8)) * 0.17;
        float heat = strand * 0.50 + lumps + (1.0 - outline) * 0.43 + 0.31;
        heat *= 1.0 - 0.34 * smoothstep(0.65, 1.0, outline);
        float body = 1.0 - smoothstep(0.79, 1.04, outline);
        float halo = 0.24 * (1.0 - smoothstep(0.68, 1.65, outline));
        float mouth_curve = 0.018 * smoothstep(0.06, 0.29, abs(p.x));
        float lip = smoothstep(0.0, 0.009, y - mouth_curve);
        float foot = 1.0 - smoothstep(0.92, 1.0, y);
        COLOR = vec4(mix(vec3(0.94, 0.25, 0.03), hot_metal(heat), body),
            max(body * 0.99, halo) * lead * lip * foot * opacity);
    }
}

