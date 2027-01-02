shader_type canvas_item;
render_mode unshaded;

void fragment() {
    vec2 d = 6.0 * TEXTURE_PIXEL_SIZE;
    vec4 ink = texture(TEXTURE, UV);
    float inner = texture(TEXTURE, UV + vec2(d.x, 0.)).a * texture(TEXTURE, UV - vec2(d.x, 0.)).a
        * texture(TEXTURE, UV + vec2(0., d.y)).a * texture(TEXTURE, UV - vec2(0., d.y)).a;
    float light = dot(ink.rgb, vec3(.23, .68, .09));
    vec3 gold = mix(vec3(1., .57, .012), vec3(1., .97, .04), light);
    COLOR = vec4(mix(vec3(1., 1., .58), gold, inner), COLOR.a * (1. - .18 * inner));
}
