shader_type canvas_item;
render_mode unshaded;

varying vec4 card_tint;

void vertex() {
    card_tint = COLOR;
}

float hash21(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise2(vec2 p) {
    vec2 cell = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(cell), hash21(cell + vec2(1.0, 0.0)), f.x),
        mix(hash21(cell + vec2(0.0, 1.0)), hash21(cell + vec2(1.0, 1.0)), f.x), f.y);
}

// Independent tapered plumes. Their fine structure travels up through
// intermittent, transparent gaps while each tip stretches and burns away.
vec2 plume(vec2 p, vec2 source, float height, float width, float lean, float seed) {
    float rise = (source.y - p.y) / height;
    if (rise < -.18 || rise > 1.08 || abs(p.x - source.x) > width * 2.5) {
        return vec2(0.0);
    }
    float clock = TIME * 2.15;
    float flutter = noise2(vec2(clock + seed, 2.4));
    float lift = clamp(rise, 0.0, 1.0);
    float sway = noise2(vec2(seed + lift * 3.2, clock + lift * 1.4)) - .5;
    float axis = source.x + lean * lift + sway * width * (lift + .28);
    float across = (p.x - axis) / width;
    float grain = noise2(vec2(across * 2.4 + seed, p.y * 21.0 + clock * 2.0));
    float tearing = noise2(vec2(across * 3.5 - seed, p.y * 31.0 + clock * 2.9));
    float tip = .64 + flutter * .35 - grain * .17;
    float outline = max(.06, .83 - lift * .67 + (grain - .5) * .46);
    float flame = 1.0 - smoothstep(outline * .54, outline, abs(across));
    flame *= smoothstep(-.18, -.01, rise) * (1.0 - smoothstep(tip - .22, tip, rise));
    float opacity = flame * (.18 + .70 * smoothstep(.23, .67, tearing + grain * .24));
    float heat = flame * smoothstep(.36, .80, grain + tearing * .24) * (.48 + lift * .52);
    return vec2(opacity, heat);
}

// A handful of hot ash flecks. Each has its own path and lifetime.
float ember(vec2 p, vec2 source, float seed) {
    float clock = TIME * (.57 + seed * .032) + seed * 2.71;
    float life = fract(clock);
    float toss = hash21(vec2(floor(clock), seed)) - .5;
    vec2 center = source + vec2(toss * .037 + sin(life * 6.0 + seed) * .013, -life * (.14 + .075 * abs(toss)));
    vec2 d = (p - center) * vec2(1.0, .53);
    float radius = .0074 * (1.15 - life * .50);
    float dot_light = 1.0 - smoothstep(radius * .28, radius, length(d));
    return dot_light * smoothstep(.025, .14, life) * (1.0 - smoothstep(.57, .98, life));
}

void fragment() {
    vec2 p = UV;
    vec2 flames = max(plume(p, vec2(.828, .39), .314, .097, -.039, 1.7),
        plume(p, vec2(.866, .64), .318, .081, -.040, 4.9));
    flames = max(flames, plume(p, vec2(.152, .57), .273, .075, .039, 8.8));
    flames = max(flames, plume(p, vec2(.132, .85), .302, .087, .033, 2.3));
    flames = max(flames, plume(p, vec2(.32, .945), .264, .098, .035, 6.2));
    flames = max(flames, plume(p, vec2(.795, .93), .288, .100, -.043, 9.2));

    float sparks = max(ember(p, vec2(.83, .30), 1.0), ember(p, vec2(.902, .395), 2.0));
    sparks = max(sparks, ember(p, vec2(.152, .55), 3.0));
    sparks = max(sparks, ember(p, vec2(.871, .61), 4.0));
    sparks = max(sparks, ember(p, vec2(.175, .80), 5.0));
    sparks = max(sparks, ember(p, vec2(.32, .93), 6.0));
    sparks = max(sparks, ember(p, vec2(.75, .91), 7.0));

    float opacity = max(flames.x * .96, sparks * .95) * smoothstep(.098, .139, p.y);
    vec3 soot = mix(vec3(.018, .017, .023), vec3(.52, .48, .48), smoothstep(.07, .76, flames.y) * .89);
    vec3 color = mix(soot, vec3(.95, .87, .74), sparks);
    COLOR = vec4(color, opacity * texture(TEXTURE, UV).a) * card_tint;
}
