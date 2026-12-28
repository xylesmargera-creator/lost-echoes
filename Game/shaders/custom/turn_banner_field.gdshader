shader_type canvas_item;
render_mode unshaded;

uniform float reveal : hint_range(0.0, 1.0) = 1.0;

void fragment() {
    // All light stays in the narrow field. Its ends dissolve into the battlefield.
    float x = abs(2.0 * UV.x - 1.0);
    float y = abs(2.0 * UV.y - 1.0);
    float front = mix(0.06, 1.14, reveal);
    float ends = (1.0 - smoothstep(0.48, 1.0, x)) * (1.0 - smoothstep(front - 0.14, front, x));
    float mist = (1.0 - smoothstep(0.38, 1.0, y)) * ends;
    float pulse = 0.88 + 0.12 * sin(TIME * 3.0);
    float bands = 0.5 + 0.5 * cos(y * 23.0 - TIME * 3.4);
    float rail_distance = abs(y - 0.67);
    float line = 1.0 - smoothstep(0.008, 0.026, rail_distance);
    float bloom = exp(-24.0 * rail_distance);
    float sweep = 0.5 + 0.5 * cos(10.0 * x - TIME * 4.5);
    float light = ends * (0.66 * line + 0.32 * bloom) * (0.73 + 0.27 * sweep);
    vec3 fill = COLOR.rgb * (0.19 + 0.20 * bands);
    vec3 rim = mix(COLOR.rgb, vec3(1.0), 0.23 + 0.23 * sweep);
    COLOR = vec4(mix(fill, rim, light), COLOR.a * max(mist * (0.48 + 0.12 * bands) * pulse, light));
}
