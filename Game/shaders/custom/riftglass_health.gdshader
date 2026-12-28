shader_type canvas_item;
render_mode unshaded;

// Layout units, independent of the window scale. Each bar owns its material.
uniform vec2 bar_size = vec2(250.0, 22.0);
uniform float health : hint_range(0.0, 1.0) = 1.0;
uniform float trail : hint_range(0.0, 1.0) = 1.0;
uniform float poison_start : hint_range(0.0, 1.0) = 1.0;
uniform float doom_end : hint_range(0.0, 1.0) = 0.0;
uniform bool infinite = false;
uniform bool guarded = false;

vec3 ruby(float t) {
    vec3 c = mix(vec3(255,177,148), vec3(255,115,105), clamp(t / .06, 0.0, 1.0));
    c = mix(c, vec3(255,77,87), clamp((t - .06) / .09, 0.0, 1.0));
    c = mix(c, vec3(236,35,65), clamp((t - .15) / .29, 0.0, 1.0));
    c = mix(c, vec3(193,19,57), clamp((t - .44) / .27, 0.0, 1.0));
    c = mix(c, vec3(132,12,50), clamp((t - .71) / .23, 0.0, 1.0));
    return mix(c, vec3(182,23,64), smoothstep(.94, 1.0, t)) / 255.0;
}

void fragment() {
    vec2 half_size = bar_size * .5;
    vec2 p = (UV - .5) * bar_size;
    // Inward distance from the silver hexagon. The sloped faces are 45 degrees.
    vec2 outer = half_size - vec2(1.0);
    float slope = (outer.x - abs(p.x) - abs(p.y)) * .70710678;
    float depth = min(outer.y - abs(p.y), slope);
    float aa = max(.45, .5 * fwidth(depth));
    float t = clamp(.5 + p.y / (2.0 * outer.y), 0.0, 1.0);
    vec3 metal = mix(vec3(.98,.94,.89), vec3(.32,.33,.51), pow(1.0 - abs(t * 2.0 - 1.0), .58));
    metal *= 1.0 - .10 * t;
    if (guarded) {
        metal = mix(metal, vec3(.38,.84,1.0), .65);
    }
    vec3 frame = mix(vec3(.024,.024,.098), metal, smoothstep(-aa, aa, depth));
    // Keep a little more metal on the pointed caps.
    float bevel = mix(1.0, 1.55, smoothstep(outer.x - outer.y, outer.x, abs(p.x)));
    frame = mix(frame, vec3(.065,.049,.12), smoothstep(bevel-aa, bevel+aa, depth));

    const float inset = 2.25;
    vec2 inner = outer - vec2(inset * 1.41421356, inset);
    float v = clamp(.5 + p.y / (2.0 * inner.y), 0.0, 1.0);
    float u = clamp(.5 + p.x / max(2.0 * inner.x, 1.0), 0.0, 1.0);
    vec3 channel = mix(vec3(.095,.059,.14), vec3(.19,.09,.18), smoothstep(0.0, .6, v));
    channel = mix(channel, vec3(.145,.067,.145), smoothstep(.6, 1.0, v));
    if (u < trail && u >= health) {
        channel = mix(vec3(1.0,.73,.36), vec3(.77,.24,.08), v);
    }
    if (u < health || health >= 1.0) {
        float gloss = 1.0 - smoothstep(.09, .24, abs(v - (.21 - .08*u)));
        channel = mix(ruby(v), vec3(1.0,.87,.85), .12 * gloss);
        if (infinite) {
            channel = mix(vec3(.92,.88,1.0), vec3(.48,.37,.69), v);
        } else if (poison_start < health && u >= poison_start) {
            channel = mix(vec3(.79,1.0,.40), vec3(.19,.44,.085), v);
        } else if (u < doom_end) {
            float wave = .5 + .5 * sin(p.x*.095 + sin(p.y*.54 + TIME) + TIME*1.6);
            channel = mix(vec3(.30,.12,.48), vec3(.72,.23,.70), wave);
        } else if (health < 1.0) {
            float edge = (health - u) * 2.0 * inner.x;
            channel = mix(channel, vec3(1.0,.69,.65), 1.0 - smoothstep(.8, 1.55, edge));
        }
    }
    // Clip every state to the very same channel, including the two tips at full HP.
    vec3 color = mix(frame, channel, smoothstep(inset-aa, inset+aa, depth));
    COLOR *= vec4(color, smoothstep(-1.0-aa, -1.0+aa, depth));
}
