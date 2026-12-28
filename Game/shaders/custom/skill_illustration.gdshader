shader_type canvas_item;
render_mode unshaded;
uniform float h = 1.0;
uniform float s = 1.0;
uniform float v = 1.0;
uniform float image_zoom = 1.0;
varying vec4 item_tint;
void vertex() { item_tint = COLOR; }
void fragment() {
    vec2 sample_uv = (UV - vec2(0.5)) / max(image_zoom, 1.0) + vec2(0.5);
    vec4 art = texture(TEXTURE, sample_uv);
    float mask = step(length(UV - vec2(0.5)), 0.5);
    float gray = dot(art.rgb, vec3(0.299, 0.587, 0.114));
    COLOR = vec4(mix(vec3(gray), art.rgb, s) * v, art.a * mask) * item_tint;
}
