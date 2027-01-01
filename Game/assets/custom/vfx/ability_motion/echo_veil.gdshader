shader_type canvas_item;
render_mode unshaded;
uniform vec4 glow_tint:source_color;
uniform float time;
uniform float amount;
uniform float pressure;
uniform int shape;
float hash(vec2 p){vec3 a=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float n(vec2 p){
 vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
float f(vec2 p){
 mat2 m=mat2(vec2(1.71,1.08),vec2(-1.08,1.71));
 return n(p)*.52+n(m*p)*.27+n(2.07*m*p)*.14+n(m*m*m*p)*.07;
}
vec2 rotate(vec2 p,float a){return mat2(vec2(cos(a),-sin(a)),vec2(sin(a),cos(a)))*p;}
float arc(float x,float w){return exp(-abs(x)*w);}
void fragment(){
 vec2 u=(UV-.5)*2.;
 float s=time;
 float r=length(u);
 vec2 p=rotate(u,s*.37+r*3.14);
 float curl=f(p*4.1-s*.31);
 float fog=f(p*7.9+curl*2.7+vec2(s*.3,-s*.75));
 float thread=f(rotate(u,6.*r+s*.31+1.6*curl)*15.+fog*4.);
 vec3 ink=vec3(.035,.005,.081);
 vec3 c=glow_tint.rgb;
 float o=amount;
 vec3 rgb=vec3(0.);
 if(shape==0){
   float twist=length(p)+.21*curl+.15*fog;
   float arms=pow(max(0.,fog*.73+thread*.6-.45),1.83);
   float rim=arc(twist-.67,36.);
   float ring=arc(twist-.642,9.);
   rgb=mix(ink,c*.28,fog)+c*(.5*ring+rim*.88+arms*2.4)+vec3(.93,.76,1.)*pow(max(0.,thread*2.5*rim-.41),2.);
   rgb*=smoothstep(.19,.57,twist);
   o*=(1.-smoothstep(.48,1.,r+(.5-curl)*.24))*(.44+.56*smoothstep(.22,.62,twist));
   o*=smoothstep(.09,.378,r);
 }else if(shape==1){
   float radius=r+.08*sin(4.*u.y+s*7.)+.135*(fog-.5)+.047*cos(u.x*9.+s*4.);
   vec2 pupil=rotate(u,.34*sin(s*4.));
   float vein=arc(.56-fog-.22*(thread-.5),27.);
   float skin=arc(radius-.69,36.)+.48*arc(radius-.6,14.);
   float core=arc(length(pupil*vec2(1.78,1.))-.241,29.);
   float shine=arc(length(u+vec2(.22,.4))-.118,18.);
   rgb=ink*.62+c*(skin*.72+smoothstep(.36,.8,radius)*.5+vein*.42+core*.95+thread*.28)+vec3(1.,.88,.97)*(pow(skin*.69,3.)+shine*.62+core*.32);
   rgb*=smoothstep(.08,.27,length(pupil*vec2(2.3,1.)));
   o*=(1.-smoothstep(.65,.94,radius));
 }else if(shape==2){
   float dis=length(u*vec2(1.,.71));
   float edge=pow(abs(u.x),2.3)+.24*pow(abs(u.y),3.);
   float front=1.09-.39*pressure;
   float tissue=edge+.38*curl+.08*thread;
   float vein=arc(tissue-front,24.);
   float pulse=sin(s*6.28);
   rgb=ink*.6+c*(.28*vein+pow(fog,3.)*.63+.09*pulse*thread)+vec3(.38,.008,.035)*pressure*pressure*vein;
   o*=smoothstep(front-.33,front+.23,tissue)*.92;
 }else if(shape==3){
   float radius=r+.042*(curl-.5);
   float rim=arc(radius-.743,62.);
   float glass=pow(smoothstep(.06,.77,radius),5.);
   float facet=arc((p.x+.5*p.y)+.4*(thread-.5),28.);
   float shell=arc(radius-.683+.03*sin(u.y*13.+s*2.),24.);
   float flare=pow(max(0.,1.-abs(u.x+.31*sin(s*3.)+u.y*.57)*3.1),4.);
   rgb=ink+c*(rim+glass*.76+facet*.25+shell*.48+flare*.55)+vec3(.89,.82,1.)*(rim*.77+flare*.37+pow(shell,3.)*.58);
   o*=clamp(.17+rim+shell*.6+glass*.34+flare*.37,0.,1.)*(1.-smoothstep(.751,.827,radius));
 }else{
   float ridge=pow(max(0.,1.-abs(fog-.45)*5.),3.);
   float plume=f((u+vec2(0.,s*.29))*4.8+curl*.46);
   float mass=smoothstep(.2,.8,plume*1.31-r*.43+.12);
   rgb=mix(ink,c,clamp(mass*.69+ridge*.34+.13*thread,.0,1.));
   o*=mass*(1.-smoothstep(.34,.96,r));
 }
 COLOR=vec4(rgb,clamp(o,0.,1.));
}
