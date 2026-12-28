shader_type canvas_item;
render_mode unshaded;
void fragment() {
    vec4 tex=texture(TEXTURE,UV);
    float light=dot(tex.rgb,vec3(0.299,0.587,0.114));
    vec3 ink=mix(vec3(0.30,0.34,0.50),vec3(0.94,0.95,1.0),clamp(light*1.4,0.0,1.0));
    COLOR=vec4(ink,tex.a*COLOR.a);
}
