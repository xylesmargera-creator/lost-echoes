shader_type canvas_item;
render_mode unshaded;
uniform sampler2D capture: hint_screen_texture,filter_linear,repeat_disable;
uniform vec2 focus;
uniform float phase;

float hash(vec2 p){return fract(sin(dot(p,vec2(57.34,93.22)))*37143.13);}
float fog(vec2 p){
 vec2 i=floor(p),u=fract(p);u=u*u*(3.0-2.0*u);
 return mix(mix(hash(i),hash(i+vec2(1.,0.)),u.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),u.x),u.y);
}
void fragment(){
 float t=phase;
 vec2 v=SCREEN_UV-focus;
 vec2 p=v*vec2(1.7778,1.);
 float r=length(p);
 float a=atan(p.y,p.x+.00001);
 float edge=smoothstep(.15,.83,r);
 float charge=smoothstep(.61,1.12,t)*(1.-smoothstep(1.15,1.244,t));
 float slam=smoothstep(1.169,1.248,t)*(1.-smoothstep(1.28,1.58,t));
 float rush=smoothstep(1.75,2.38,t);
 float pull=smoothstep(.12,.83,t)*(1.-smoothstep(1.03,1.45,t));
 float wave=exp(-abs(r-(t-1.228)*2.27)*22.)*step(1.22,t);
 float strength=.24*charge+slam+.6*rush;
 vec2 uv=SCREEN_UV+v*(-.037*wave+.022*pull-.044*slam);
 vec2 chroma=v*edge*(.012*strength+.002*pull);
 vec3 c=vec3(0.);
 for(int i=0;i<5;i++){
  vec2 q=uv-v*edge*(.015*strength+.002*pull)*float(i);
  c+=vec3(texture(capture,q+chroma).r,texture(capture,q).g,texture(capture,q-chroma).b)*.2;
 }
 vec2 dir=vec2(cos(a),sin(a));
 float space=fog(dir*8.+r*2.+t*.73)*.55+fog(dir*16.-r*2.+t*1.3)*.35+fog(dir*32.+r*3.-t)*.1;
 float border=smoothstep(.34,.83,r+.32*(space-.52));
 float shadow=.55*(1.-smoothstep(.0,.67,t))+.18+charge*.49;
 c=mix(c*vec3(.76,.55,.88),c,smoothstep(.0,.78,t));
 c*=1.-shadow*mix(.18,1.,border);
 c*=1.-min(.80,(.3+.64*charge+.37*rush)*border);
 c+=vec3(.078,.013,.162)*border*space;
 float ray=(pow(fog(dir*88.+t*.48),8.)+.7*pow(fog(dir*43.-t*.71),6.))*smoothstep(.21,.81,r);
 c+=vec3(.49,.24,.87)*strength*(ray*2.7+.35*wave);
 c+=vec3(.26,.06,.47)*exp(-9.*r)*(.66+charge);
 c+=vec3(.24,.09,.46)*slam*exp(-r*1.73);
 COLOR=vec4(c,1.);
}
