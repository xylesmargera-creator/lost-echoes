shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"
// Start on the visible island in the full-screen Echo view. Fly through the
// front of the Archives as the detail panel recedes into the star field.
vec3 fx(vec2 p,vec3 bg,inout float cover) {
 if(t<-0.045 || t>2.08)return bg;
 if(t<0.0)return bg;
 float focus=si(0.0,0.72),fly=si(0.12,1.32);
 vec2 center=mix(at,extent*0.5,focus);
 vec2 q=p-center;
 float radius=length(q);
 vec2 axis=q/max(0.001,radius);
 float fog=fbm(q*0.004+vec2(0.21,-0.37)*t);
 float neb=fbm(q*0.008+vec2(fog*3.0+t*0.73,-0.6*t));
 float tails=dustNoise(axis*84.0+vec2(23.0,72.0));
 float ray=pow(tails,8.0)*gaus(radius-205.0-180.0*fly,270.0);
 vec3 sky=vec3(0.007,0.017,0.065)+vec3(0.103,0.23,0.46)*neb*neb+ice*0.63*pow(fog,5.0)+azure*ray*1.12;
 vec3 c=mix(texture(sprite1,p/extent).rgb,sky,si(0.0,0.31));cover=1.0;
 float z=1.0+focus*0.38+pow(fly,3.0)*4.3;
 vec2 pos=q/z+vec2(0.0,24.0)*fly;
 vec4 island=stamp(sprite0,pos,value,0.0);
 float rise=bell(0.13,0.74,1.45);
 c=lit(c,vec3(0.16,0.45,0.95)*gaus(radius,299.0)*rise*0.7);
 c=lay(c,island,si(0.0,0.086)*si(1.24,0.82));
 vec2 spot=q-vec2(0.0,(19.0-24.0*fly)*z);
 float shine=bell(0.52,0.98,1.38);
 float gate=gaus(length(spot),15.0+105.0*pow(fly,2.4));
 c=lit(c,ice*shine*(flare(spot,225.0)*0.92+gate*1.38)+cyan*gaus(length(spot),277.0)*0.39*rise);
 vec2 button=p-home;
 c=lit(c,(cyan*gaus(length(button/vec2(1.0,0.28)),94.0)+ice*heat(rect(button,vec2(104.0,21.0)),2.0)*0.26)*0.46*bell(0.0,0.068,0.26));
 float clear=si(0.99,1.96);
 float front=clear*1040.0-radius-64.0*(neb-0.43);
 cover=(1.0-si(0.98,1.27)*ramp(-112.0,86.0,front))*(1.0-si(1.58,2.04));c*=cover;
 return c;
}

void fragment(){
 float cover=0.0;
 vec3 rgb=fx(UV*extent,vec3(0.0),cover);
 COLOR=vec4(clamp(rgb,vec3(0.0),vec3(1.0)),clamp(cover,0.0,1.0))*COLOR.a;
}
