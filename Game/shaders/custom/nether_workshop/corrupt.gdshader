shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"
vec3 fx(vec2 p,vec3 bg,inout float cover){
 if(t<0.0)return bg;
 bool broken=tier>0.5&&tier<1.5;
 bool guard=tier>1.5;
 vec2 q=p-at;float r=length(q);float a=atan(q.y,q.x);
 float fire=bell(0.025,0.73,1.52);
 float open=si(0.0,0.21);
 vec3 c=mix(bg,bg,open*si(1.38,1.15));
 float bound=rect(q,vec2(86.0));
 // Rebuild only the central well from the settled outcome.
 c=mix(c,bg,open*ramp(3.0,-1.0,bound));
 c*=1.0-0.32*fire;
 if(r>330.0)return c;
 float finish=bell(0.68,0.85,1.64);
 float spin=si(0.12,0.79);
 float vortex=fbm(rot(1.9*sin(a*2.0+t)+r*0.024+0.2*t)*q*0.015-vec2(0.0,2.8*t));
 float ring=134.0-79.0*spin+17.0*sin(a*3.0+t*7.0)*(1.0-spin)+24.0*(vortex-0.46);
 float angle=a+4.4*t+0.009*r;
 float lightning=fbm(dir(a)*6.0+t*1.6);
 float rip=r-ring;
 float ink=ramp(11.0,-16.0,rip);
 vec3 color=violet;
 c=mix(c,vec3(0.02,0.005,0.052),ink*fire*0.86);
 float waves=pow(sat(0.48+0.52*sin(angle*4.0+0.033*r+vortex*4.0)),3.0);
 c=lit(c,(heat(rip,7.0)*(0.46+0.76*waves)+pulse(rip,47.0)*(0.21+waves)*0.6)*color*fire);
 for(int j=0;j<4;j++){
  float id=float(j);float d=r-ring-(id-2.0)*(14.0+6.0*sin(angle*4.0+id))-(lightning-0.5)*18.0;
  c=lit(c,(violet+pink*0.22)*heat(d,2.4)*fire*(0.55+0.45*cos(angle*3.0+id*1.7)));
 }
 vec2 z=cell(q*0.034+vec2(0.4,0.1));float crack=heat(z.x,0.045);
 float hit=bell(0.64,0.84,1.14);
 if(broken){
   if(r<185.0){
    float k=si(0.76,1.42);
    vec2 piecePos=rot(0.86*k)*q/(1.0+0.32*hit);
    // Blade breaks into tumbling, inward-falling splinters.
    for(int j=0;j<8;j++){
     float u=float(j),ang=u*2.39;
     vec2 v=rot(k*(h1(u)-0.5)*3.0)*(piecePos-dir(ang)*sin(k*pi)*61.0);
     vec2 seg=cell(v*0.042);
     if(int(seg.y*8.0)!=j)continue;
     vec4 blade=stamp(sprite0,v,vec2(162.0-82.0*k),0.0);
     blade.rgb+=heat(seg.x,0.057)*violet*spin+(0.12+0.46*hit)*violet;
     cover=max(cover,blade.a*si(1.35,0.96));c=lay(c,blade,si(1.35,0.96));
    }
   }
   float b=bell(0.58,1.09,1.62);float rad=81.0*b;
   cover=max(cover,ramp(rad+2.0,rad-8.0,r)*b);c=mix(c,vec3(0.008,0.003,0.012),ramp(rad+2.0,rad-8.0,r)*b);
   c=lit(c,(violet*heat(r-rad+9.0*(vortex-0.5),5.0)+pink*flare(q,93.0)*bell(1.27,1.47,1.66))*b);
 }else{
   vec3 stored=bg;
   float rim=si(0.22,0.74)*si(1.68,0.93);
   c=mix(c,stored*(1.0-rim*0.27),ramp(0.0,-27.0,bound)*open);
   float sig=atan(q.y,q.x)+1.57;
   float petal=49.0+19.0*cos(sig*3.0+pi)+7.0*cos(sig*6.0);
   float bad=heat(r-petal,3.8)+heat(r-73.0,2.2);
   if(guard){
    vec2 sun=rot(t*0.18)*q;
    float wave=0.5+0.5*cos(a*14.0+t*0.88);
    float h=bell(0.47,0.869,1.85);
    float peak=pow(wave,6.0);
    float ray=pow(max(0.0,cos(a*28.0+t*1.76)),27.0);
    float rs=63.0+h*35.0;
    float crest=heat(r-rs,3.0)+heat(r-rs-8.0,2.0)+0.54*heat(r-rs-7.0-peak*24.0,4.0);
    crest+=ray*ramp(rs+58.0,rs+3.0,r)*ramp(rs-3.0,rs,r)*1.25;
    c=lit(c,h*(hot*crest+0.77*gold*gaus(r-rs,34.0)+0.83*gold*pow(wave,3.0)*gaus(r-rs-34.0,38.0)));
    c=lit(c,(hot*flare(q,178.0)+0.3*gold*gaus(r,167.0))*hit);
   }else{
    float edge=q.y-79.0+166.0*si(0.71,1.34)+21.0*(vortex-0.5);
    c=lit(c,(pink*0.69+violet)*bad*rim*0.83+violet*(heat(edge,14.0)+0.57*crack)*ramp(89.0,54.0,r)*rim);
    c=lit(c,(pink+violet)*flare(q,169.0)*hit*0.67);
   }
 }
 float shock=si(0.8,1.33);
 c=lit(c,(guard?hot:violet)*heat(r-38.0-shock*191.0+(lightning-0.5)*19.0,6.0)*hit*0.8);
 // Let the result line read clearly through the decay.
 return mix(c,bg,si(1.91,2.22));
}

void fragment(){
 float cover=0.0;
 vec3 rgb=fx(UV*extent,vec3(0.0),cover);
 COLOR=vec4(clamp(rgb,vec3(0.0),vec3(1.0)),clamp(cover,0.0,1.0))*COLOR.a;
}
