shader_type canvas_item;
render_mode unshaded;

uniform bool silhouette = false;
varying vec4 item_tint;

void vertex() {
    item_tint = COLOR;
}

void fragment() {
    vec4 art = texture(TEXTURE, UV);
    // Generated alpha has tiny residue in empty areas and near-opaque interiors.
    // Preserve antialiasing while making empty space clear and solid shapes opaque.
    float alpha = art.a < 0.03 ? 0.0 : (art.a > 0.97 ? 1.0 : art.a);
    COLOR = vec4(silhouette ? vec3(0.0) : art.rgb, alpha) * item_tint;
}
