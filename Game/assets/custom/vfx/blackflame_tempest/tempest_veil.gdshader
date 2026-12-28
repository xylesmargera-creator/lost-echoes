shader_type canvas_item;
render_mode unshaded;

uniform float age = 0.0;
uniform float front = 1.14;
uniform float rear = 1.14;
uniform float tail_opacity = 1.0;

float hash_cell(vec2 cell) {
    cell = fract(cell * vec2(123.34, 456.21));
    cell += dot(cell, cell + 45.32);
    return fract(cell.x * cell.y);
}

float grain(vec2 point) {
    vec2 cell = floor(point);
    vec2 part = fract(point);
    vec2 weight = part * part * (3.0 - 2.0 * part);
    return mix(mix(hash_cell(cell), hash_cell(cell + vec2(1.0, 0.0)), weight.x),
               mix(hash_cell(cell + vec2(0.0, 1.0)), hash_cell(cell + vec2(1.0, 1.0)), weight.x), weight.y);
}

void fragment() {
    vec2 flow = vec2(UV.x + 1.70 * age, UV.y);
    float gust = grain(vec2(flow.x * 4.8, flow.y * 8.3 - age * .16));
    float edge_jitter = (gust - .5) * .114;
    float enter = smoothstep(-.048, .055, UV.x - front + edge_jitter);
    float leave = 1.0 - smoothstep(-.052, .048, UV.x - rear + edge_jitter);
    float coverage = enter * leave * tail_opacity;

    // Thin ribbons bend, brighten at their edges, and shear into wispy ends.
    float bend = (gust - .5) * .120 + .012 * sin(flow.x * 22.5 - flow.y * 27.0 + age * 3.3);
    float layered = grain(vec2(flow.x * 4.0 + .4, (flow.y + bend) * 24.0));
    float filament = grain(vec2(flow.x * 8.9 - 1.8, (flow.y + bend) * 63.0 + age * .31));
    float fold = .73 * layered + .27 * filament;
    float ribbon = smoothstep(.33, .79, fold);
    float licks = smoothstep(.45, .61, fold) * (1.0 - smoothstep(.64, .79, fold));
    float heat = grain(vec2(flow.x * 4.4 + .7, (flow.y - bend * .35) * 13.5 + age * .91));
    float ember = smoothstep(.53, .84, heat) * licks;
    float charcoal = mix(.036, .115, ribbon);
    float outline = mix(charcoal, .24, ember * .53);
    COLOR = vec4(vec3(outline), coverage * (.085 + .235 * ribbon + .092 * licks));
}
