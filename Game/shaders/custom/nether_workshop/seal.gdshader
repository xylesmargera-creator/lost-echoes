shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"
vec3 fx(vec2 p,vec3 bg,inout float cover){
 if(t<0.31)return bg;
 vec2 q=p-at;
 float r=length(q);
 if(r>436.0)return bg;
 vec2 v=rot(-0.34)*q;
 float u=si(0.45,1.54);
 float width=219.0*(1.0-u);
 float end=bell(0.85,1.46,2.52);
 float shock=bell(1.24,1.46,1.92);
 vec3 c=bg*(1.0-0.44*end*gaus(r,287.0));
 float crack=fbm(vec2(0.025*v.x,t*0.64)+0.1);
 float b=abs(v.x);
 float y=v.y+35.0*(crack-0.53);
 float len=sqrt(max(0.0,1.0-pow(min(b/max(0.2,width),1.0),2.0)));
 vec2 z=vec2(b-width,y);
 float k=bell(0.39,0.78,1.57);
 c=mix(c,vec3(0.025,0.01,0.067),ramp(22.0*len+2.0,16.0*len,abs(y))*len*k);
 for(int j=0;j<5;j++){
   float a=float(j);float diff=y+len*(a-2.0)*(12.0+6.0*sin(b*0.034+a+t*4.0));
   float run=(0.52+0.48*sin(0.073*b+t*7.0+a*0.5));
   c=lit(c,(violet*heat(diff,10.0)+vec3(0.87,0.64,1.0)*heat(diff,2.1)*run)*len*k);
 }
 // Stellar sutures sweep toward the centre along both sides of the wound.
 float stitch=gaus(z.x,14.0)*heat(z.y,48.0);
 c=lit(c,(cyan*stitch+ice*flare(z,116.0))*k);
 vec4 item=stamp(sprite0,q,vec2(aux),0.0);
 item.rgb+=cyan*0.32*end+ice*gaus(v.y-150.0+300.0*si(1.37,2.09),11.0);
 cover=item.a*si(0.32,0.68)*si(2.46,2.0);c=lay(c,item,si(0.32,0.68)*si(2.46,2.0));
 float a=atan(q.y,q.x);
 float phase2=si(1.36,2.22);
 float n=fbm(dir(a)*15.0+vec2(t*0.3,t*0.97));
 float offset=(n-0.5)*37.0*phase2;
 float rim=r-276.0*phase2-offset;
 float stream=pow(dustNoise(dir(a)*48.0-t*0.21),6.0)*ramp(310.0,58.0,r);
 c=lit(c,ice*flare(q,271.0)*shock+cyan*stream*shock*1.66
 +cyan*(heat(rim,15.0)+0.27*heat(rim-19.0,2.0))*bell(1.35,1.61,2.13)+gold*0.84*heat(rim+4.0,3.0)*shock);
 return c;
}

void fragment(){
 float cover=0.0;
 vec3 rgb=fx(UV*extent,vec3(0.0),cover);
 COLOR=vec4(clamp(rgb,vec3(0.0),vec3(1.0)),clamp(cover,0.0,1.0))*COLOR.a;
}
