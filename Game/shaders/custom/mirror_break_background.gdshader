shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture,filter_linear,repeat_disable;
uniform vec2 shift;
uniform float zoom;
uniform float dim;
void fragment(){
    vec2 uv=clamp((SCREEN_UV-shift)/zoom,vec2(.0001),vec2(.9999));
    vec3 rgb=texture(scene,uv).rgb;
    COLOR=vec4(rgb*mix(vec3(1.),vec3(.235,.225,.30),dim),1.);
}
