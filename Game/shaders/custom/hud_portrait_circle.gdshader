shader_type canvas_item;
render_mode unshaded;
varying vec4 item_tint;
uniform vec2 region_origin = vec2(0.085, 0.0);
uniform vec2 region_size = vec2(0.83);

void vertex() { item_tint = COLOR; }

void fragment() {
    vec4 art = texture(TEXTURE, UV);
    if (art.a < 0.03) art.a = 0.0;
    else if (art.a > 0.97) art.a = 1.0;
    // MaiPortrait samples an AtlasTexture region, so its UVs are in the full
    // source image. Remap that region before masking the displayed circle.
    vec2 local_uv = (UV - region_origin) / region_size;
    float radius = length(local_uv - vec2(0.5));
    art.a *= 1.0 - smoothstep(0.49, 0.5, radius);
    COLOR = art * item_tint;
}
