shader_type canvas_item;
render_mode unshaded,blend_add;
// UV follows the guard-to-tip axis. The ridge stays clear so the painted
// steel can still be read between the moving highlights on the bevels.
uniform float age;
uniform float charge;
uniform float edge;
uniform float consecrate;
float line(float d,float width){return exp(-abs(d)*width);}
float h(vec2 p){vec3 a=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1.,0.)),f.x),mix(h(i+vec2(0.,1.)),h(i+1.),f.x),f.y);}
void fragment(){
 float t=age;
 float x=(UV.x-.09)/.82;
 float y=(UV.y-.5)*2.;
 float d=abs(y);
 float run=smoothstep(-.076,.05,x)*(1.-smoothstep(.97,1.055,x));
 float tip=1.-smoothstep(.74,1.015,x);
 float width=(.258-.121*smoothstep(.02,.47,x))*(.16+.84*tip);
 float lit=1.-smoothstep(edge-.06,edge+.07,x);
 float b=fract(t*.61)*1.47-.21;
 float glint=pow(max(0.,1.-abs(x-.17*y-b)*7.),3.);
 float grating=abs(fract(x*9.-t*.72)-.5);
 float etch=line(grating-d*2.9,37.)*smoothstep(.02,.055,d)*(1.-smoothstep(.126,.18,d));
 float gold=line(d-width,54.);
 float rim=line(d-width*.8,22.);
 float stream=0.;
 for(int i=0;i<3;i++){
  float j=float(i);
  float q=n(vec2(x*7.-t*1.72+j*4.,t*.98+y));
  float v=width+.06+.44*(q-.33)*sin(3.14159*clamp(x,.0,1.))+.062*j;
  stream+=line(d-v,39.)*(.44+.56*sin(t*3.+x*14.+j));
 }
 float mist=n(vec2(x*11.-t*4.,y*4.-t));
 vec3 amber=mix(vec3(1.,.32,.014),vec3(1.,.65,.083),consecrate);
 vec3 sun=vec3(1.,.914,.59);
 vec3 color=amber*(.59*rim+stream*.56+.83*exp(-d*3.4)*(.57+mist));
 color+=sun*(gold*.89+.45*etch+glint*exp(-d*4.2)*1.4);
 color+=vec3(.98,.99,.97)*(.45*glint+.11)*line(y,44.);
 COLOR=vec4(color,charge*run*lit*(1.-smoothstep(.69,.975,d)));
}
