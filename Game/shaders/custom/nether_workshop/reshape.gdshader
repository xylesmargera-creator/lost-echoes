shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"
vec3 fx(vec2 p,vec3 bg,inout float cover){
 if(t<0.0)return bg;
 vec2 q=p-at;
 float r=length(q);
 float st=si(0.0,0.13)*si(1.95,1.58);
 if(r>360.0)return bg;
 float pop=bell(0.19,0.42,0.71);
 float snap=bell(1.27,1.51,1.91);
 float rise=si(0.28,0.92);
 float k=rise*si(1.56,1.01);
 vec3 c=mix(bg,mix(bg,bg,si(0.43,0.75)),st*ramp(226.0,144.0,r));
 float a=atan(q.y,q.x);
 float rad=110.0+55.0*k;
 float warp=fbm(dir(a)*5.0+vec2(0.0,3.0*t));
 float roll=fbm(rot(0.021*r-t*1.52)*q*0.022+vec2(0.1,t));
 vec3 mist=vec3(0.029,0.012,0.09)+violet*roll*roll*0.59+cyan*pow(roll,6.0);
 c=mix(c,mist,ramp(134.0,82.0,r)*st);
 float w=length(q/vec2(1.0,0.51));
 float amp=0.5+0.5*cos(a*3.0+t*9.0);
 float spiral=heat(w-rad+(warp-0.5)*18.0,3.0)*amp;
 c=lit(c,(violet*gaus(w-rad,56.0)*0.48+ice*spiral+violet*gaus(r,146.0)*pop)*st);
 // Each of the keyed Voronoi pieces moves on a separate ballistic arc, then returns home.
 if(r<236.0&&st>0.0){
  float jolt=si(0.0,0.32)*si(1.72,1.41);
  vec3 fragments=vec3(0.0);float opacity=0.0;
  for(int n=0;n<16;n++){
   float i=float(n);
   vec2 pivot=dir(i*2.39996)*(0.22+0.68*h1(i+1.0))*aux*0.51;
   float nd=h1(i+817.0);
   float ang=i*2.39996+0.74*rise;
   vec2 travel=dir(ang)*k*(61.0+64.0*nd)+vec2(0.0,-24.0*k);
   vec2 piecePos=rot((nd-0.5)*k*1.61)*(q-travel-pivot)+pivot;
   vec2 f=cell((piecePos+7.0)*0.023);
   if(int(16.0*f.y)!=n)continue;
   vec4 piece=mix(stamp(sprite0,piecePos,vec2(aux),0.0),stamp(sprite1,piecePos,vec2(aux),0.0),si(0.69,1.31));
   float cut=heat(f.x,0.041)*jolt;
   piece.rgb+=mix(cyan,vec3(0.88,0.52,1.0),nd)*cut*1.39+violet*(0.48*k+0.12);
   fragments=mix(fragments,piece.rgb,piece.a);
   opacity=max(opacity,piece.a);
  }
  cover=opacity*st; c=mix(c,fragments,opacity*st);
 }
 float cycle=si(0.15,1.77);
 for(int j=0;j<3;j++){
   float id=float(j);
   vec2 v=rot(id*1.98+t*0.52)*q;
   float strike=length(v/vec2(1.0,0.36))-rad-15.0;
   float end=atan(v.y/0.36,v.x);
   float trail=pow(sat(0.48+0.52*cos(end-cycle*tau*1.81-id*3.0)),2.0);
   c=lit(c,mix(cyan,violet,id*0.42)*heat(strike,4.0)*trail*k*1.59);
 }
 float ripple=heat(r-68.0-175.0*si(1.45,1.87),6.0);
 float gleam=heat(q.y+0.65*q.x-120.0+251.0*si(1.46,2.0),7.0)*gaus(r,89.0);
 c=lit(c,(violet*pop+ice*snap)*flare(q,261.0)+0.87*cyan*(ripple+gleam)*snap);
 return c;
}

void fragment(){
 float cover=0.0;
 vec3 rgb=fx(UV*extent,vec3(0.0),cover);
 COLOR=vec4(clamp(rgb,vec3(0.0),vec3(1.0)),clamp(cover,0.0,1.0))*COLOR.a;
}
