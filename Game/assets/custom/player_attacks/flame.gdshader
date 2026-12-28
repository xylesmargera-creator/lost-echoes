shader_type canvas_item;
uniform float clock;
uniform float strength;
uniform float phase;
uniform int kind;
float hash(vec2 p){
 vec3 a=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
 a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);
}
float noise(vec2 p){
 vec2 a=floor(p),b=fract(p);b=b*b*(3.-2.*b);
 return mix(mix(hash(a),hash(a+vec2(1,0)),b.x),mix(hash(a+vec2(0,1)),hash(a+1.),b.x),b.y);
}
float field(vec2 p){return noise(p)*.57+noise(p*2.08+4.)*.29+noise(p*4.32-3.)*.14;}
void fragment(){
 vec2 st=UV;float u=st.x;float v=st.y;
 float t=clock;
 vec2 p=vec2(u*7.+t*3.1,v*3.6-t*5.2);
 if(kind==1)p=vec2(u*6.-t*3.2,v*2.65-t*4.8);
 if(kind==2)p=vec2(u*7.+t*1.65,v*3.1-t*6.4);
 float d=field(p+vec2(3.2,0.));
 p.x+=1.38*d+.8*sin(p.y*1.7+p.x*.72+t*4.)*(.2+v);
 float n=field(p), fine=field(p*1.7+6.);
 float f=0.;float a=1.;
 if(kind==0){
   float fade=smoothstep(.0,.43,u);
   float path=.68+.075*sin(u*3.14)+.09*(d-.5);
   float width=(.082+.09*(1.-u)+.137*sin(3.14*u))*(.21+.79*smoothstep(0.,.42,u));
   float r=abs(v-path)/width;
   f=1.14-r*1.04+(n-.55)*2.46+(fine-.5)*.51;
   f-=(1.-fade)*1.52+(1.-strength)*1.36;
   f+=.24*smoothstep(.77,1.,u);
   a=(1.-smoothstep(.978,1.,u))*smoothstep(0.,.07,u)*smoothstep(0.,.12,v)*(1.-smoothstep(.88,1.,v));
 }else if(kind==1){
   float s=pow(max(0.,sin(clamp(u,0.,1.)*3.14159)),.64);
   f=1.05-abs(v-.29)*2.63/max(.1,s)+(n-.5)*1.64+(fine-.5)*.4;
   f+=strength*.3-.25;
   a=smoothstep(.0,.06,v)*(1.-smoothstep(.75,1.,v))*smoothstep(.0,.11,u)*(1.-smoothstep(.9,1.,u));
 }else{
   float shell=pow(max(0.,sin(u*3.14159)),.45);
   f=1.27-v*2.08/max(.15,shell)+(n-.51)*2.58+(fine-.5)*.39-(1.-strength)*1.45;
   a=smoothstep(.0,.07,v)*smoothstep(.0,.07,u)*(1.-smoothstep(.9,1.,u))*(1.-smoothstep(.76,1.,v));
 }
 vec3 rgb=mix(vec3(.82,.055,.018),vec3(1.,.247,.018),smoothstep(.15,.26,f));
 rgb=mix(rgb,vec3(1.,.54,.034),smoothstep(.42,.51,f));
 rgb=mix(rgb,vec3(1.,.84,.19),smoothstep(.67,.75,f));
 rgb=mix(rgb,vec3(1.,.987,.78),smoothstep(.89,1.14,f));
 float alpha=smoothstep(.055,.185,f)*a;
 COLOR=vec4(rgb,alpha*min(1.,strength*3.));
}
