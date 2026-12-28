shader_type canvas_item;
render_mode unshaded, blend_add;

uniform float age;
uniform float strength;
uniform bool foreground;

const vec3 VIOLET = vec3(0.52, 0.11, 0.95);
const vec3 LILAC = vec3(0.75, 0.41, 1.0);
const vec3 GOLD = vec3(1.0, 0.70, 0.23);

float field(float distance, float width) {
    float local = distance / width;
    return exp(-local * local);
}

float angular_noise(float x) {
    vec2 grid = floor(x) + vec2(0.0, 1.0);
    vec2 values = fract(sin(grid * 57.51 + 23.45) * 43758.54);
    return mix(values.x, values.y, fract(x));
}

float bolt_path(float height, float seed, float origin, float lean) {
    float forks = angular_noise(height * 9.0 + seed) - 0.5;
    float details = angular_noise(height * 22.0 + seed + 3.41) - 0.5;
    return origin + lean * height + forks * 0.24 + details * 0.056;
}

vec3 arc_light(float distance, vec3 tint) {
    return VIOLET * field(distance, 0.054) * 0.38
         + tint * field(distance, 0.019) * 0.58
         + mix(tint, vec3(1.0, 0.93, 0.83), 0.44) * field(distance, 0.008) * 0.55;
}

void fragment() {
    vec2 p = vec2(UV.x * 2.0 - 1.0, (0.882 - UV.y) / 0.882);
    float activation = smoothstep(0.0, 0.07, age) * (1.0 - smoothstep(0.13, 0.39, age));
    float ring_radius = mix(0.33, 1.05, smoothstep(0.0, 0.46, age));
    float footprint = length(vec2(p.x / 0.75, p.y / 0.067)) - ring_radius;
    vec3 light = vec3(0.0);
    if (foreground) {
        // The near half of the floor flare and the light spilling across the boots.
        light += (GOLD * field(footprint, 0.09) * 0.25 + VIOLET * field(footprint, 0.22) * 0.23)
               * activation * (1.0 - smoothstep(-0.02, 0.025, p.y));
        light += VIOLET * field(p.x, 0.40) * field(p.y - 0.055, 0.13) * 0.075;
    } else {
        light += (VIOLET * field(footprint, 0.28) * 0.46 + GOLD * field(footprint, 0.07) * 0.22) * activation;
        light += VIOLET * field(p.x, 0.76) * field(p.y - 0.05, 0.18) * (0.22 + 0.25 * activation);
        light += VIOLET * field(p.x, 0.62) * field(p.y - 0.35, 0.39) * (0.27 + 0.16 * activation);
        float fringe = abs(p.x) - (0.63 - 0.18 * p.y);
        light += LILAC * field(fringe, 0.21) * field(p.y - 0.33, 0.37) * 0.10;
    }

    // Each discharge keeps its own shape as its tip grows and the whole bolt lifts away.
    for (int i = 0; i < 6; i++) {
        if (foreground && i >= 3) {
            break;
        }
        float lane = float(i);
        float delay = foreground ? 0.15 + lane * 0.23 : lane * 0.11;
        float period = foreground ? 1.31 + lane * 0.18 : 1.13 + mod(lane, 3.0) * 0.16;
        float life = (age - delay) / period;
        if (life < 0.0) {
            continue;
        }
        float phase = fract(life);
        float intensity = smoothstep(0.0, 0.115, phase) * (1.0 - smoothstep(0.44, 0.83, phase));
        float side = mod(lane, 2.0) * 2.0 - 1.0;
        float seed = floor(life) * 47.17 + lane * 29.23 + (foreground ? 12.4 : 0.0);
        float origin = foreground ? -0.24 + lane * 0.22 : side * (0.42 + floor(lane * 0.5) * 0.12);
        float lean = side * (foreground ? 0.06 : 0.10);
        float lift = smoothstep(0.12, 0.87, phase);
        float base = mix(0.0, foreground ? 0.47 : 0.54, lift);
        float length_y = (foreground ? 0.25 : 0.29) + angular_noise(seed + 12.2) * 0.16;
        float height = (p.y - base) / length_y;
        float tip = mix(0.07, 1.02, smoothstep(0.025, 0.34, phase));
        float silhouette = smoothstep(-0.045, 0.06, height) * (1.0 - smoothstep(tip - 0.11, tip + 0.02, height));
        vec3 tint = (foreground ? i != 1 : i % 3 == 0) ? GOLD : LILAC;
        float distance = p.x - bolt_path(height, seed, origin, lean);
        light += arc_light(distance, tint) * silhouette * intensity * (foreground ? 0.84 : 1.0);

        float branch = height - 0.39;
        float root = bolt_path(0.39, seed, origin, lean);
        float branch_path = root + side * branch * (foreground ? 0.31 : 0.54)
                          + (angular_noise(branch * 13.0 + seed + 2.4) - angular_noise(seed + 2.4)) * 0.13;
        float branch_end = min(0.46, (tip - 0.39) * 0.8);
        float branch_mask = smoothstep(0.0, 0.06, branch) * (1.0 - smoothstep(branch_end - 0.09, branch_end, branch));
        light += arc_light(p.x - branch_path, tint) * branch_mask * intensity * 0.58;
    }
    float upper_edge = foreground ? 1.0 - smoothstep(0.65, 0.83, p.y) : 1.0 - smoothstep(0.90, 1.0, p.y);
    float edges = (1.0 - smoothstep(0.86, 1.0, abs(p.x))) * upper_edge;
    COLOR = vec4(clamp(light, vec3(0.0), vec3(1.0)), strength * edges);
}
