shader_type canvas_item;
render_mode unshaded;

// Read the painted arena before the combatants, status bars and HUD are drawn.
uniform sampler2D arena : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 viewport_size;
uniform vec2 origin;
uniform float radius;
uniform float intensity;
// A nonzero stage scale selects the stronger field reversal. Ward keeps
// its original screen-space spacing, displacement and crimson highlights.
uniform float nova_scale = 0.0;
uniform float blue_shift = 0.0;

float bell(float x) { return exp(-x*x); }

// A narrow compression followed by a broader rebound. Each component is
// continuous on both sides of the crest, so the painting returns in place.
// x = signed radial displacement, y = shadow, z = refraction highlight.
vec3 pulse(float d, float width) {
    float x = d / width;
    float front = bell(x - 0.24);
    float wake = bell((x + 1.24) * 0.80);
    return vec3(0.69 * wake - front, bell((x + 0.12) * 1.8), bell((x - 0.49) * 3.4));
}

void fragment() {
    vec2 p = SCREEN_UV * viewport_size - origin;
    float r = length(p);
    float scale_px = nova_scale > 0.0 ? nova_scale : 1.0;
    float wave_radius = radius / scale_px;
    r /= scale_px;
    float d = r - wave_radius;
    vec4 result = vec4(0.0);
    if (d < 164.0 && d > -650.0 && r > 78.0) {
        vec2 n = p / max(r * scale_px, 1.0);
        float w = 44.0 + 0.018 * r;
        // The wakes spread apart as the wave travels. Vary only the light
        // around the circumference, keeping the geometry circular.
        float a = atan(n.y, n.x);
        float gleam = 0.54 + 0.26 * cos(5.0*a + radius*0.003) + 0.20 * sin(11.0*a - radius*0.005);
        vec3 field = pulse(d,w)
                   + 0.58 * pulse(d + 186.0 + 0.034*r, w*0.84)
                   + 0.29 * pulse(d + 331.0 + 0.059*r, w*0.73);
        float gain = intensity * smoothstep(78.0,170.0,r) / (1.0 + 0.00072*r);
        gain *= smoothstep(-650.0,-543.0,d) * (1.0 - smoothstep(110.0,164.0,d));
        // Feather the displacement near a screen edge instead of stretching
        // the border pixels across the moving wave.
        vec2 margin = min(SCREEN_UV, 1.0 - SCREEN_UV) * viewport_size;
        float edge = smoothstep(0.0,48.0,min(margin.x,margin.y));
        vec2 normal_uv = n * edge / viewport_size;
        if (nova_scale > 0.0) {
            normal_uv *= 1.64 * scale_px;
        }
        vec2 bent = SCREEN_UV + normal_uv * (34.0 * gain * field.x);
        vec2 split = normal_uv * gain * (2.4*field.x - 1.7*field.z);
        vec3 col = texture(arena,bent).rgb;
        col.r = texture(arena,bent + split).r;
        col.b = texture(arena,bent - 0.64*split).b;
        col *= 1.0 - gain*field.y*vec3(0.32,0.51,0.44);
        float light = field.z * (0.28 + 0.72*gleam);
        vec3 crest = mix(vec3(0.37,0.043,0.077),vec3(.041,.20,.63),blue_shift);
        vec3 wake = mix(vec3(0.085,0.002,0.012),vec3(.005,.031,.17),blue_shift);
        if (nova_scale > 0.0) {
            light *= 1.78;
            col *= 1.0 - gain*field.y*.33;
        }
        col += gain * (crest*light + wake*abs(field.x));
        result = vec4(col,1.0);
    }
    COLOR = result;
}
