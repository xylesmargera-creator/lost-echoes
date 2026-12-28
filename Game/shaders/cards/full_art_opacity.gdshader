shader_type canvas_item;
render_mode unshaded;

varying vec4 card_tint;
uniform float sealed : hint_range(0.0, 1.0) = 0.0;
uniform bool frame_overlay_enabled = false;
uniform float frame_art_scale = 1.0;
uniform vec2 frame_art_offset_pixels = vec2(0.0);
uniform sampler2D frame_overlay : source_color, filter_linear;

void vertex() {
    card_tint = COLOR;
}

void fragment() {
    vec4 artwork = texture(TEXTURE, UV);
    if (frame_overlay_enabled) {
        vec2 inset = min(UV, 1.0 - UV);
        float inner = step(0.057, inset.x) * step(0.061, inset.y) * step(0.151, inset.x + inset.y);
        float ratio = float(textureSize(TEXTURE, 0).x) / float(textureSize(TEXTURE, 0).y) / (5.0 / 7.0);
        vec2 crop = vec2(min(1.0, 1.0 / ratio), min(1.0, ratio));
        vec2 art_offset = frame_art_offset_pixels / vec2(1060.0, 1484.0);
        artwork = texture(TEXTURE, 0.5 + (UV - 0.5 - art_offset) * crop / frame_art_scale);
        vec4 frame = texture(frame_overlay, UV);
        float art_alpha = artwork.a * inner;
        float alpha = frame.a + art_alpha * (1.0 - frame.a);
        artwork = vec4((frame.rgb * frame.a + artwork.rgb * art_alpha * (1.0 - frame.a)) / max(alpha, 0.001), alpha);
    }
    // Generated interiors range from alpha 244-254. Keep their intended
    // solid illustration opaque without flattening the transparent silhouette.
    if (artwork.a >= 0.95) {
        artwork.a = 1.0;
    }
    float grey = dot(artwork.rgb, vec3(0.299, 0.587, 0.114));
    artwork.rgb = mix(artwork.rgb, vec3(grey * 0.8), sealed);
    COLOR = artwork * card_tint;
}
