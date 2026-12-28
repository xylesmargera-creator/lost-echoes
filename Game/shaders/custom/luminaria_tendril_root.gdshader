shader_type canvas_item;
varying vec4 item_tint;
void vertex() { item_tint = COLOR; }
void fragment() {
    vec4 art = texture(TEXTURE, UV) * item_tint;
    // Blend the cut root into the mouth instead of stacking visible hard edges.
    art.a *= smoothstep(0.0, 0.16, UV.x);
    COLOR = art;
}
