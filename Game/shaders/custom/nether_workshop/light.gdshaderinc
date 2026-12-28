
uniform sampler2D sprite0 : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D sprite1 : source_color, filter_linear_mipmap, repeat_disable;
uniform float t;
uniform float tier;
uniform float aux;
uniform vec2 at;
uniform vec2 home;
uniform vec2 loc;
uniform vec2 two;
uniform vec2 three;
uniform vec2 extent;
uniform vec2 value;
uniform vec2 variation;
uniform vec3 accent = vec3(1.0,0.22,0.025);
const vec2 res=vec2(1280.0,720.0);
const float pi=3.14159265;
const float tau=6.28318531;
float sat(float v){return clamp(v,0.0,1.0);}
float ramp(float a,float b,float v){float x=sat((v-a)/(b-a));return x*x*(3.0-2.0*x);}
float si(float a,float b){return ramp(a,b,t);}
float bell(float a,float b,float c){return si(a,b)*si(c,b);}
float pulse(float d,float w){return exp(-abs(d)/max(w,0.001));}
float gaus(float d,float w){float v=d/max(w,0.001);return exp(-v*v);}
float heat(float d,float w){return pulse(d,w)*0.56+pulse(d,w*0.22)*0.69;}
float h1(float x){return fract(sin(x*49.348+75.3)*43751.6);}
float h2(vec2 a){vec3 u=fract(vec3(a.xyx)*0.1031);u+=dot(u,u.yzx+33.33);return fract((u.x+u.y)*u.z);}
vec2 hash2(vec2 v){return vec2(h2(v),h2(v+87.534));}
mat2 rot(float an){float a=sin(an),b=cos(an);return mat2(vec2(b,a),vec2(-a,b));}
vec2 dir(float a){return vec2(cos(a),sin(a));}
float dustNoise(vec2 p){vec2 a=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f); return mix(mix(h2(a),h2(a+vec2(1.0,0.0)),f.x),mix(h2(a+vec2(0.0,1.0)),h2(a+1.0),f.x),f.y);}
float fbm(vec2 p){
 mat2 M=mat2(vec2(1.62,1.21),vec2(-1.21,1.62));
 float a=0.53*dustNoise(p);p=M*p+8.0;a+=0.26*dustNoise(p);p=M*p+6.0;a+=0.133*dustNoise(p);p=M*p+7.0;a+=0.067*dustNoise(p);return a;
}
vec2 cell(vec2 p){
 vec2 a=floor(p);float best=8.0,sec=8.0;float id=0.0;
 for(int i=-1;i<2;++i)for(int j=-1;j<2;++j){
  vec2 k=a+vec2(float(i),float(j));vec2 v=k+0.13+0.74*hash2(k)-p;float d=dot(v,v);
  if(d<best){sec=best;best=d;id=h2(k+51.0);}
  else sec=min(sec,d);
 }
 return vec2(sqrt(sec)-sqrt(best),id);
}
float rect(vec2 p,vec2 b){vec2 d=abs(p)-b;return length(max(d,0.0))+min(max(d.x,d.y),0.0);}
float line(vec2 p,vec2 a,vec2 b){vec2 v=b-a;return length(p-a-v*sat(dot(p-a,v)/max(dot(v,v),0.001)));}
float spark(vec2 q,float sz){q=abs(q)/sz;return gaus(length(q),0.13)+pulse(q.x,0.42)*pulse(q.y,0.028)+pulse(q.y,0.53)*pulse(q.x,0.029);}
float flare(vec2 q,float sz){return gaus(length(q),sz*0.24)*0.6+heat(length(q/vec2(1.0,0.039)),sz*0.68)*0.83+spark(rot(0.7)*q,sz*0.68)*0.62;}
vec4 stamp(sampler2D tex,vec2 q,vec2 size,float a){
 vec2 v=rot(a)*q/size+0.5;
 if(any(greaterThan(abs(v-0.5),vec2(0.5))))return vec4(0.0);
 return texture(tex,v);
}
vec3 lay(vec3 c,vec4 s,float k){return mix(c,s.rgb,sat(s.a*k));}
vec3 lit(vec3 c,vec3 z){return c+max(z,vec3(0.0))*(1.0-c*0.49);}
const vec3 gold=vec3(1.0,0.51,0.115);
const vec3 hot=vec3(1.0,0.88,0.47);
const vec3 amber=vec3(1.0,0.22,0.025);
const vec3 violet=vec3(0.49,0.16,1.0);
const vec3 cyan=vec3(0.10,0.74,1.0);
const vec3 azure=vec3(0.15,0.35,1.0);
const vec3 ice=vec3(0.63,0.98,1.0);
const vec3 pink=vec3(1.0,0.19,0.57);
float rune(vec2 p){
 float r=length(p);float angle=atan(p.y,p.x);float id=floor((angle+pi)*4.456);
 vec2 z=vec2(fract((angle+pi)*4.456)-0.5,(r-1.0)*5.2);
 z.x*=0.88;
 float g=line(z,vec2(-0.22,0.26),vec2(-0.14,-0.27));
 g=min(g,line(z,vec2(-0.14,-0.27),vec2(0.22,-0.04)));
 g=min(g,line(z,vec2(0.22,-0.04),vec2(-0.18,0.13)));
 if(fract(id*0.37)>0.48)g=min(g,line(z,vec2(0.16,0.27),vec2(0.22,-0.04)));
 return ramp(0.06,0.018,g);
}
