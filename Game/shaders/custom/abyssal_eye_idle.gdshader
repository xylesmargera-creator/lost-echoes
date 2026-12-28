shader_type canvas_item;
render_mode unshaded;

uniform float idle_seconds = 0.0;
uniform bool cutout = true;
varying vec4 item_tint;

void vertex() {
    item_tint = COLOR;
}

void fragment() {
    vec4 art = texture(TEXTURE, UV);
    vec3 rgb = art.rgb;

    // Fit the animation to the painted inner aperture. The rim and fissure keep their original UVs.
    const vec2 source_size = vec2(1536.0, 1024.0);
    const vec2 eye_center = vec2(768.0, 507.0);
    vec2 p = UV * source_size - eye_center;
    if (abs(p.x) < 230.0 && p.y > -110.0 && p.y < 117.0) {
        float arc = sqrt(max(1.0 - pow(abs(p.x) / 230.0, 2.0), 0.0));
        float upper = -110.0 * arc;
        float lower = 117.0 * arc;
        float aperture = (1.0 - smoothstep(198.0, 230.0, abs(p.x)))
            * smoothstep(upper, upper + 10.0, p.y)
            * (1.0 - smoothstep(lower - 10.0, lower, p.y));

        if (aperture > 0.0) {
            float t = idle_seconds;
            float glance = -24.0 * smoothstep(0.35, 1.90, t)
                + 49.0 * smoothstep(2.34, 4.36, t) - 25.0 * smoothstep(4.80, 5.55, t);
            vec2 gaze = vec2(glance, -0.19 * glance);
            float iris = 1.0 - smoothstep(0.54, 1.0, length(p / vec2(181.0, 119.0)));
            vec3 moving_iris = texture(TEXTURE, UV - gaze / source_size).rgb;
            rgb = mix(rgb, moving_iris, iris * aperture);

            float blink = smoothstep(5.85, 6.20, t) * (1.0 - smoothstep(6.39, 6.91, t));
            float crease = 23.0 * arc;
            float upper_edge = mix(upper - 4.0, crease + 2.0, blink);
            float lower_edge = mix(lower + 4.0, crease - 2.0, blink);
            float lid = max(1.0 - smoothstep(upper_edge - 2.5, upper_edge + 2.5, p.y),
                smoothstep(lower_edge - 2.5, lower_edge + 2.5, p.y));
            float line = 1.0 - smoothstep(1.4, 4.5, abs(p.y - crease));
            vec3 lid_color = mix(vec3(0.105, 0.039, 0.176), vec3(0.225, 0.090, 0.350),
                exp(-0.027 * min(abs(p.y - upper_edge), abs(p.y - lower_edge))));
            lid_color *= 1.0 - 0.46 * line * smoothstep(0.84, 1.0, blink);
            rgb = mix(rgb, lid_color, lid * aperture);
        }
    }

    float alpha = art.a;
    if (cutout) alpha = art.a < 0.03 ? 0.0 : (art.a > 0.97 ? 1.0 : art.a);
    COLOR = vec4(rgb, alpha) * item_tint;
}
