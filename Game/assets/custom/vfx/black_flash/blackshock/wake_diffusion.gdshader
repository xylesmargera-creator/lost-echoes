shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform sampler2D arena : hint_screen_texture, repeat_disable, filter_linear;
uniform float phase = 0.0;
uniform float strength = 1.0;
uniform float motion_time = 0.0;
uniform float nose = .04;
uniform float exposure = 0.0;
uniform float front_energy = 0.0;
uniform float impact_x = 0.0;
uniform float impact_age = 1.0;

float ribbon(float y, float center, float width) {
    float d = (y - center) / width;
    return exp(-d * d);
}

float hash(float n) {
    return fract(sin(n * 37.827) * 46183.57);
}

void fragment() {
    vec2 p = UV;
    float edge_x = smoothstep(.002, .037, p.x) * (1.0 - smoothstep(.72, 1.0, p.x));
    float edge_y = smoothstep(.015, .24, p.y) * (1.0 - smoothstep(.75, .985, p.y));
    float drift = sin(p.x * 23.0 + motion_time * 24.0);
    float upper = ribbon(p.y, .31 + .028 * drift, .123);
    float lower = ribbon(p.y, .69 + .031 * sin(p.x * 16.0 + phase * 19.0), .119);
    float gold = ribbon(p.y, .48 + .045 * sin(p.x * 19.0 + phase * 17.0), .13);
    float grain = .63 + .19 * sin(p.y * 115.0 + p.x * 8.0 + phase * 5.0) + .18 * drift;
    float lanes = max(max(upper, lower), gold);
    float smear = (.026 + .054 * max(lanes, .30)) * strength * grain;
    vec2 dx = vec2(smear, 0.0);
    vec3 streaks = textureLod(arena, SCREEN_UV - dx * .25, 0.0).rgb * .17;
    streaks += textureLod(arena, SCREEN_UV + dx * .15, 0.0).rgb * .28;
    streaks += textureLod(arena, SCREEN_UV + dx * .42, 0.0).rgb * .24;
    streaks += textureLod(arena, SCREEN_UV + dx * .71, 0.0).rgb * .18;
    streaks += textureLod(arena, SCREEN_UV + dx, 0.0).rgb * .13;
    vec3 dark_violet = vec3(.110, .024, .242);
    vec3 violet_light = vec3(.28, .075, .52) * (.44 * upper + .53 * lower);
    vec3 gold_light = vec3(.58, .34, .080) * (.23 * gold);
    float opacity = edge_x * edge_y * strength * (.53 + .40 * lanes);
    // Keep the solid hit pose readable at the center of the passing wake.
    // The thin electric cores, contact flash and leading strokes still cross it.
    vec2 around_hit = vec2((p.x - impact_x) * 18.0, (p.y - .5) * 2.65);
    opacity *= mix(.20, 1.0, smoothstep(.40, 1.25, length(around_hit)));
    vec3 displaced = mix(streaks, dark_violet, .59 + .12 * grain);
    float row = floor(p.y * 64.0);
    float track = abs(fract(p.y * 64.0) - .50);
    float needle = 1.0 - smoothstep(.028, .20, track);
    float rate = 1.5 + 2.8 * hash(row + 12.0);
    float flight = fract(p.x * (1.75 + 2.3 * hash(row + 5.0)) + motion_time * rate + hash(row));
    float motion_line = needle * smoothstep(.045, .12, flight) * (1.0 - smoothstep(.22, .52, flight));
    float flank = .4 + .6 * smoothstep(.09, .31, abs(p.y - .5));
    vec3 speed_light = mix(vec3(.64, .41, 1.0), vec3(1.0, .87, .12), step(.56, hash(row + 24.0)));
    vec3 wake_color = displaced + (violet_light + gold_light) * grain + speed_light * motion_line * flank * .49;

    // Layer broad, torn slipstreams under the finer electricity. Each has a hard
    // left lip and a long tapered right tail, also visible after the nose exits.
    float strip_y = p.y * 18.0;
    float strip = floor(strip_y);
    float seed = hash(strip + 4.0);
    float scroll = fract(p.x * mix(1.6, 3.6, seed) + motion_time * mix(2.4, 5.7, seed) + seed);
    float strip_width = (1.0 - smoothstep(.02, .72, scroll)) * mix(.16, .43, seed);
    float cross_strip = abs(fract(strip_y) - .5 + .13 * (scroll - .2));
    float brush = (1.0 - smoothstep(strip_width, strip_width + .10, cross_strip)) * smoothstep(.01, .036, scroll);
    vec3 brush_color = mix(vec3(.032, .008, .076), vec3(.54, .24, .81), step(.43, seed));
    wake_color = mix(wake_color, brush_color, brush * .75);

    // Two uneven yellow filaments per five lanes. Give the bright core its own
    // color over the violet fog so it stays yellow through the crossing and return.
    bool gold_lane = mod(strip, 5.0) == 1.0 || mod(strip, 5.0) == 3.0;
    float kink = .13 * sin(p.x * 64.0 + strip * 3.2 + motion_time * 19.0);
    float filament = abs(fract(strip_y) - .5 + kink);
    float current = smoothstep(.008, .055, scroll) * (1.0 - smoothstep(.38, .91, scroll));
    float yellow = gold_lane ? current * (1.0 - smoothstep(.035, .17, filament)) : 0.0;
    wake_color = mix(wake_color, vec3(1.0, .86, .14), yellow * .94);
    opacity = max(opacity, edge_x * edge_y * strength * yellow);

    // Expose the distance covered since the previous frame. The bright leading
    // marks then stay directional even if the front traverses many pixels a frame.
    float cross_lane = abs(p.y - .50) * 2.0;
    float focus = max(ribbon(p.y, .46, .090), .71 * ribbon(p.y, .64, .065));
    float lead = nose + .059 * (1.0 - focus) + .034 * seed;
    float behind = p.x - lead;
    float slit = ribbon(fract(strip_y), .49, mix(.14, .35, seed));
    float body = exp(-max(behind, 0.0) / (.024 + .077 * seed + .30 * exposure))
        * smoothstep(-.008, .002, behind) * slit;
    float crest = smoothstep(-.003, .001, behind) * exp(-max(behind, 0.0) / (.009 + .039 * focus))
        * slit * (.10 + .90 * focus);
    float front = front_energy * (1.0 - smoothstep(.24, .88, cross_lane));
    wake_color = mix(wake_color, vec3(.025, .006, .054), front * body * .88);
    wake_color += front * (crest * vec3(1.13, .94, .22)
        + body * mix(vec3(.49, .21, .87), vec3(1.0, .86, .13), gold_lane ? 1.0 : focus * seed));
    opacity = max(opacity, edge_x * edge_y * front * max(crest, body));

    // Two short, broken pressure arcs peel away from the contact point.
    float beat = clamp(impact_age / .17, 0.0, 1.0);
    vec2 shock_space = vec2((p.x - impact_x) * 8.0, (p.y - .5) * 1.8);
    float radius = length(shock_space);
    float arc = ribbon(radius, .08 + .48 * beat, .024) * smoothstep(.08, .68, abs(shock_space.x) / max(radius, .001));
    float impulse = arc * (1.0 - beat) * (.6 + .4 * slit);
    wake_color += vec3(.98, .64, .29) * impulse;
    COLOR = vec4(wake_color, max(opacity, impulse * edge_y));
}
