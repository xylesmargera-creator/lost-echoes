shader_type canvas_item;
render_mode unshaded;
uniform float t;
uniform float kind;
uniform float focus;
uniform float reveal;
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

void fragment(){
 vec2 p=(UV-.5)*2.;
 vec2 q=abs(p)*vec2(.675,1.);
 vec2 d=q-vec2(.516,.777);
 float k=max(d.x,d.y);
 float a=atan(p.y,p.x+.0001);
 float heat=fb(vec2(p.x*3.,p.y*4.-t));
 float aura=beam(k,.087)*.54;
 vec3 light=vec3(1.,.76,.18);
 float v=0.;
 if(kind<.5){
   float lava=n(vec2(9.*cos(a-t),7.*sin(a-t)));
   v=beam(k-.045*(lava-.17),.016)*(.38+lava)*(.82+.61*sin(3.*a-t*5.));
   v+=beam(k-.036,.003)*smoothstep(-.1,.4,cos(a*2.-t*3.));
   light=mix(vec3(1.,.388,.015),vec3(1.,.988,.61),sat(v));
 }else if(kind<1.5){
   v=pow(max(0.,cos(28.*a+t*.88)),12.)*beam(k,.12)*.88+beam(k,.006);
   light=vec3(1.,.923,.612);
 }else{
   float fog=fb(p*vec2(7.,4.)+vec2(0.,t*1.6));
   float curl=k+(fog-.63)*.28;
   v=beam(curl,.044)*.88+beam(k,.012);
   light=mix(vec3(.314,.094,.526),vec3(1.,.97,.865),smoothstep(.38,.57,heat+.16*sin(a*3.+t*3.)));
 }
 float sheen=beam(p.x+.52*p.y-mix(-1.6,1.6,reveal),.18)*step(k,.01);
 COLOR=vec4(light,sat(focus*(v+aura*.66)+sheen*.54)*(1.-smoothstep(.135,.195,k)));
}
