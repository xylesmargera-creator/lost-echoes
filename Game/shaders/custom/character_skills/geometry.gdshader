shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
uniform sampler2D gem : source_color, filter_linear, repeat_disable;
uniform sampler2D mark : source_color, filter_linear, repeat_disable;
uniform float time;
float G(float d,float w){return exp(-d*d/(w*w));}
vec4 particle(vec2 uv,vec4 dye,float k){

 float x=uv.x,y=uv.y,r=length(uv);
 
 float g=G(r,0.42);
 vec3 tint=dye.rgb;
 vec3 col=tint*g;
 float cov=0.14*g;
 if(k>0.5){
   float d=abs(x)*0.68+abs(y);
   float solid=1.0-smoothstep(0.38,0.47,d);
   col=tint*(g*0.83+solid*0.54)+mix(tint,vec3(1.0),0.61)*solid*0.64;
   cov=0.73*solid+0.12*g;
 }
 if(k>1.5){
   float d=abs(x)*1.13+abs(y);
   float solid=1.0-smoothstep(0.61,0.72,d);
   float p=step(y+0.16*x,0.0);
   float q=step(0.0,x-0.27*y);
   vec3 facet=mix(tint*0.6,tint*1.1+0.19,p*0.45+q*0.5);
   col=facet*solid+tint*0.62*g+mix(vec3(1.0),tint,0.1)*G(y+0.16*x,0.08)*solid;
   cov=solid;
 }
 if(k>2.5){
   float star=G(x,0.031)*G(y,0.43)+G(y,0.031)*G(x,0.43);
   col=tint*(0.48*g+0.68*G(r,0.22))+mix(tint,vec3(1.0),0.8)*star;
   cov=0.19*g+0.69*star;
 }
 if(k>3.5){
   float ay=y+0.29*sin(x*3.3);
   float v=abs(ay)+pow(abs(x),1.6)*0.92;
   float m=1.0-smoothstep(0.67,0.78,v);
   col=(mix(vec3(0.02,0.34,0.21),tint,step(ay,0.0))+0.4*G(ay,0.06))*m+tint*g*0.55;
   cov=m;
 }
 if(k>4.5){
   float d=length(vec2(x,y*(1.0+0.42*x)));
   float m=1.0-smoothstep(0.67,0.82,d);
   col=m*(mix(tint,vec3(0.92,1.0,1.0),0.76*G(y+0.3,0.23)+0.41*G(d-0.6,0.13)))+tint*g*0.26;
   cov=m*0.85;
 }
 if(k>5.5){
   float d=length(uv);
   float m=1.0-smoothstep(0.68,0.95,d);
   col=tint*m;cov=m;
 }
 if(k>6.5){
   float h=abs(y+0.17*sin(x*4.0))-0.37*(1.0-x*x);
   float m=1.0-smoothstep(0.0,0.11,h);
   col=(tint+0.35*G(y,0.114))*m+tint*g;cov=m;
 }
 return vec4(col*dye.a,clamp(cov*dye.a,0.0,1.0));

}
vec4 trail(vec2 uv,vec4 dye,float kind){

 float a=uv.x,b=uv.y;
 float u=kind;
 float g=dye.g*7.0;
 float spine=0.10*sin(a*12.0+g-time*12.0)+0.09*sin(a*19.0-time*9.0);
 float slope=b-spine;
 float high=sin(a*15.0+g+time*8.0)*0.5+0.5;
 float wave=slope-0.24*sin(a*7.0+g-time*6.0);
 float fine=max(fwidth(b),0.013);
 float silk=1.0-smoothstep(0.24,0.26+fine,abs(wave)+0.08*cos(a*7.0+g));
 float core=G(wave+0.142,0.021+fine)*(0.62+0.38*high);
 float side=(G(slope-0.48,0.009+fine)+G(slope+0.55,0.009+fine))*(0.15+0.68*high);
 float fill=G(slope,0.49)*0.59;
 float lathe=G(slope-sin(a*11.0+time*9.0+g)*0.49,0.017+fine)*0.4;
 vec3 tint=dye.rgb;
 vec3 col=tint*(fill+0.31*silk+0.51*side)+mix(tint,vec3(1.0),0.78)*(core+0.26*side+lathe);
 float cov=0.22*fill+0.24*silk+core*0.71+side*0.51+lathe*0.5;
 if(u>0.5){
   float p=b*0.88;
   float m=G(p,0.53),q=G(p,0.16+fine*0.4);
   col=tint*(m*0.64+q*0.5)+mix(tint,vec3(1.0),0.73)*G(p,0.066+fine*0.7);
   cov=m*0.21+q*0.51;
 }
 if(u>1.5){
   float h=abs(b-0.14*sin(a*13.0+g+time*8.0));
   float c=1.0-smoothstep(0.33,0.37+fine,h);
   float lip=G(h-0.3,0.026+fine);
   col=tint*(0.27*G(h,0.45)+0.39*c)+vec3(0.75,0.95,1.0)*(lip+0.18*c);
   cov=0.35*c+0.52*lip;
 }
 float f=dye.a*(1.0-smoothstep(0.78,1.0,abs(b)));
 return vec4(col*f,min(1.0,cov*f));

}
vec4 relic(vec2 uv,int item,float opacity,float phase){

 vec2 p=uv;
 float shine=G(dot(uv,vec2(0.31,1.0))+0.97-phase*2.35,0.116);
 if(item==0){
   vec4 cc=texture(gem,uv*0.5+0.5);
   cc.rgb+=vec3(0.75,0.49,0.9)*shine;
   return vec4(cc.rgb,1.0)*cc.a*opacity;
 }else{
   vec2 d=abs(p*vec2(0.71,1.0))-vec2(0.631,0.921);
   float rim=length(max(d,0.0))+min(0.0,max(d.x,d.y))-0.063;
   float mask=1.0-smoothstep(-0.032,0.0,rim);
   vec3 tint=item==1 ? vec3(0.38,0.063,0.825):item==2 ? vec3(0.026,0.27,0.87):vec3(0.83,0.128,0.021);
   vec3 base=tint*(0.246+0.558*G(length(uv),0.74)+0.33*max(0.0,p.x-p.y))+0.036;
   base+=tint*G(rim+0.068,0.056)+vec3(0.79,0.70,0.85)*G(rim+0.052,0.024);
   base+=tint*G(rim+0.124,0.016)*0.654;
   vec2 q=vec2(uv.x,uv.y*1.41)*0.639+0.5;
   vec4 c=texture(mark,q);
   base=mix(base,c.rgb+vec3(0.47,0.35,0.37),c.a);
   base+=vec3(0.98,0.77,0.95)*shine;
   return vec4(base,1.0)*(opacity*mask);
 }

}
void fragment(){
 // Four UV units per primitive type and a one-unit guard at each edge.
 float key=floor(UV.x/4.0);
 vec2 xy=UV-vec2(4.0*key+2.0,0.0);
 vec4 dye=COLOR;
 if(key<3.0) COLOR=trail(xy,dye,key);
 else if(key<11.0) COLOR=particle(xy,dye,key-3.0);
 else if(key<13.0) COLOR=relic(xy,int(key)-11,dye.a,dye.r*1.5);
 else {
  vec4 c=texture(gem,xy);
  COLOR=vec4((c.rgb+vec3(0.39,0.21,0.6)*dye.r)*c.a,c.a)*dye.a;
 }
}
