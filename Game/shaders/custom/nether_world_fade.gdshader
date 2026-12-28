shader_type canvas_item;
render_mode unshaded;
varying vec4 item_tint;

void vertex() {
    item_tint = COLOR;
}

void fragment() {
    vec4 art = texture(TEXTURE, UV);
    // Fade the complete illustrated space field at every edge while retaining
    // its visible central nebula. Never punch holes between the gas sheets.
    vec2 feather_xy = smoothstep(vec2(0.0), vec2(0.20), min(UV, vec2(1.0) - UV));
    float feather = feather_xy.x * feather_xy.y;
    COLOR = vec4(art.rgb, art.a * feather) * item_tint;
}
