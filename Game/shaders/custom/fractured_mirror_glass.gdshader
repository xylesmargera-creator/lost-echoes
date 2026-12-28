shader_type canvas_item;
render_mode unshaded;
uniform float turn = 0.0;
void fragment() {
    vec4 art = texture(TEXTURE, UV);
    float gloss = 0.032 * turn + 0.012 * turn * sin((UV.x + UV.y) * 12.0);
    COLOR = vec4(art.rgb * (1.0 + gloss), art.a * COLOR.a);
}
