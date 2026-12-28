shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float reveal : hint_range(0.0, 1.0) = 0.0;

float hash21(vec2 cell) {
    return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

float cloud(vec2 point) {
    vec2 cell = floor(point);
    vec2 part = smoothstep(vec2(0.0), vec2(1.0), fract(point));
    return mix(mix(hash21(cell), hash21(cell + vec2(1.0, 0.0)), part.x),
               mix(hash21(cell + vec2(0.0, 1.0)), hash21(cell + vec2(1.0)), part.x), part.y);
}

void fragment() {
    vec4 surface = texture(screen_texture, SCREEN_UV);
    if (surface.a > 0.0001) {
        surface.rgb /= surface.a;
    }
    float density = (1.0 - UV.y) * 0.63 + cloud(UV * vec2(4.0, 6.0)) * 0.23
                    + cloud(UV * vec2(9.0, 12.0)) * 0.14;
    float front = mix(-0.22, 1.26, reveal);
    float visible = smoothstep(density - 0.11, density + 0.17, front);
    vec3 mist = vec3(0.25, 0.13, 0.38);
    COLOR = vec4(mix(mist, surface.rgb, smoothstep(0.05, 0.97, visible)), surface.a * visible);
}
