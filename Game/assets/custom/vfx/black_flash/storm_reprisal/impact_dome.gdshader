shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform sampler2D arena : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 field_origin;
uniform vec2 field_size;
uniform vec2 canvas_scale = vec2(1.0);
uniform float radius = 33.0;
uniform float age;
uniform float opacity;

const vec3 VIOLET = vec3(0.52, 0.13, 1.0);
const vec3 LILAC = vec3(0.77, 0.53, 1.0);
const vec3 GOLD = vec3(1.0, 0.71, 0.22);

float bell(float distance, float width) {
    float local = distance / width;
    return exp(-local * local);
}

float angular_noise(float x) {
    vec2 cell = floor(x) + vec2(0.0, 1.0);
    vec2 values = fract(sin(cell * 37.73 + 19.68) * 43758.54);
    return mix(values.x, values.y, fract(x));
}

void fragment() {
    vec2 p = field_origin + UV * field_size;
    vec2 q = p / (radius * vec2(1.0, 0.86));
    float spherical_radius = length(q);
    float depth = sqrt(max(0.0, 1.0 - dot(q, q)));
    // Project the curved cap and clip it to the pitched ground plane.
    float height = depth * 0.29 - q.y * 0.957;
    float above_ground = 1.0 - smoothstep(0.282, 0.327, q.y);
    float cap = (1.0 - smoothstep(0.971, 1.012, spherical_radius)) * smoothstep(-0.027, 0.026, height);
    float edge = spherical_radius - 1.0;
    float rim = bell(edge, 0.031) * above_ground * (1.0 - smoothstep(0.024, 0.13, q.y));
    float halo = bell(edge, 0.103) * (1.0 - smoothstep(0.035, 0.15, q.y));
    float longitude = atan(q.y, q.x + 0.0001);
    float crackle = 0.49 + 0.51 * angular_noise(longitude * 22.0 + age * 45.0);
    float following_rim = bell(edge + 0.074 + 0.019 * sin(longitude * 17.0 - age * 35.0), 0.013);
    following_rim *= cap * smoothstep(0.55, 0.89, crackle);

    float floor_radius = length(q / vec2(1.0, 0.303));
    float floor_rim = bell(floor_radius - 0.989, 0.030);
    float floor_glow = bell(floor_radius - 0.987, 0.087);
    float floor_inside = 1.0 - smoothstep(0.90, 1.03, floor_radius);
    float front_lip = 0.48 + 0.52 * smoothstep(-0.05, 0.14, q.y);
    float floor_flash = (1.0 - smoothstep(0.045, 0.20, age)) * bell(floor_radius, 0.40);
    float second_ripple = bell(floor_radius - smoothstep(0.028, 0.295, age), 0.04)
        * smoothstep(0.03, 0.075, age) * (1.0 - smoothstep(0.18, 0.29, age));

    vec3 surface_paths = vec3(0.0);
    for (int i = 0; i < 7; i++) {
        float lane = float(i);
        float base = (lane - 3.0) * 0.275;
        float offset = (angular_noise(height * (7.0 + lane) + lane * 17.0 + floor(age * 19.0)) - 0.5) * 0.23;
        float path = q.x - base * (0.32 + height * 0.82) - offset;
        float phase = fract(age * 3.9 + lane * 0.31);
        float window = bell(height - 0.12 - phase * 0.86, 0.21) * (1.0 - smoothstep(0.57, 0.95, phase));
        float taper = mix(0.015, 0.006, smoothstep(0.04, 0.85, height));
        float core = bell(path, taper);
        vec3 tint = i % 3 == 1 ? GOLD : LILAC;
        surface_paths += (tint * core * 0.62 + VIOLET * bell(path, taper * 4.1) * 0.29) * window;
    }
    surface_paths *= cap * smoothstep(0.10, 0.31, height);

    float ripple = sin(depth * 13.0 - age * 25.0);
    vec2 bend = q * vec2(30.0, 22.0) * (0.30 + 0.70 * (1.0 - depth)) + vec2(0.0, 4.5 * ripple);
    bend *= cap * opacity;
    vec2 limit = SCREEN_PIXEL_SIZE * 0.5;
    vec2 scene_uv = clamp(SCREEN_UV + bend * canvas_scale * SCREEN_PIXEL_SIZE, limit, vec2(1.0) - limit);
    vec3 scene = textureLod(arena, scene_uv, 0.0).rgb;
    scene = mix(scene, vec3(0.16, 0.05, 0.27), cap * (0.13 + 0.15 * (1.0 - depth)));
    vec3 glow = (VIOLET * halo * 0.55 + LILAC * rim * 0.86 + GOLD * rim * crackle * 0.73);
    glow += GOLD * following_rim * 0.65 + surface_paths;
    glow += (VIOLET * floor_glow * 0.46 + mix(LILAC, GOLD, front_lip) * floor_rim * 0.96) * front_lip;
    glow += GOLD * (floor_flash * 0.39 + second_ripple * 0.34);
    float coverage = max(cap * 0.86, max(halo * 0.70, max(floor_glow * front_lip * 0.91, floor_inside * 0.20)));
    COLOR = vec4(scene + glow, coverage * opacity);
}
