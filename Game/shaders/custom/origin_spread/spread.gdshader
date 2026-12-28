shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"
uniform sampler2D scene_color : hint_screen_texture, filter_linear, repeat_disable;

// The existing piecePos spiral stays intact. The dark current follows the true edge between islands.
vec3 fx(vec2 p,vec3 bg,vec2 coord,vec2 step_uv){
 float u=t;
 if(u<-0.58||u>2.42)return bg;
 float reach=ramp(-0.395,0.235,u);
 vec2 route=at-home;
 float span=max(0.1,length(route));
 vec2 axis=route/span;
 vec2 v=p-home;
 vec2 s=vec2(dot(v,axis),dot(v,vec2(-axis.y,axis.x)));
 float m=s.x/span;
 float w=ramp(-0.58,-0.26,u)*ramp(1.13,0.37,u);
 float n=length(v);
 vec3 pale=vec3(0.85,0.57,1.0),deep=vec3(0.32,0.041,0.88);
 vec3 g=vec3(0.0);
 if(w>0.001){
  float src=n-37.0-8.0*sin(u*7.0)-25.0*(fbm(v*0.056+u)-0.5);
  g+=w*(deep*0.55*gaus(src,29.0)+violet*0.78*heat(src,2.1));
  float leading=span*(reach-m);
  float mask=w*ramp(-0.09,0.08,m)*ramp(1.07,0.97,m)*ramp(-8.0,21.0,leading)*ramp(0.82,0.08,u-m*0.32);
  if(abs(s.y)<105.0&&mask>0.001){
   float width=sin(clamp(m,0.0,1.0)*pi);
   float mass=fbm(s*0.036-vec2(4.0*u,0.0));
   float vein=fbm(vec2(0.048*s.x,0.42*u)+tier*47.0)-0.5;
   float shift=vein*(39.0+38.0*tier)*width;
   float d=s.y-shift;
   float edge=abs(d)-mass*(10.0+27.0*width);
   float ink=gaus(d,21.0+14.0*width);
   bg=mix(bg,vec3(0.011,0.003,0.026),mask*ink*0.94);
   vec2 cut=cell(vec2(s.x*0.027-u*0.64,d*0.029));
   float tear=gaus(cut.x,0.054)*ramp(12.0,-13.0,edge);
   float a=abs(d)-4.0-mass*7.0;
   g+=mask*(violet*heat(a,2.5)*0.8+deep*heat(edge,5.0)*0.9+pale*tear*0.6+deep*ink*0.47*mass);
   g+=mask*pale*gaus(d,1.4)*0.68;
  }
  g+=w*(pale*flare(p-mix(home,at,reach),44.0)+deep*gaus(length(p-mix(home,at,reach)),44.0))*0.81;
 }
 vec2 q=p-at;
 float r=length(q);
 if(r<204.0){
  float a=atan(q.y,q.x);
  float twist=ramp(0.22,1.27,u);
  float collapse=ramp(0.06,0.68,u)*ramp(1.42,1.22,u);
  float ring=128.0-89.0*twist*twist;
  float impact=ramp(1.295,1.425,u)*ramp(2.24,1.52,u);
  float k=ramp(1.325,2.16,u);
  float f=fbm(q*0.042+u*0.85);
  float delta=r-41.0-133.0*sqrt(k)-24.0*(f-0.5);
  float flash=gaus(delta,16.0)*impact;
  float curl=a+u*4.0+r*0.041;
  float wisps=pow(sat(0.48+0.47*sin(3.0*curl)+0.64*(f-0.5)),2.0);
  float d=r-ring+21.0*sin(curl*3.0)+13.0*(f-0.5);
  float pressure=collapse*gaus(d,31.0);
  vec2 refr=q/(1.0+r)*(8.0*flash+4.0*pressure);
  vec3 sampleB=texture(scene_color,coord+refr*step_uv).rgb;
  bg=mix(bg,sampleB,max(pressure,flash));
  bg*=1.0-0.48*pressure;
  g+=deep*pressure*(0.13+0.55*wisps)+pale*heat(d,1.6)*wisps*collapse*0.58;
  g+=(violet*heat(delta,4.8)*0.81+deep*gaus(delta,22.0)*0.64)*impact*(0.32+f);
  g+=gaus(u-1.397,0.084)*(pale*flare(q,88.0)+violet*gaus(r,74.0)*0.43);
 }
 return lit(bg,g);
}

void fragment(){
 vec2 p=UV*extent;
 vec2 step_uv=SCREEN_PIXEL_SIZE/max(fwidth(p),vec2(0.0001));
 vec3 base=texture(scene_color,SCREEN_UV).rgb;
 vec3 result=fx(p,base,SCREEN_UV,step_uv);
 COLOR=vec4(clamp(result,vec3(0.0),vec3(1.0)),1.0)*COLOR.a;
}
