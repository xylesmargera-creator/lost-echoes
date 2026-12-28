shader_type canvas_item;
uniform vec4 tint : source_color;
uniform float amount : hint_range(0.0,1.0)=0.0;
uniform bool reverse=false;
uniform float pixel_width=248.0;
uniform float pixel_height=20.0;
void fragment() {
    float x=reverse ? 1.0-UV.x : UV.x;
    // The frame's center diamond and outer arrowhead taper in opposite
    // directions. Clip the surface to their inner edges on both halves.
    float y_distance=abs(UV.y-0.5)*pixel_height;
    float inner_edge=max(0.0,6.5-y_distance*0.73);
    float outer_edge=pixel_width-y_distance*0.78;
    float inside=step(inner_edge,x*pixel_width)*step(x*pixel_width,outer_edge);
    float filled=amount<=0.0 ? 0.0 : step(x,amount);
    vec3 ink=vec3(0.010,0.012,0.030);
    float plane=UV.y<0.22 ? 1.22 : UV.y>0.78 ? 0.56 : 0.94;
    float streak=pow(max(0.0,1.0-abs(UV.y-0.35)*8.0),2.0)*0.25;
    float motion=0.90+0.10*sin(x*18.0-TIME*1.5);
    vec3 energy=tint.rgb*(plane*motion+streak)+vec3(0.035,0.025,0.055);
    COLOR=vec4(mix(ink,energy,filled),inside)*COLOR;
}
