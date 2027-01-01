shader_type canvas_item;
render_mode unshaded;
uniform float angle;
uniform float age;
uniform float strike;
uniform float arrival;
varying vec4 tint;
void vertex(){tint=COLOR;}
// Front plane is immobile. Inverse perspective solves each leaf's local
// coordinate from its projected distance to the hinge. The door opens inward.
float hash(vec2 p){return fract(sin(dot(p,vec2(57.34,93.22)))*37143.13);}
float dust(vec2 p){
 vec2 i=floor(p),u=fract(p);u=u*u*(3.0-2.0*u);
 return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+1.),u.x),u.y);
}
vec3 world(vec2 p,float t){
 vec2 v=p*vec2(.79,1.);
 float r=max(length(v),.018);
 float a=atan(v.y,v.x+.0001);
 float spin=2.85*log(r)+t*1.5;
 vec2 u=vec2(cos(a+spin),sin(a+spin));
 float strata=dust(3.*u+vec2(log(r)*2.,t))*.64+dust(8.*u-t)*.24+dust(v*29.+t)*.12;
 vec3 sky=mix(vec3(.012,.009,.11),vec3(.11,.18,.67),strata);
 sky+=vec3(.32,.08,.56)*smoothstep(.42,.79,strata);
 sky+=vec3(.19,.62,1.)*pow(max(0.,1.-r),3.)*(.46+.33*sin(t*4.));
 for(int i=0;i<3;i++){
  float k=fract(float(i)/3.+t*.115);
  vec2 x=vec2(abs(p.x),p.y)*pow(5.5,k);
  float arch=max(x.x-.72,max(x.y-.83,length(vec2(x.x,min(0.,x.y+.14)))-.72));
  sky+=vec3(.43,.64,.98)*exp(-abs(arch)*63.)*sin(k*3.14159);
 }
 if(p.y>.07){
  vec2 flooruv=vec2(p.x*1.4/p.y,1.9/p.y+t*1.6);
  float checker=mod(floor(flooruv.x)+floor(flooruv.y),2.);
  sky=mix(sky,mix(vec3(.019,.017,.19),vec3(.61,.47,1.),checker),smoothstep(.1,.94,p.y)*.86);
 }
 vec2 stargrid=vec2((a+3.14159)*3.8197,log(r)*3.+t*1.8);
 vec2 id=floor(stargrid);
 float s=hash(id);
 vec2 d=fract(stargrid)-.5;
 sky+=vec3(.94,.88,1.)*smoothstep(.6,.94,s)*exp(-dot(d,d)*75.);
 sky+=vec3(1.,.73,.34)*strike*(.32+2.7*exp(-r*r*5.2));
 return sky;
}
void fragment(){
 vec4 col=texture(TEXTURE,UV);
 vec2 px=UV*vec2(1070.,1470.);
 vec2 q=(px-vec2(534.,910.))/vec2(348.,436.);
 if(max(abs(q.x),abs(q.y))<1.){
  float sn=sin(angle),cs=cos(angle);
  float h=(1.-abs(q.x))/(cs+.30*sn*abs(q.x));
  float y=q.y*(1.+.30*sn*h);
  float edge=max(h,abs(y));
  if(edge<=1.){
   vec2 uv=vec2(534.+sign(q.x)*(1.-h)*348.,910.+436.*y)/vec2(1070.,1470.);
   col=texture(TEXTURE,uv);
   col.rgb*=1.-.33*sn*h;
   col.rgb+=vec3(.29,.49,1.)*sn*pow(max(h,0.),6.);
   col.a=1.;
  }else{
   vec3 through=world(q,age);
   through+=vec3(.68,.57,1.)*exp(-20.*abs(edge-1.));
   col=vec4(through,1.);
  }
 }
 float rim=exp(-abs(length((px-vec2(535.,265.))/vec2(64.,72.))-.52)*4.);
 col.rgb+=vec3(1.,.62,.12)*rim*(sin(angle)*.74+strike);
 col.rgb+=vec3(.97,.67,.29)*(.25+.75*arrival)*exp(-abs(UV.x-.37*UV.y-1.7*fract(age*.25)+.58)*17.);
 col.a=smoothstep(.04,.96,col.a);
 COLOR=col*tint;
}
