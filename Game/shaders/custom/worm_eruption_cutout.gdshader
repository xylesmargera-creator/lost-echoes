shader_type canvas_item;
render_mode unshaded;
uniform float ground_y = 10000.0;
varying vec2 world_pixel;
varying vec4 item_tint;
void vertex() {
    world_pixel = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
    item_tint = COLOR;
}
void fragment() {
    vec4 art = texture(TEXTURE, UV);
    float alpha = art.a < 0.03 ? 0.0 : (art.a > 0.97 ? 1.0 : art.a);
    if (world_pixel.y > ground_y) alpha = 0.0;
    COLOR = vec4(art.rgb, alpha) * item_tint;
}
