shader_type canvas_item;
render_mode unshaded;
uniform vec3 light_tint;
uniform float strength;
uniform float flash;
void fragment(){
    vec4 ink=texture(TEXTURE,UV);
    vec2 s=TEXTURE_PIXEL_SIZE*vec2(8.);
    float n=texture(TEXTURE,UV-vec2(0.,s.y)).a*texture(TEXTURE,UV+vec2(0.,s.y)).a;
    n*=texture(TEXTURE,UV-vec2(s.x,0.)).a*texture(TEXTURE,UV+vec2(s.x,0.)).a;
    vec3 interior=ink.rgb*.6+vec3(.037,.013,.046)+flash*light_tint*.13;
    COLOR=vec4(mix(interior,light_tint*1.32,1.-n),strength*ink.a);
}