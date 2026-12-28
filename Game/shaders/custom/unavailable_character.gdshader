shader_type canvas_item;
varying vec4 tint;

void vertex() { tint = COLOR; }

void fragment() {
    vec4 art = texture(TEXTURE, UV);
    float grey = dot(art.rgb, vec3(0.2126, 0.7152, 0.0722));
    COLOR = vec4(vec3(grey * 0.65), art.a) * tint;
}
