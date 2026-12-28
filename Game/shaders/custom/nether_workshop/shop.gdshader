shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"
vec3 fx(vec2 p,vec3 bg,inout float cover){
 if(t<0.0)return bg;
 bool sell=tier>1.5, card=tier>0.5;
 vec2 q=p-at, a=p-home;
 vec3 c=bg;
 if(sell){
  // The actual card breaks up from the lower edge. Its trails resolve over the coin counter.
  float b=si(0.32,0.68); float d=rect(q,vec2(136.0,194.0));
  float n=fbm(q*0.035+vec2(0.0,2.0*t));
  float y=q.y+(n-0.5)*95.0-240.0+486.0*si(0.0,0.69);
  float mask=ramp(5.0,-1.0,d);
  vec3 plane=mix(bg,vec3(0.02,0.015,0.048),mask);
  c=bg;
  c=mix(c,bg,mask*ramp(6.0,-1.0,y));
  c=lit(c,(hot*heat(y,12.0)+amber*heat(y,67.0)*0.46)*mask+gold*flare(a,145.0)*bell(0.8,1.02,1.43));
  return c;
 }
 vec3 ink=card?vec3(0.37,0.69,1.0):vec3(0.15,1.0,0.75);
 vec2 halfbox=vec2(96.0,105.0);
 vec2 z=q+vec2(0.0,card?18.0:1.0);
 float b=rect(z,halfbox);
 float settled=si(0.40,0.52);
 c=mix(bg,bg,settled);
 float ease=bell(0.0,0.42,0.88);
 float beam=gaus(z.y-230.0+420.0*si(0.06,0.68),14.0)*ramp(0.0,-4.0,b);
 c=lit(c,ease*(gold*heat(b,7.0)+hot*beam+gold*0.45*gaus(length(q),90.0)));
 vec2 w=p-two;
 // The permanent Deck and Inventory controls supply their own icon.
 float pulse1=bell(1.25,1.38,1.86);
 c=lit(c,ink*gaus(length(w),53.0)*pulse1);
 c=lit(c,(ink+vec3(0.13))*flare(w,145.0)*pulse1);
 float fly=si(0.63,1.39);
 vec2 v=p-loc;float factor=(0.49+0.51*si(0.37,0.67))*(1.0-0.84*fly);
 vec2 size=(card?vec2(101.0,142.0):vec2(134.0))*factor;
 float tilt=(card?-0.24:0.22)*sin(pi*fly)-0.14*si(0.65,0.39);
 float alpha=si(0.34,0.48)*si(1.46,1.34);
 float m=rect(rot(tilt)*v,size*0.51);
 c=lit(c,(ink*heat(m,6.0)*(card?0.57:0.0)+ink*gaus(length(v),82.0)*0.47)*alpha);
 vec4 art=stamp(sprite0,v,size,tilt);
 art.rgb+=hot*gaus(dot(v,vec2(1.0,0.6))+100.0-215.0*si(0.38,0.93),12.0)*0.68;
 if(!card){cover=max(cover,art.a*alpha);c=lay(c,art,alpha);}
 c=lit(c,hot*flare(q,114.0)*bell(0.24,0.38,0.55));
 return c;
}

void fragment(){
 float cover=0.0;
 vec3 rgb=fx(UV*extent,vec3(0.0),cover);
 COLOR=vec4(clamp(rgb,vec3(0.0),vec3(1.0)),clamp(cover,0.0,1.0))*COLOR.a;
}
