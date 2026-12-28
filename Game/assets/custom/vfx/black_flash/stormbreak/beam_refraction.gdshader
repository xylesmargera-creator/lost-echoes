shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform sampler2D arena : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 field_size;
uniform vec2 canvas_scale = vec2(1.0);
uniform float horizontal_padding;
uniform float travel_time;
uniform float age;
uniform float front_distance;
uniform float strength;

float bell(float distance, float width) {
    float local = distance / width;
    return exp(-local * local);
}

void fragment() {
    float distance = (1.0 - UV.x) * field_size.x - horizontal_padding;
    float height = (UV.y - 0.5) * field_size.y;
    float side = sign(height);
    float flight_length = field_size.x - horizontal_padding * 2.0;
    float wake = front_distance - distance;
    float arrived = smoothstep(-34.0, 32.0, wake) * smoothstep(-40.0, 44.0, distance);
    float local_age = max(0.0, age - max(distance, 0.0) * travel_time / flight_length);
    float flank = abs(height) - (83.0 + 34.0 * smoothstep(0.0, 0.26, local_age)
        + 11.0 * sin(distance * 0.023 + side * 0.9 - age * 29.0));
    float inner = bell(flank, 29.0);
    float outer = bell(flank - 28.0, 24.0);
    float leading = 0.48 + 0.52 * bell(wake - 9.0, 98.0);
    float ripple = sin(distance * 0.022 - age * 31.0 + side * 1.0);
    float falloff = arrived * (0.50 + 0.50 * exp(-local_age * 5.3)) * strength;
    float screen_mask = smoothstep(0.0, 0.045, UV.y) * (1.0 - smoothstep(0.955, 1.0, UV.y));

    vec2 shift = vec2((10.0 + 9.0 * ripple) * (inner - outer * 0.76),
        side * (29.0 + 7.0 * ripple) * (inner - outer * 0.61));
    vec2 minimum_uv = SCREEN_PIXEL_SIZE * 0.5;
    vec2 sample_uv = clamp(SCREEN_UV + shift * falloff * leading * canvas_scale * SCREEN_PIXEL_SIZE,
        minimum_uv, vec2(1.0) - minimum_uv);
    vec3 displaced = textureLod(arena, sample_uv, 0.0).rgb;
    COLOR = vec4(displaced, clamp((inner + outer * 0.78) * arrived * strength, 0.0, 1.0) * screen_mask);
}
