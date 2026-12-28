shader_type canvas_item;
render_mode unshaded;
varying vec4 item_tint;
uniform vec2 region_origin=vec2(0.0);
uniform vec2 region_size=vec2(1.0);
void vertex(){item_tint=COLOR;}
void fragment(){
    vec4 art=texture(TEXTURE,UV);vec2 p=abs((UV-region_origin)/region_size-vec2(.5));
    float distance=max(max(p.x,p.y)-.5,(p.x+p.y-.72)*.7071);
    art.a*=1.0-smoothstep(-.006,.0,distance);COLOR=art*item_tint;
}
