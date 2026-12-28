shader_type canvas_item;
render_mode unshaded;
uniform vec2 gaze;
uniform float blink;

void fragment() {
    // Inside the painted almond only. Move the iris with a fixed silver rim.
    vec2 p = UV - vec2(0.5, 0.502);
    float edge = 0.204 * max(0.0, 1.0 - pow(abs(p.x) / 0.355, 1.85));
    float inner = smoothstep(0.0, 0.018, edge - abs(p.y));
    vec4 ink = texture(TEXTURE, UV);
    if (inner > 0.0) {
        vec2 shift = gaze * (1.0 - smoothstep(0.19, 0.34, abs(p.x)));
        vec3 iris = texture(TEXTURE, UV - shift).rgb;
        float lid = smoothstep(edge * (1.0 - blink), edge * (1.0 - blink) + 0.009, abs(p.y) + 0.009 * blink);
        ink.rgb = mix(ink.rgb, mix(iris, vec3(0.075,0.021,0.128), lid), inner);
    }
    COLOR = ink;
}
