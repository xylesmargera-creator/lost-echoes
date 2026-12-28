shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"

// A scatter of pale stars falls into the blue light, which rises around the Echo.
const vec3 cobalt=vec3(0.028,0.22,1.0);
const vec3 rim=vec3(0.13,0.74,1.0);
const vec3 snow=vec3(0.78,1.0,1.0);
float star4(vec2 p,float a,float b) {
 vec2 uvStar=abs(p/vec2(a,b));
 float d=sqrt(uvStar.x)+sqrt(uvStar.y);
 return 1.0-smoothstep(0.85,1.08,d);
}
vec3 reward_light(vec2 p,vec3 bg) {
 float d=t, z=aux;
 if(z<=0.0 || d<-0.67||d>2.36)return bg;
 vec2 q=(p-at)/z;
 float r=length(q);
 if(r>390.0)return bg;
 float m=ramp(-0.63,-0.12,d)*ramp(1.95,0.47,d);
 float expansion=ramp(-0.095,0.57,d);
 float pop=ramp(-0.19,0.035,d)*ramp(0.42,0.035,d);
 float sweep=ramp(-0.09,0.97,d);
 float settle=ramp(0.21,1.89,d);
 float glow=ramp(-0.28,0.14,d)*ramp(1.89,0.41,d);
 vec3 ray=vec3(0.0);
 float h=-q.y+15.0;
 float th=atan(q.y,q.x);
 float tex=fbm(q*0.021+vec2(0.1,0.62)*d);
 float skywidth=34.0+expansion*99.0;
 float col=h/skywidth;
 float hmask=ramp(-40.0,16.0,h)*ramp(240.0,73.0,h)*gaus(q.x,skywidth*0.97);
 float curtain=fbm(vec2(0.077*q.x+tex*0.29+col*0.25,col*0.26+d*0.86));
 ray+=cobalt*gaus(r,96.0+27.0*expansion)*(0.3+0.59*tex)*m;
 ray+=(rim*0.56+cobalt*0.68)*hmask*pow(curtain,2.1)*glow*1.52;
 float visibleAmount=ramp(0.015,0.465,d);
 float center=stamp(sprite0,p-at,loc,0.0).a*visibleAmount;
 float hotedge=0.0;
 if(r<156.0&&visibleAmount>0.0){
  for(int j=0;j<10;j++)
   hotedge+=stamp(sprite0,p-at+dir(tau*float(j)/10.0)*4.6*z,loc,0.0).a*0.10;
 }
 // Three concentric sweeps of trailing stardust folded behind the island.
 vec3 front=vec3(0.0);
 for(int j=0;j<3;j++){
  float i=float(j);
  float v=d-0.068*i;
  float arrive=ramp(-0.58,0.04,v);
  float grow=1.0-pow(1.0-ramp(-0.08,0.82,v),2.0);
  float width=mix(156.0-i*14.0,22.0,arrive)+(124.0-14.0*i)*grow-19.0*settle;
  float tilt=-0.34+i*0.29+0.08*sin(d*3.0+i);
  vec2 a=rot(tilt)*(q-vec2(0.0,grow*10.0-6.0*i));
  a.y/=0.41+0.092*i+0.14*settle;
  float beta=atan(a.y,a.x);
  float c=beta-(i*2.03+v*(5.47-0.43*i)+1.08*grow);
  float path=length(a)-width-5.0*sin(2.0*beta-d*3.0+i);
  float length1=fract(-c/tau);
  float tail=pow(1.0-length1,1.6)*ramp(0.0,0.042,length1)+ramp(0.934,1.0,length1)*0.13;
  float g=ramp(-0.55,-0.24,v)*ramp(1.84,0.54,v)*tail;
  vec3 bow=(cobalt*heat(path,17.0)*0.76+rim*heat(path,4.0)+snow*pulse(path,1.72))*g;
  bow+=rim*gaus(path+6.0*sin(beta*3.0-d*5.0),2.0)*g*0.74;
  float dust=pow(dustNoise(dir(beta)*70.0+vec2(i,d*2.0)),4.0);
  bow+=snow*dust*gaus(path,10.0)*g;
  vec2 tip=dir(beta-c-0.225)*(width+5.0*sin(2.0*(beta-c-0.225)-d*3.0+i));
  tip.y*=0.41+0.092*i+0.14*settle;
  vec2 e=q-vec2(0.0,grow*10.0-6.0*i)-rot(-tilt)*tip;
  bow+=(snow*star4(e,9.0,17.0)+rim*gaus(length(e),10.0)*0.92)*ramp(-0.55,-0.19,v)*ramp(1.55,0.61,v);
  if(a.y>0.0) front+=bow; else ray+=bow;
 }
 float rays=pow(sat(0.48+0.42*dustNoise(dir(th)*27.0+d*0.5)+0.095*cos(th*14.0+d*4.0)),6.0);
 ray+=mix(rim,cobalt,expansion)*rays*gaus(r,210.0)*(pop+0.3*glow)*1.14;
 ray+=rim*max(0.0,hotedge-center*0.81)*glow*0.91;
 float clarity=1.0-ramp(0.06,0.38,d)*ramp(93.0,40.0,r)*0.58;
 float label=ramp(98.0,63.0,q.y);
 vec3 c=lit(bg,(ray*(1.0-0.97*center)+front*(1.0-0.77*center))*mix(0.09,1.0,label)*clarity);
 c=clamp(c,0.0,1.0);
 vec2 stem=q-vec2(0.0,-95.0*sweep);
 
 float arrival=ramp(-0.5,-0.05,d)*ramp(0.29,0.0,d);
 vec3 core=ice*(flare(q,89.0)+star4(q,44.0,117.0))*arrival;
 core+=cobalt*gaus(r,76.0)*pop;
 core+=snow*gaus(r,37.0)*pop;
 float apex=ramp(0.18,0.66,d)*ramp(1.61,0.71,d);
 core+=(snow*(star4(stem,22.0,34.0)+spark(stem,39.0))+rim*gaus(length(stem),18.0)+cobalt*0.5*gaus(length(stem),43.0))*apex;
 return lit(c,core*mix(0.24,1.0,label));
}

void fragment(){
 vec3 energy=reward_light(UV*extent,vec3(0.0));
 COLOR=vec4(clamp(energy,vec3(0.0),vec3(1.0)),0.0)*COLOR.a;
}
