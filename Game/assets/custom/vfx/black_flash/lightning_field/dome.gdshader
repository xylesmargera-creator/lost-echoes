shader_type canvas_item;
render_mode unshaded;

uniform bool foreground = true;
uniform float age = 0.0;
uniform float strength = 0.0;
uniform float formation = 1.0;
uniform float pulse_age = 1.0;

float line_glow(float d, float width) {
    return exp(-pow(abs(d) / width, 2.0));
}

void fragment() {
    const vec3 violet = vec3(0.65, 0.24, 1.0);
    const vec3 plum = vec3(0.30, 0.12, 0.57);
    const vec3 gold = vec3(1.0, 0.81, 0.27);
    vec2 p = (UV - vec2(0.5, 0.881)) / vec2(0.413, 0.78);
    float r = length(p);
    float above_floor = 1.0 - smoothstep(-0.02, 0.02, p.y);
    float height = clamp(-p.y, 0.0, 1.0);
    float reveal = 1.0 - smoothstep(formation - 0.03, formation + 0.14, height);
    float shell = (1.0 - smoothstep(0.985, 1.012, r)) * above_floor;
    float angle = atan(-p.y, p.x);
    float step_time = floor(age * 19.0) / 19.0;
    float jag = sin(angle * 31.0 - step_time * 15.0) * 0.012
              + sin(angle * 71.0 + step_time * 21.0) * 0.006;
    float rim = line_glow(r - 1.0, 0.035) * above_floor;
    float edge = line_glow(r - 1.0 + jag, 0.009) * above_floor;
    float gold_run = smoothstep(0.14, 0.62, sin(angle * 9.0 - age * 5.2)
                    * 0.68 + sin(angle * 17.0 + step_time * 8.0) * 0.32);
    float floor_radius = length(vec2(p.x, p.y / 0.104));
    float base = line_glow(floor_radius - 1.0, 0.051);
    float floor_half = foreground ? smoothstep(-0.025, 0.015, p.y) : 1.0 - smoothstep(-0.015, 0.025, p.y);

    float z = sqrt(max(0.0, 1.0 - r * r));
    float longitude = atan(p.x, z + 0.08);
    float fork = sin(longitude * 10.1 + age * 0.9 + p.y * 3.1
                   + sin(p.y * 39.0 + step_time * 11.0) * 0.13);
    float branches = pow(clamp(1.0 - abs(fork), 0.0, 1.0), 26.0) * shell;
    branches *= smoothstep(-0.64, 0.7, sin(p.y * 21.0 + longitude * 3.0 - age * 4.0));
    float sweep = line_glow(height - formation, 0.08) * shell * (1.0 - smoothstep(0.89, 1.0, formation));

    float pulse = 1.0 - smoothstep(0.035, 0.46, pulse_age);
    float ghost_radius = 1.0 + pulse_age * 0.36;
    float ghost = line_glow(r - ghost_radius + jag * 0.6, 0.015) * pulse * above_floor;
    float ghost_floor = line_glow(floor_radius - ghost_radius, 0.048) * pulse * floor_half;
    float edge_light = edge * (0.25 + 0.39 * gold_run + pulse * 0.30);

    vec3 tint = mix(plum, violet, clamp(rim * 0.83 + branches * 0.4 + ghost * 0.8, 0.0, 1.0));
    tint = mix(tint, gold, clamp(edge * gold_run * 0.91 + base * 0.40 + sweep * 0.51 + ghost_floor * 0.45, 0.0, 1.0));
    float aura = foreground
        ? shell * (.022 + .026 * (1.0 - z)) + rim * .083 + edge_light + branches * (.18 + .19 * pulse)
        : shell * (.075 + .115 * (1.0 - z)) + rim * .23 + edge_light * .27 + branches * .28;
    float floor_light = base * floor_half * (foreground ? .61 : .37) + ghost_floor * .36;
    float alpha = (aura + sweep * .30 + ghost * .50) * reveal + floor_light * min(formation * 4.0, 1.0);
    COLOR = vec4(tint, clamp(strength * alpha, 0.0, 0.92));
}
