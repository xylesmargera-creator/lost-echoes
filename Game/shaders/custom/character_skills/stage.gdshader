shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
uniform sampler2D frame : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D detail : filter_linear, repeat_enable;
uniform sampler2D tex : source_color, filter_linear, repeat_disable;

uniform vec2 size;
uniform vec2 origin;
uniform vec2 span;
uniform vec2 dest;
uniform float time;
uniform float phase;
uniform float fade;
uniform float flash;
uniform float seed;
uniform int which;
const float pi=3.14159265;
float sat(float x){return clamp(x,0.0,1.0);}
float ease(float x){x=sat(x);return x*x*(3.0-2.0*x);}
float G(float d,float w){return exp(-d*d/(w*w));}
vec2 ortho(vec2 v){return vec2(-v.y,v.x);}
mat2 rot(float q){float s=sin(q),c=cos(q);return mat2(vec2(c,s),vec2(-s,c));}
float grainAt(vec2 p){return texture(detail,(p+0.5)/256.0).r;}
float hash(float n){return fract(sin(n*51.41+234.1)*14321.32);}
float fb(vec2 p){return grainAt(p)*0.61+grainAt(rot(0.51)*p*2.08)*0.28+grainAt(rot(-0.3)*p*4.65)*0.11;}
vec3 sampleAt(vec2 xy){return texture(frame,xy/size).rgb;}
float box(vec2 p,vec2 s){vec2 d=abs(p)-s;return length(max(d,0.0))+min(0.0,max(d.x,d.y));}
vec3 flare(vec3 b,vec2 p,vec3 col,float r,float a){
 vec2 q=rot(-0.18)*p/r;
 return b+a*col*(G(length(q),0.48)*0.35+G(length(q),0.127)*0.78+0.73*G(q.y,0.011)*G(q.x,0.78)+0.64*G(q.x,0.012)*G(q.y,0.245));
}
vec3 conjure(vec2 pixel,vec3 scene){
 vec2 p=rot(-0.115*phase)*(pixel-origin);
 vec2 halfbox=span;
 float sdf=box(p,halfbox-vec2(9.0))-9.0;
 float t=time;
 float rise=ease((t+0.03)/0.24);
 float open=ease((t-0.267)/0.352);
 float tail=1.0-ease((t-0.60)/0.5);
 float pressure=(0.35+0.65*tail)*rise*(1.0-phase);
 float travel=sin(phase*pi);
 float guard=smoothstep(-10.0,9.0,sdf);
 float hot=G(t-0.238,0.135);
 // Advected slim tongues, a lifting core and convection above the rim.
 float winds=sin(p.y*0.026+t*12.0+seed)*9.0+10.0*sin(p.y*0.048+t*19.0+seed);
 vec2 flow=vec2(p.x*0.036+seed,p.y*0.013+t*6.8);
 flow.x+=1.04*sin(flow.y*2.0+t*2.0)+1.6*grainAt(flow*1.1+vec2(t,0.0))+0.4*sin(p.y*0.067+t*15.0);
 float n=fb(flow);
 float n2=fb(flow*2.7+2.7*n);
 float n3=grainAt(flow*5.2+n2);float fine=fb(vec2(flow.x*2.7+n*2.0,flow.y*1.4+n2*0.4));
 float h=clamp((-p.y+halfbox.y)/(halfbox.y*2.0),0.0,1.0);
 float gas=box(vec2(p.x+winds*h,p.y+(n-0.45)*32.0),halfbox-vec2(12.0,14.0))-11.0;
 gas=mix(length(vec2(p.x+winds*0.4,p.y*0.8))-53.0*rise,gas,open);
 float crown=max(0.0,-halfbox.y-p.y);
 float tongue=(n-0.51)*2.39+0.74*(n2-0.47)+0.21*(n3-0.46)+0.41*(fine-0.48);
 float plume=(51.0+h*65.0)*(0.25+0.75*pressure);
 float rim=0.092+pressure*0.21+hot*0.23+(0.58+0.42*h)*tongue-gas/plume;
 rim+=0.32*G(crown-40.0,53.0)*h;
 float base=G(length((p+vec2(0.0,27.0))*vec2(1.0,0.85)),(62.0+rise*116.0));
 float halo=G(max(sdf,0.0),62.0+42.0*pressure);
 float cut=mix(1.0,smoothstep(-2.0,6.0,sdf),open);
 float presence=(rise*(1.0-phase)*(0.28+0.72*tail)+0.35*travel);
 float flicker=smoothstep(-0.18,0.22,rim)*presence*cut;
 float shade=G(length((pixel-vec2(640.0,360.0))*vec2(1.0,0.83)),402.0)*0.44*rise*(1.0-phase);
 vec3 col=scene*(1.0-shade*max(guard,1.0-open));
 vec3 amber=vec3(1.0,0.338,0.042);
 col+=amber*(halo*0.44*presence+base*0.32*hot)*(guard+1.0-open)*0.81;
 float flick=fb(flow*1.6);
 vec3 heat=vec3(1.0,0.139,0.008);
 heat=mix(heat,vec3(1.0,0.29,0.0),smoothstep(0.10,0.19,rim));
 heat=mix(heat,vec3(1.0,0.61,0.053),smoothstep(0.43,0.5,rim));
 heat=mix(heat,vec3(1.0,0.91,0.37),smoothstep(0.76,0.80,rim));
 heat=mix(heat,vec3(1.0,0.994,0.82),smoothstep(1.13,1.22,rim));
 float streak=G(fine-0.49,0.068)*smoothstep(0.24,0.56,n)*smoothstep(0.4,0.68,n2);
 heat+=vec3(0.19,0.42,0.46)*streak;
 col=mix(col,heat,sat(flicker*0.94));
 col+=vec3(1.0,0.22,0.026)*G(rim-0.04,0.24)*cut*presence*0.52;
 col+=vec3(1.0,0.65,0.18)*G(rim-0.40,0.067)*cut*presence*0.37;
 float line=G(sdf-3.0,1.62)*(0.53+0.47*sin(p.y*0.033-t*12.0+seed));
 float imprint=G(sdf-3.0,8.0)*0.68+1.23*line;
 col+=vec3(1.0,0.59,0.135)*imprint*(open*(0.37+0.53*pressure)+0.84*travel);
 col+=vec3(1.0,0.69,0.23)*G(p.y+halfbox.y-(1.0-open)*246.0,13.0)*G(max(sdf,0.0),9.0)*open*(1.0-open)*3.0;
 col=flare(col,p,vec3(1.0,0.68,0.22),320.0,G(t-0.237,0.065)*1.25);
 return mix(scene,col,fade);
}
// An advancing pair of breaking waves. Distinct near and far layers, travelling
// foam and nested curls. The trough closes for the single hand transformation.
vec3 tide(vec2 pixel,vec3 scene){
 vec2 p=(pixel-origin)/span;
 float t=time;
 float x=(p.x-0.5)*2.0,y=p.y;
 float side=sign(x);
 float ax=abs(x);
 float q=t+0.028*x;
 float swell=ease((q-0.11)/0.34);
 float fall=ease((q-0.42)/0.24);
 float clear=ease((q-0.775)/0.61);
 float energy=ease((t-0.05)/0.21)*(1.0-ease((t-1.11)/0.36));
 float lock=smoothstep(0.57,0.696,t)*(1.0-smoothstep(0.765,0.883,t));
 float sweep=mix(0.96,0.38,ease((t-0.12)/0.51));
 float hip=abs(ax-sweep+0.054*sin(t*9.0+x*3.0));
 float drift=sin(x*14.0+t*9.0)*0.029+cos(x*29.0-t*15.0)*0.018;
 float toe=1.28-0.31*swell+0.094*fall+0.1*clear;
 float curl=sin(clamp((q-0.15)*3.0,0.0,3.14159));
 vec2 loc=vec2(ax-sweep+x*0.061,y-0.14+x*0.065+0.07*sin(8.0*x-t*12.0));
 float crestArc=G(hip,0.32)*swell;
 float u=ax+0.171*sin(y*3.0-t*4.0)+0.06*sin(y*8.0-t*11.0+ax*7.0);
 float slope=0.69*(1.0-swell)+0.36-0.493*swell-0.162*crestArc*curl;
 float top=slope+0.061*x+0.39*pow(ax,2.4)+drift+0.085*sin(ax*8.0-t*9.0)-0.089*ax;
 top+=clear*(1.53+0.22*cos(ax*8.4+t*4.0)-0.17*ax);
 float edge=1.18-ax+0.055*sin(y*8.0+t*6.3+side)-0.28*max(0.0,0.54-y)+0.065*sin(t*16.0+y*4.0);
 float advance=0.87-1.43*ease((q-0.15)/0.468)+0.24*cos(1.7*y+0.23)+0.09*(1.0-y)*sin(11.0*y-5.0*t);
 float front=ax-advance;
 float dist=min(min(y-top,edge),min(toe-y,front));
 float r=length(loc);
 float swirl=G(r,0.49)*1.59*curl;
 vec2 f=(rot(-swirl)*loc)+vec2(sweep,0.14);
 f.x+=0.14*sin(f.y*3.2-0.5+t*2.0)+0.105*cos(f.y*2.7-q*5.0);
 f.x+=0.32*G(y-0.86,0.41)*(ax-0.58);
 vec2 field=vec2(f.x*11.0+side*2.0+t*2.0+1.9*x,f.y*3.6-t*8.0+1.2*x);
 float n=fb(field);
 float w=fb(field*vec2(2.1,1.48)+n*2.0);
 float lace=fb(field*vec2(5.0,2.8)+2.0*w);
 float streak=sin(f.x*76.0+2.7*n+2.0*w);
 float air=fb(pixel*0.034+vec2((1.0-ax)*6.0,y*4.0-t*5.0));
 float rim=dist+(air-0.50)*0.173+(w-0.5)*0.069;
 float seat=min(min(1.06-ax,1.035-y),y+0.031-0.102*ax*ax);
 rim=max(rim,seat-(1.0-lock)*2.0);
 float wet=smoothstep(-0.032,0.021,rim)*energy;
 vec2 off=vec2((n-0.46)*27.0+streak*3.0,(w-0.47)*25.0+4.0);
 vec3 ref=sampleAt(pixel+off*wet);
 float trail=sin(14.0*f.x+f.y*4.0+t*3.0+4.0*n);
 float value=0.49*n+0.24*w+0.145*lace+0.13*trail+0.21*G(rim,0.12);
 vec3 c=mix(vec3(0.012,0.065,0.258),vec3(0.007,0.236,0.689),smoothstep(0.125,0.41,value));
 c=mix(c,vec3(0.0,0.54,0.93),smoothstep(0.408,0.482,value));
 c=mix(c,vec3(0.023,0.8,0.966),smoothstep(0.57,0.64,value));
 c+=vec3(0.11,0.29,0.26)*G(value-0.51,0.035);
 c+=vec3(0.29,0.50,0.475)*G(streak-0.93,0.12)*smoothstep(0.32,0.68,lace);
 c+=vec3(0.34,0.55,0.49)*G(w-0.66,0.026)*smoothstep(0.59,0.85,lace);
 c+=vec3(0.0,0.29,0.42)*G(rim,0.187);
 float layer=1.0-0.33*(1.0-lock)*smoothstep(0.185,0.72,n);
 vec3 under=mix(ref,scene,0.31)*0.8;
 vec3 col=mix(scene,under*(1.0-layer)+c*layer,wet);
 col+=vec3(0.01,0.26,0.38)*energy*G(rim,0.106);
 float foam=(0.2+0.65*air+0.23*lace)*G(rim,0.064+0.051*air)+0.19*G(rim-0.12,0.035)*n;
 col=mix(col,mix(vec3(0.35,0.9,1.0),vec3(0.94,1.0,1.0),smoothstep(0.36,0.59,foam)),energy*smoothstep(0.27,0.39,foam));
 col+=vec3(0.48,0.84,1.0)*G(rim-0.021,0.011)*energy;
 return col;
}
vec3 crystal(vec2 pix,vec3 scene){
 vec2 p=pix-origin;
 float t=time;
 float r=length(p);
 float a=atan(p.y,p.x);
 float burst=max(0.0,t);
 float emerge=ease((t+0.43)/0.28);
 float build=ease((t+0.41)/0.40);
 float gleam=G(t,0.082);
 float drop=1.0-ease(t/0.72);
 float dec=emerge*(1.0-ease(t/0.85));
 vec3 violet=vec3(0.482,0.088,1.0);
 vec3 lilac=vec3(0.9,0.53,1.0);
 vec3 col=scene*(1.0-dec*0.58*G(r,440.0));
 float shock=24.0+239.0*(1.0-pow(1.0-sat(t/0.58),2.1));
 float shell=G(r-shock,23.0)*step(0.0,t)*(1.0-ease(burst/0.54));
 vec2 offset=normalize(p)*shell*16.0;
 col+=shell*(vec3(sampleAt(pix+offset).r,sampleAt(pix+offset*1.17).g,sampleAt(pix+offset*1.38).b)-scene+0.19*violet);
 float rad=fb(vec2(cos(a),sin(a))*32.0+r*0.007);
 col+=violet*gleam*G(r,223.0)*smoothstep(0.48,0.84,rad);
 col+=violet*dec*(G(r,121.0)*0.83+G(r,223.0)*0.29);
 col+=lilac*dec*0.22*G(p.x,12.0)*G(p.y,228.0)*build;
 if(t<0.0){
   vec2 q=rot(-sin(build*pi)*0.18)*p;
   float siz=mix(85.0,192.0,emerge)+sin(emerge*pi)*45.0-28.0*ease((build-0.76)/0.24);
   vec2 st=q/siz+0.5;
   vec4 c=texture(tex,st);
   float e=G(q.y+q.x*0.44+105.0-build*212.0,12.0);
   c.rgb+=e*vec3(0.63,0.91,0.94);
   col=mix(col,c.rgb,c.a*emerge);
   col+=vec3(0.55,0.28,0.7)*G(abs(q.x)+abs(q.y)*0.52-44.0,2.0)*c.a*build;
   col=flare(col,q+vec2(-0.12,0.19)*siz,lilac,107.0,G(t+0.148,0.066));
 }
 col=flare(col,rot(0.22)*p,lilac,315.0,gleam*1.15);
 col+=vec3(0.92,0.74,1.0)*G(r,72.0)*gleam;
 return col;
}
vec3 wildfire(vec2 px,vec3 scene){
 float t=time;
 vec2 p=px-origin;
 float life=ease(t*6.0)*(1.0-ease((t-1.08)/0.55));
 float gap=dest.x-px.x;
 float z=clamp(gap/564.0,0.0,1.0);
 float fireline=origin.y+23.0+sin(p.x*0.008-t*5.0)*29.0;
 float tail=fireline-px.y;
 float swell=ease(t/0.48);
 float curvature=(1.0-pow(max(0.0,1.0-z),2.0))*91.0;
 vec2 f=vec2(gap*0.018+sin(t*16.0+tail*0.036)*0.8,(tail+curvature)*0.014-t*6.2);
 f.x+=sin(f.y*2.0+t*7.0)*0.88+1.05*grainAt(f);
 float v=fb(f);
 float b=fb(f*vec2(2.4,1.76)+v*3.0);
 float wave=(v-0.52)*128.0+(b-0.48)*53.0;
 float plume=(1.0-z)*156.0*swell;
 float leading=gap-abs(tail-21.0)*0.367+wave*0.63;
 float d=min(min(leading,plume-tail-abs(gap)*0.17+wave),tail+38.0+wave*0.47+68.0*swell*(1.0-z));
 d=min(d,min(p.x+12.0+wave*0.47-abs(tail)*0.43,480.0-gap+wave));
 float hot=G(leading-45.0,93.0);
 float fill=smoothstep(-20.0,6.0,d);
 vec3 col=scene;
 col+=vec3(0.99,0.165,0.02)*G(max(-d,0.0),64.0)*0.49*life;
 float l=0.52*v+0.53*b+0.141*hot+0.128*G(d-25.0,21.0);
 vec3 c=mix(vec3(0.94,0.081,0.013),vec3(1.0,0.381,0.015),smoothstep(0.42,0.59,l));
 c=mix(c,vec3(1.0,0.833,0.118),smoothstep(0.687,0.723,l));
 c=mix(c,vec3(1.0,0.984,0.71),smoothstep(0.823,0.89,l));
 c+=vec3(0.24,0.56,0.338)*G(l-0.664,0.026);
 col=mix(col,c,fill*life*(0.56+0.423*hot));
 col+=vec3(1.0,0.36,0.018)*G(d,7.0)*life;
 return col;
}
vec3 shelter(vec2 px,vec3 scene){
 vec2 p=px-origin;
 float t=time;
 vec2 q=p/vec2(141.0,147.0);
 float rad=length(q);
 float d=rad-max(0.01,phase);
 float k=atan(p.y,p.x);
 vec2 f=vec2(2.5*cos(k),3.0*sin(k))+vec2(4.0*rad-t*3.1,-t*2.0);
 float n=fb(f);float v=fb(f*2.7+n*1.41);
 float edge=d+0.052*(v-0.5)+0.038*sin(k*7.0-t*9.0);
 float u=G(edge,0.157);
 float wet=1.0-smoothstep(-0.04,0.02,edge);
 float amps=(0.5+0.5*cos(k*6.0-t*3.0));
 vec3 refract=sampleAt(px-(4.0+23.0*u)*q*wet);
 vec3 col=refract*vec3(0.47,0.807,0.986)+vec3(0.02,0.128,0.26);
 col+=vec3(0.076,0.438,0.725)*u*(0.65+v);
 col+=vec3(0.23,0.398,0.43)*G(rad-0.78,0.061)*smoothstep(0.47,0.65,n);
 col+=vec3(0.4,0.88,1.0)*G(edge,0.024);
 col+=vec3(0.38,0.57,0.7)*G(edge+0.13+0.057*sin(k*8.0-t*8.0),0.016)*amps;
 col=mix(scene,col,fade*max(wet*0.77,u));
 col+=vec3(0.035,0.357,0.686)*G(edge,0.14)*fade;
 vec2 h=(px-origin)/vec2(1.0,0.213);
 h.y-=484.0;
 float r=length(h);
 col+=vec3(0.15,0.55,1.0)*(G(r-208.0*phase,8.0)+0.7*G(r-166.0*phase,6.0))*fade;
 return col;
}
vec3 charge(vec2 px,vec3 scene){
 vec2 p=px-origin;
 float r=length(p);
 float a=atan(p.y,p.x);
 float k=fb(vec2(cos(a),sin(a))*36.0+time*0.8);
 float star=(max(k-0.31,0.0)*0.62+smoothstep(0.59,0.84,k)*0.58)*G(r,279.0);
 float shock=G(r-255.0*phase,26.0);
 vec2 n=normalize(p)*24.0*shock*flash;
 vec3 bg=sampleAt(px-n);
 vec3 tint=which==7 ? vec3(1.0,0.369,0.044) : which==8 ? vec3(0.034,0.449,0.984) : which==9 ? vec3(0.081,0.923,0.38) : vec3(0.52,0.136,1.0);
 return bg+flash*tint*(star+0.19*shock+0.73*G(r,61.0));
}
void fragment(){
 vec2 uv=UV;
 vec2 p=uv*size;
 vec3 bg=texture(frame,uv).rgb;
 if(which==1)bg=conjure(p,bg);
 if(which==2)bg=tide(p,bg);
 if(which==3)bg=crystal(p,bg);
 if(which==4){
   vec2 offset=vec2(sin(p.y*0.037+time*16.0)*4.0,cos(p.x*0.041+time*19.0)*3.0)*phase;
   float mask=G(p.y-origin.y,207.0)*fade;
   bg=mix(bg,sampleAt(p+offset)*vec3(0.66,0.79,0.79),mask*0.79);
 }
 if(which>=5){
  float d=ease((p.y-36.0)/134.0)*(1.0-ease((p.y-522.0)/182.0));
  bg*=1.0-d*seed*0.26;
  if(which==5)bg=wildfire(p,bg);
  if(which==6)bg=shelter(p,bg);
  if(which>6)bg+=charge(p,bg)-texture(frame,uv).rgb;
 }
 COLOR=vec4(bg,1.0);
}
