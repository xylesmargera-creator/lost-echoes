shader_type canvas_item;
render_mode unshaded;
// Keep the actual gray combat pixels, clipped by the current pose's alpha.
// The player is composited below Angel and the front layer, above the terrain.
uniform sampler2D plate:filter_linear,repeat_disable;
void fragment(){
    vec4 body=texture(TEXTURE,UV);
    vec3 src=texture(plate,SCREEN_UV).rgb;
    float gray=dot(src,vec3(.2126,.7152,.0722));
    COLOR=vec4(gray*vec3(.93,.95,1.),smoothstep(.01,.94,body.a));
}
