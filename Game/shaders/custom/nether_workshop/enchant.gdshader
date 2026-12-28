shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"
uniform vec4 item_crop = vec4(0.0,0.0,1.0,1.0);
uniform vec4 scroll_crop = vec4(0.0,0.0,1.0,1.0);
vec4 slot_art(sampler2D source,vec2 offset,vec2 extent_px,vec4 crop){
 vec2 uv=offset/max(extent_px,vec2(1.0))+0.5;
 if(any(greaterThan(abs(uv-0.5),vec2(0.5))))return vec4(0.0);
 return texture(source,crop.xy+uv*crop.zw);
}
vec3 fx(vec2 p,vec3 bg,inout float cover){
 if(t<0.0)return bg;
 bool lab=tier>1.5;
 if(tier>0.5&&!lab){
  // Three choices ink themselves onto the page, one after another.
  float i=0.0;
  vec2 q=p-at;
  float dt=t-i*0.285;
  float g=ramp(0.12,0.91,dt);
  vec2 dim=vec2(146.0,219.0);
  float m=rect(q,dim);
  vec3 c=bg;
  float boundary=q.y+250.0-g*512.0+22.0*(fbm(p*0.024+vec2(0.0,2.0*dt))-0.5);
  float hide=ramp(5.0,-3.0,m)*ramp(-8.0,3.0,boundary);
  cover=hide;c=mix(c,vec3(0.02,0.015,0.048)*(1.0+dustNoise(p*0.008)),hide);
  float progress=ramp(0.0,0.48,dt)*ramp(1.46,0.66,dt);
  c=lit(c,(hot*heat(boundary,8.0)*ramp(1.0,-5.0,m)+violet*heat(boundary,44.0)*gaus(q.x,142.0)
     +(0.39*violet+0.16*gold)*heat(m,6.0))*progress);
  float z=length(q+vec2(0.0,148.0));
  float k=ramp(0.33,0.51,dt)*ramp(1.22,0.51,dt);
  c=lit(c,(hot*heat(z-63.0,3.0)+(0.68*violet+0.26*pink)*gaus(z,88.0)+0.57*hot*flare(q+vec2(0.0,148.0),101.0))*k);
  return c;
 }
 vec2 q=p-at;
 float r=length(q);
 vec3 c=lab?bg:bg;
 vec3 tint=lab?accent:cyan;
 vec3 tint2=lab?mix(accent,vec3(1.0),0.66):ice;
 vec3 firelight=lab?accent:violet;
 if(!lab){
  // The slot centers and fitted texture extents come from the live inventory.
  // Leave the untouched half visible while each edge travels across the art.
  if(t<0.92){
   vec2 u=p-home, v=p-two;
   float h=u.x+(fbm(u*0.035)-0.5)*29.0+(0.5-si(0.0,0.64))*(value.x+44.0);
   float j=v.x+(fbm(v*0.045)-0.5)*30.0+(0.5-si(0.13,0.82))*(variation.x+44.0);
   vec4 first=slot_art(sprite0,u,value,item_crop);
   vec4 second=slot_art(sprite1,v,variation,scroll_crop);
   float mask0=ramp(-5.0,4.0,h),mask1=ramp(-5.0,4.0,j);
   cover=max(first.a*mask0,second.a*mask1);
   c=lay(c,first,mask0);
   c=lay(c,second,mask1);
   float edge0=heat(h,8.0)*ramp(0.0,-6.0,rect(u,value*0.5));
   float edge1=heat(j,8.0)*ramp(0.0,-6.0,rect(v,variation*0.5));
   c=lit(c,1.6*(violet*edge0+cyan*edge1));
  }
 }else{
  c=mix(bg,bg,si(0.06,0.27));
  // Preserve the modifier name until the inscription lands.
  vec2 from=home;
  float k=si(0.08,0.84);
  vec2 pos=mix(from,at,k)-vec2(0.0,126.0*sin(pi*k));
  vec4 scroll=stamp(sprite1,p-pos,vec2(100.0-58.0*k),0.5*sin(k*pi));
  c=lit(c,gold*0.37*gaus(length(p-pos),74.0)*si(0.91,0.67));
  cover=scroll.a*si(0.79,0.62);c=lay(c,scroll,si(0.79,0.62));
  float band=rect(p-vec2(1096.0,296.0),vec2(153.0,32.0));
  c=lit(c,hot*0.39*heat(band,5.0)*bell(1.12,1.45,2.1));
 }
 float m=si(0.08,0.47)*si(1.96,1.41);
 float open=bell(0.39,0.98,1.74);
 float extra=bell(0.87,1.045,1.46);
 float angle=atan(q.y,q.x);
 float rad=109.0+40.0*sin(pi*si(0.19,1.22))-39.0*si(0.71,1.11);
 vec2 z=rot(t*0.79)*q/rad;
 float tick=pow(sat(0.5+0.5*cos(angle*96.0+t*35.0)),12.0);
 float seal=rune(z)+0.72*heat(r-rad-10.0,2.0)+0.54*heat(r-rad+10.0,1.7)
   +0.76*heat(r-rad-17.0,4.0)*tick;
 vec2 crystal=abs(rot(-t*0.71)*q);
 float diamond=abs(crystal.x+crystal.y-rad*1.17);
 seal+=0.52*heat(diamond,2.0);
 float vortex=fbm(rot(0.022*r-1.6*t)*q*0.034+vec2(0.5,t));
 c=lit(c,(tint*seal*0.86+tint*0.38*gaus(r-rad,26.0)+firelight*(0.28+vortex*0.39)*gaus(r,95.0))*m);
 float along=dot(q,normalize(vec2(1.0,-1.0)));
 float side=dot(q,normalize(vec2(1.0,1.0)));
 float runeWave=heat(side,6.0)*ramp(94.0,69.0,abs(along));
 float gleam=along+115.0-250.0*si(0.77,1.45);
 float tongue=runeWave*1.35+gaus(r,62.0)*vortex;
 c=lit(c,tint2*(heat(gleam,11.0)*gaus(side,33.0)+tongue*0.8)*open+
         (tint2*0.87*flare(q,214.0)+tint*heat(r-41.0-151.0*si(0.96,1.52),7.0))*extra);
 return mix(c,bg,si(2.01,2.37));
}

void fragment(){
 float cover=0.0;
 vec3 rgb=fx(UV*extent,vec3(0.0),cover);
 COLOR=vec4(clamp(rgb,vec3(0.0),vec3(1.0)),clamp(cover,0.0,1.0))*COLOR.a;
}
