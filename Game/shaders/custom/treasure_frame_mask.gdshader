shader_type canvas_item;
render_mode unshaded;

// Full-scene frames share one stationary background. Blend only the chest
// region so tiny image-generation changes elsewhere never animate the floor.
void fragment() {
    vec4 art = texture(TEXTURE, UV);
    vec2 edge = min(UV - vec2(0.31, 0.22), vec2(0.69, 0.88) - UV);
    float mask = smoothstep(0.0, 0.012, min(edge.x, edge.y));
    COLOR = vec4(art.rgb, art.a * mask);
}
