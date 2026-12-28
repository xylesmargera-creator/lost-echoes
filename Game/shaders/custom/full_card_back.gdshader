shader_type canvas_item;
render_mode unshaded;

varying vec4 item_tint;
void vertex() { item_tint = COLOR; }
void fragment() {
    // Complete finished card art at its original UVs; no atlas/screenshot crop.
    vec4 art = texture(TEXTURE, UV);
    if (art.a < 0.025) { art.a = 0.0; }
    else if (art.a >= 0.98) { art.a = 1.0; }
    COLOR = art * item_tint;
}
