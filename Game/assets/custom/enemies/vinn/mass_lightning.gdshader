shader_type canvas_item;
render_mode unshaded;

// Recolor the inherited fracture meshes and lightning on this layer only.
uniform float blue_shift;
void fragment() {
    vec3 c=COLOR.rgb;
    vec3 cold=vec3(.025*c.r+.42*c.b+.32*c.g,
                   .18*c.r+.86*c.g+.19*c.b,
                   .94*c.r+.41*c.b);
    COLOR=vec4(mix(c,cold,blue_shift),COLOR.a);
}
