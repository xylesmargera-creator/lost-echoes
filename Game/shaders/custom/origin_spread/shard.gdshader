shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"
uniform sampler2D scene_color : hint_screen_texture, filter_linear, repeat_disable;

// A passing shard carries a ribbon of light into each island, refracting its old outline.
vec3 fx(vec2 p,vec3 bg,vec2 coord,vec2 step_uv){
 float u=t;
 if(u<-0.405||u>1.02)return bg;
 vec2 q=(p-at)/tier;
 vec3 glow=vec3(0.0);
 float k=ramp(-0.38,0.032,u),g=ramp(-0.40,-0.28,u)*ramp(0.25,-0.01,u);
 vec2 route=at-home;
 vec2 cen=home+k*route-vec2(0,100.0*k*(1.0-k));
 if(g>0.001){
  vec2 tang=normalize(route+0.001);vec2 side=vec2(-tang.y,tang.x);
  float nearD=length(p-cen);
  if(nearD<360.0){
   vec2 prev=cen;
   for(int i=1;i<=16;i++){
    float m=float(i)/16.0,f=max(0.0,k-0.73*m);
    vec2 h=home+f*route-vec2(0.0,100.0*f*(1.0-f));
    float l=sin(pi*f);
    vec2 wave=side*16.0*l*sin(f*8.0+u*8.0);
    float d=line(p,prev,h);
    float edge=line(p,prev+wave,h+wave);
    float tail=g*(1.0-m)*(1.0-m)*ramp(-0.02,0.16,f);
    glow+=(azure*0.19*gaus(d,11.0)+cyan*0.64*heat(d,1.9)+ice*0.35*heat(edge,1.1))*tail;
    prev=h;
   }
   vec4 piece=stamp(sprite0,p-cen,vec2(38.0,38.0)*tier,0.42-u*3.0);
   bg=lay(bg,piece,g);
   glow+=g*(azure*gaus(nearD,25.0)*0.65+ice*spark(p-cen,24.0));
  }
 }
 float a=ramp(-0.09,0.12,u)*ramp(0.85,0.26,u),r=length(q);
 if(r<170.0&&a>0.001){
  float rise=ramp(0.015,0.68,u);
  vec2 v=q*vec2(1.0,1.98);
  float d=length(v);
  float wave=d-12.0-73.0*pow(rise,0.61);
  float f=fbm(v*0.06+u);
  float bend=gaus(wave,17.0)*a;
  vec2 cut=cell((q+vec2(-10.0,24.0)*u)/17.0);
  vec2 refr=(normalize(q+0.01)*(3.0+6.0*f)+vec2(10.0*(cut.y-0.5),0))*bend;
  vec3 b=texture(scene_color,coord-refr*tier*step_uv).rgb;
  bg=mix(bg,b,bend);
  glow+=a*(azure*gaus(d,77.0)*0.44+cyan*heat(wave,4.0)*1.1+ice*heat(wave,1.3)*0.65);
  glow+=bend*heat(cut.x,0.052)*ice*0.6;
  float y=q.y-35.0+84.0*rise;
  glow+=(azure*heat(y,14.0)+ice*heat(y,1.6))*gaus(q.x,39.0)*0.59*a;
  glow+=gaus(u-0.188,0.09)*(ice*flare(q,68.0)+cyan*gaus(r,34.0)*0.57);
  for(int j=0;j<7;j++){
   float z=h1(float(j)+aux*12.0);
   float angle=float(j)*0.8976+0.35+rise*0.54;
   vec2 drop=q-dir(angle)*vec2(1.0,0.51)*(25.0+rise*(z*18.0+38.0));
   drop.y+=11.0*rise;
   vec2 xy=rot(-angle-0.85)*drop;
   float m=abs(xy.x)*0.5+abs(xy.y)*1.6;
   float size=3.4+z*2.0;
   glow+=a*(cyan*heat(m-size,1.0)*0.58+mix(azure,ice,step(0.0,xy.y))*ramp(size+0.6,size-1.0,m));
  }
 }
 return lit(bg,glow);
}

void fragment(){
 vec2 p=UV*extent;
 vec2 step_uv=SCREEN_PIXEL_SIZE/max(fwidth(p),vec2(0.0001));
 vec3 base=texture(scene_color,SCREEN_UV).rgb;
 vec3 result=fx(p,base,SCREEN_UV,step_uv);
 COLOR=vec4(clamp(result,vec3(0.0),vec3(1.0)),1.0)*COLOR.a;
}
