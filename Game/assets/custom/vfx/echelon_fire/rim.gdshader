shader_type canvas_item;
render_mode unshaded, blend_add;
uniform vec3 lit;
uniform vec2 hotspot;
uniform float power=0.;
uniform float fill=0.;
void fragment() {
    vec4 ink=COLOR;
    vec2 d=(UV/TEXTURE_PIXEL_SIZE-hotspot);
    vec2 scale=TEXTURE_PIXEL_SIZE*vec2(8.);
    float edge=texture(TEXTURE,UV-vec2(scale.x,0.)).a*texture(TEXTURE,UV+vec2(scale.x,0.)).a;
    edge*=texture(TEXTURE,UV-vec2(0.,scale.y)).a*texture(TEXTURE,UV+vec2(0.,scale.y)).a;
    float glint=(1.-edge)*.87+fill*.53;
    float energy=power*exp(-dot(d,d)*.0000045);
    vec3 outcol=glint*energy*lit+max(0.,energy-.4)*.26*vec3(1.,.51,.32);
    COLOR=vec4(outcol,ink.a);
}
