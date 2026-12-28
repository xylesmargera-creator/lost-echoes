shader_type canvas_item;
render_mode unshaded;
uniform float progress=0.;
varying vec2 coord;
float h(vec2 p){
 vec3 a=fract(vec3(p.xyx)*vec3(.1031,.11369,.13787));
 a+=dot(a,a.yzx+19.19);
 return fract((a.x+a.y)*a.z);
}
float n(vec2 p){
 vec2 a=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(h(a),h(a+vec2(1,0)),f.x),mix(h(a+vec2(0,1)),h(a+1.),f.x),f.y);
}
float fb(vec2 p){return n(p)*.54+n(p*2.35+11.)*.28+n(p*4.77-5.)*.13+n(p*9.51)*.05;}
float beam(float x,float w){return exp(-abs(x)/w);}
float sat(float x){return clamp(x,0.,1.);}

void vertex(){coord=VERTEX/vec2(380.,532.);}
void fragment(){
 vec2 d=(coord-.5)*vec2(.72,1.);
 float flame=fb(coord*10.+vec2(0.,progress*1.6));
 float front=length(d)+.21*(flame-.5)+.028*n(coord*82.)+.07*d.y-mix(-.15,.84,progress);
 float ember=beam(front,.034);
 vec3 gold=mix(vec3(1.,.51,.02),vec3(1.,1.,.91),beam(front,.016));
 COLOR=vec4(mix(COLOR.rgb,gold,sat(ember*2.35)),COLOR.a*smoothstep(-.012,.003,front));
}
