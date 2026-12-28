shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"
vec3 fx(vec2 p,vec3 bg,inout float cover){
 if(t<0.68)return bg;
 vec3 c=bg*(1.0-0.24*bell(0.65,1.56,2.77));
 c=lit(c,ice*flare(p-home,77.0)*bell(0.79,1.08,1.37));
 for(int j=0;j<1;j++){
   vec2 dest=at;
   vec3 tint=vec3(0.27,0.69,1.0);
   float x=t-1.63-float(j)*0.16;
   vec2 axis=(dest-home)/max(1.0,length(dest-home));
   vec2 d=p-home;
   float length1=length(dest-home);
   float march=ramp(-0.65,0.045,x);
   float v=dot(d,axis),w=dot(d,vec2(axis.y,-axis.x));
   float wake=v-length1*march;
   float life=ramp(-0.68,-0.46,x)*ramp(0.44,0.03,x);
   float gal=gaus(w-6.0*sin(v*0.07-t*14.0),1.8);
   c=lit(c,(tint*(heat(w,4.0)+gal*0.6)*ramp(2.0,-7.0,wake)*exp(-abs(wake)*0.019)*ramp(0.0,21.0,v)+ice*flare(p-mix(home,dest,march),47.0))*life);
   vec2 q=p-dest;float r=length(q);
   float k=ramp(-0.36,0.018,x)*ramp(0.94,0.06,x);
   float th=atan(q.y,q.x);
   float radius=33.0+41.0*ramp(-0.12,0.65,x);
   float arc=radius-2.0*sin(4.0*th+x*13.0);
   c=lit(c,(tint*(heat(r-arc,5.0)+0.33*gaus(r,73.0)+pow(dustNoise(dir(th)*27.0),4.0)*ramp(136.0,8.0,r))*k+
    ice*flare(q,92.0)*k*ramp(0.36,0.03,x)));
 }
 return c;
}

void fragment(){
 float cover=0.0;
 vec3 rgb=fx(UV*extent,vec3(0.0),cover);
 COLOR=vec4(clamp(rgb,vec3(0.0),vec3(1.0)),clamp(cover,0.0,1.0))*COLOR.a;
}
