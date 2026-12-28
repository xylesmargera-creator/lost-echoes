shader_type canvas_item;
render_mode unshaded;
uniform float h = 1.0;
uniform float s = 1.0;
uniform float v = 1.0;
varying vec4 item_tint;
void vertex() { item_tint = COLOR; }
void fragment() {
    vec4 art = texture(TEXTURE, UV);
    float alpha = art.a < 0.03 ? 0.0 : (art.a > 0.97 ? 1.0 : art.a);
    float gray = dot(art.rgb, vec3(0.299, 0.587, 0.114));
    COLOR = vec4(mix(vec3(gray), art.rgb, s) * v, alpha) * item_tint;
}
