shader_type canvas_item;
render_mode unshaded;
uniform float angle = 0.0;

void fragment() {
    // The yoke is anchored. Rotate the barrel behind its central mount.
    vec2 d = UV - vec2(.5);
    float c = cos(angle);
    float s = sin(angle);
    vec2 barrel = vec2(c*d.x + s*d.y, c*d.y - s*d.x) + vec2(.5);
    vec4 body = texture(TEXTURE, UV);
    vec4 head = texture(TEXTURE, barrel);
    // Keep the cylindrical shell intact behind the round hinge even at full tilt.
    head.a *= 1.0-smoothstep(.633,.641,barrel.y);
    float hinge = 1.0-smoothstep(.141,.147,length(vec2(d.x,min(d.y,0.))));
    float plinth = smoothstep(.658,.674,UV.y);
    float stand = max(hinge,plinth);
    COLOR = mix(head,body,stand);
}
