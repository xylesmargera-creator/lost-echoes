shader_type canvas_item;
render_mode unshaded, blend_add;

uniform vec4 tint : source_color = vec4(0.71, 0.29, 1.0, 1.0);

void fragment() {
    vec4 pose = texture(TEXTURE, UV);
    vec2 sample_step = TEXTURE_PIXEL_SIZE * 7.0;
    float inner = min(texture(TEXTURE, UV - vec2(sample_step.x, 0.0)).a,
                      texture(TEXTURE, UV + vec2(sample_step.x, 0.0)).a);
    inner = min(inner, min(texture(TEXTURE, UV - vec2(0.0, sample_step.y)).a,
                           texture(TEXTURE, UV + vec2(0.0, sample_step.y)).a));
    float edge = max(0.0, pose.a - inner);
    float value = dot(pose.rgb, vec3(0.2126, 0.7152, 0.0722));
    vec3 glow = tint.rgb * (0.32 + value * 0.48 + edge * 0.52);
    COLOR = vec4(glow, pose.a * COLOR.a);
}
