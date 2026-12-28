shader_type canvas_item;
render_mode unshaded;

uniform bool has_energy = true;
varying vec4 item_tint;

// Follow the hand-painted ridge of the diamond, including its curved shoulders.
const vec2 RIDGE[8] = {
    vec2(.501, .036), vec2(.654, .271), vec2(.809, .502), vec2(.656, .719),
    vec2(.492, .941), vec2(.332, .723), vec2(.189, .503), vec2(.344, .265)
};

void vertex() {
    item_tint = COLOR;
}

float wake(float along, float head, float length) {
    float age = fract(head - along);
    float taper = max(1.0 - age / length, 0.0);
    return taper * taper * smoothstep(0.0, .016, age);
}

float loop_distance(float a, float b) {
    return abs(fract(a - b + .5) - .5);
}

void fragment() {
    vec4 art = texture(TEXTURE, UV);
    float opacity = art.a < .03 ? 0.0 : (art.a > .97 ? 1.0 : art.a);
    vec3 rgb = art.rgb;

    if (has_energy) {
        float closest = 1.0;
        float side = 0.0;
        float along = 0.0;
        for (int i = 0; i < 8; i++) {
            vec2 start = RIDGE[i];
            vec2 edge = RIDGE[(i + 1) % 8] - start;
            float u = clamp(dot(UV - start, edge) / dot(edge, edge), 0.0, 1.0);
            vec2 offset = UV - start - u * edge;
            float distance_to_edge = length(offset);
            if (distance_to_edge < closest) {
                closest = distance_to_edge;
                along = (float(i) + u) / 8.0;
                side = dot(offset, normalize(vec2(-edge.y, edge.x)));
            }
        }

        float lead = fract(TIME * .54);
        float tail = fract(lead + .48);
        float current = wake(along, lead, .29) + .67 * wake(along, tail, .22);
        float counterflow = .31 * wake(1.0 - along, fract(TIME * .39 + .27), .16);
        float flicker = .82 + .18 * sin(along * TAU * 23.0 - TIME * 13.0);
        float curl = .007 * sin(along * TAU * 15.0 - TIME * 8.6);
        float filament = (1.0 - smoothstep(.007, .025, max(closest - .016, abs(side - curl)))) * current * flicker;
        float outer = (1.0 - smoothstep(.012, .050, closest)) * (current + counterflow);
        float inner = (1.0 - smoothstep(.006, .023, abs(side - .018 - curl)))
            * (1.0 - smoothstep(.026, .043, closest)) * counterflow;

        float sparks = 0.0;
        for (int i = 0; i < 4; i++) {
            float corner = float(i) * .25;
            float charge = 1.0 - smoothstep(.012, .055, min(loop_distance(lead, corner), loop_distance(tail, corner)));
            vec2 pos = abs(UV - RIDGE[i * 2]);
            float ray = (1.0 - smoothstep(.003, .012, min(pos.x, pos.y)))
                * (1.0 - smoothstep(.006, .048, max(pos.x, pos.y)));
            float core = 1.0 - smoothstep(.006, .022, length(pos));
            sparks += charge * (.38 * ray + .63 * core);
        }

        float glow = clamp(.43 * outer + .64 * filament + .25 * inner + .75 * sparks, 0.0, 1.0);
        vec3 current_color = mix(vec3(.12, .58, 1.0), vec3(.79, .96, 1.0), clamp(filament + sparks, 0.0, 1.0));
        rgb = mix(rgb, current_color, .8 * glow);
        opacity = max(opacity, .74 * glow);
    }

    COLOR = vec4(rgb, opacity) * item_tint;
}
