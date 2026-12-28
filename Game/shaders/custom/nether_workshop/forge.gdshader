shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"
float tap(float when){float x=t-when;return step(0.0,x)*exp(-x*16.0);}
vec3 fx(vec2 p,vec3 bg,inout float cover){
 if(t<0.0)return bg;
 bool dismantle=tier>0.5;
 vec2 q=p-at;
 float r=length(q);

 float impact=tap(0.01)*0.6+tap(0.24)*0.69+tap(0.51);
 float stretch=1.0+impact*0.21;
 float flash=bell(0.89,1.17,1.45);
 float m=rect(q,vec2(81.0));
 float power=bell(0.0,0.54,1.42);
 float n=fbm(q*0.021+vec2(0.11*t,t*2.7));
 vec3 c=bg*(1.0-0.33*power*ramp(64.0,500.0,r));
 if(r>515.0)return c;
 if(!dismantle){
  // Incandescent metal, each blow flattens the billet, then the forged silhouette cools.
  vec3 base=mix(vec3(0.026,0.032,0.066),vec3(0.111,0.029,0.04),power);
  float ht=si(0.0,0.25)*si(1.42,0.82);
  float reveal=si(0.49,0.76);
  cover=ramp(0.5,-1.0,m)*si(1.84,1.54);c=mix(c,base,ramp(0.5,-1.0,m)*si(1.84,1.54));
  vec2 hitq=q+vec2(0.0,-13.0*impact);
  vec4 a=stamp(sprite0,hitq*vec2(1.0/stretch,stretch),vec2(148.0-42.0*reveal),0.07*impact);
  vec4 b=stamp(sprite1,q+vec2(0.0,(1.0-reveal)*10.0),vec2(127.0+22.0*reveal+21.0*flash),0.0);
  float rim=cell(q*0.033+vec2(t*0.3)).x;
  float front=q.y+145.0-si(0.50,0.88)*291.0+(n-0.5)*68.0;
  float molten=si(0.01,0.5)*ramp(1.04,0.5,t)*(0.58+n);
  a.rgb=mix(a.rgb,vec3(1.0,0.09,0.005)+hot*(0.42*n+heat(rim,0.032)),molten);
  b.rgb=mix(b.rgb,vec3(1.0,0.24,0.037)+hot*(0.58*n+0.44*heat(rim,0.033)),si(1.18,0.68));
  float rivet=pow(max(0.0,1.0-abs(n-0.55)*4.0),3.0);
  vec2 flame=vec2(q.x*0.026,q.y*0.012+t*3.0);
  float lick=fbm(flame+vec2(0.7*fbm(3.0*flame),0.0));
  float plasma=ramp(1.0,0.32,length(q/vec2(119.0,148.0))+(0.5-lick)*0.84);
  c=lit(c,amber*(0.24+plasma*0.82)*ht*gaus(r,133.0)+gold*plasma*molten*0.89);
  c=lay(c,a,ramp(-8.0,8.0,front)*si(1.81,1.56));
  float polished=si(0.84,1.29);
  float sweep=gaus(q.x+q.y*0.5+148.0-301.0*si(1.16,1.77),12.0);
  b.rgb+=vec3(0.63,0.45,1.0)*sweep;
  c=lit(c,(violet*gaus(r,118.0)*(0.46+0.33*n)+pink*heat(m,6.0)*0.56)*polished*si(1.91,1.39));
  cover=max(cover,b.a*ramp(8.0,-8.0,front));c=lay(c,b,ramp(8.0,-8.0,front));
  float rays=pow(dustNoise(dir(atan(q.y,q.x))*38.0+t*0.22),4.0)*ramp(253.0,28.0,r);
  float R=79.0+200.0*si(1.14,1.57);
  c=lit(c,heat(m,7.0)*(amber*ht+violet*flash)+hot*heat(front,12.0)*gaus(r,76.0)
      +gold*(0.22+rivet*0.16)*gaus(r,144.0)*ht+hot*impact*(flare(q,257.0)+0.43*gaus(r,148.0))
      +(violet*2.0*rays+violet*heat(r-R,7.0)+0.6*flare(q,201.0)*vec3(0.83,0.64,1.0))*flash);
  for(int j=0;j<3;j++){
   float h=t-float(j)*0.25;
   float ring=length(q*vec2(0.72,2.4));
   if(h>=0.0&&h<0.29)c=lit(c,hot*heat(ring-32.0-h*525.0,4.8)*ramp(0.29,0.0,h)*0.75);
  }
  return c;
 }
 // Stress cracks divide the real item. Separate differently moving facets and catch them as scrap.
 float k=si(0.22,0.77);float smash=bell(0.15,0.295,0.58);
 vec3 plate=mix(bg,bg,si(0.21,0.42));
 c=mix(c,plate,max(ramp(238.0,158.0,r),ramp(112.0,58.0,line(p,at,home-vec2(0.0,22.0)))*si(1.11,1.19))*si(0.01,0.10));
 cover=ramp(0.4,-1.0,m)*si(0.0,0.06)*si(1.92,1.65);c=mix(c,vec3(0.029,0.032,0.072),ramp(0.4,-1.0,m)*si(0.0,0.06)*si(1.92,1.65));
 if(r<225.0&&t<0.84){
  vec3 shards=vec3(0.0);float opacity=0.0;
  for(int j=0;j<13;j++){
   float a=float(j)*2.39996;float v=h1(float(j)+24.0);
   vec2 drift=dir(a)*(40.0+63.0*v)*sin(k*2.83)+vec2(0,k*(k-0.5)*91.0);
   vec2 piecePos=rot((v-0.52)*k*3.1)*(q-drift);
   vec2 frag=cell((piecePos+40.0)*0.033);
   if(int(floor(frag.y*13.0))!=j)continue;
   vec4 part=stamp(sprite1,piecePos,vec2(147.0),0.0);
   float burn=ramp(0.12,0.0,frag.x)*si(0.03,0.24);
   shards=mix(shards,part.rgb+(gold+hot*0.54)*burn,part.a);
   opacity=max(opacity,part.a);
  }
  c=mix(c,shards,opacity*si(0.82,0.57));
 }
 float appear=si(0.58,0.93);float progress=1.0-pow(1.0-sat((t-1.2)/0.65),3.0);
 vec2 dest=mix(at,home,progress)-vec2(0,37.0*sin(pi*progress));
 vec2 v=p-dest;
 c=lit(c,hot*flare(q,244.0)*smash+amber*heat(r-38.0-si(0.23,0.66)*134.0,7.0)*smash+gold*gaus(length(v),82.0)*0.47*appear*si(1.95,1.14));
 vec4 scrap=stamp(sprite0,v,vec2(mix(154.0,47.0,progress)*appear+0.001),0.27*sin(progress*pi));
 c=lay(c,scrap,appear*si(1.86,1.62));
 cover=max(cover,scrap.a*appear*si(1.86,1.62));return lit(c,hot*0.73*flare(p-home,105.0)*bell(1.65,1.81,2.18));
}

void fragment(){
 float cover=0.0;
 vec3 rgb=fx(UV*extent,vec3(0.0),cover);
 COLOR=vec4(clamp(rgb,vec3(0.0),vec3(1.0)),clamp(cover,0.0,1.0))*COLOR.a;
}
