shader_type canvas_item;
render_mode unshaded, blend_add;

void fragment() {
    float opacity = texture(TEXTURE, UV).a;
    COLOR = vec4(1.0, 0.025, 0.045, opacity * COLOR.a);
}
