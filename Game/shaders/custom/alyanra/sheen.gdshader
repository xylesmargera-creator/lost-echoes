shader_type canvas_item;
render_mode unshaded;
uniform float charge;
uniform float sweep;
void fragment(){
 float shine=exp(-abs(UV.x+.48*UV.y-sweep)/.074);
 vec3 light=vec3(1.,.80,.34);
 COLOR.rgb+=light*(charge*.45+shine*.80);
}
