shader_type canvas_item;
render_mode unshaded;
uniform float t;
uniform vec2 point;
uniform float charge;
uniform float flash;
uniform float wave;
uniform float strength=1.;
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
 vec2 d=UV*vec2(1920.,1080.)-point;
 float r=length(d);
 float angle=atan(d.y,d.x+.0001);
 vec2 dir=d/max(.001,r);
 float star=pow(abs(cos(angle*9.+t*.37)),54.);
 float hair=pow(n(dir*38.-t*.72),4.);
 float glow=beam(r,228.+flash*600.);
 float rim=beam(r-wave*1150.,13.+42.*wave)*smoothstep(0.,.1,wave)*(1.-wave);
 float stria=(star*.54+hair*1.5)*beam(r,542.);
 float x=charge*(glow*.84+stria+.7*beam(d.y,7.)*beam(d.x,606.))+rim*1.2;
 float v=flash*(.24+.96*glow+stria*.53);
 vec3 col=mix(vec3(1.,.62,.105),vec3(1.,.983,.88),sat(x*.63+.9*v));
 COLOR=vec4(col,sat(x+v)*strength);
}
