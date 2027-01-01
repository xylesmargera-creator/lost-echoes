shader_type canvas_item;
render_mode unshaded, blend_add;
uniform vec4 hue:source_color;
uniform vec4 heart:source_color;
uniform float time;
uniform float speed = 1.0;
uniform float weight = 1.0;
uniform float scatter = .4;
uniform float fade = 1.0;
uniform int mode = 0;
float hash(vec2 p){vec3 a=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float n(vec2 p){
 vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
float f(vec2 p){
 mat2 m=mat2(vec2(1.71,1.08),vec2(-1.08,1.71));
 return n(p)*.56+n(m*p)*.28+n(2.07*m*p)*.12+n(m*m*m*p)*.04;
}
void fragment(){
 vec2 uv=UV;
 float x=uv.x;
 float age=time*speed;
 float y=uv.y*2.-1.;
 float window=smoothstep(.0,.062,x)*smoothstep(.0,.1,1.-x);
 float s=sin(3.14159*x);
 vec2 p=vec2(9.*x-age*4.,y*3.);
 float wave=f(p+age*.2);
 float drift=(f(vec2(5.*x-age,y*1.1+age*.65))-.5)*scatter;
 float z=y-drift*s;
 float tex=f(p*vec2(1.3,1.9)+vec2(-age*3.,wave*2.7));
 float field=f(p*vec2(1.9,5.)-vec2(age*8.,tex*1.7));
 float tail=pow(abs(z),.75);
 float burn=exp(-tail*5.)*(.52+1.6*tex);
 float whorl=max(0.,(tex+.15*field-.51)*3.2);
 float nerve=pow(max(0.,1.-abs(z)*1.5),4.)+pow(max(0.,1.-abs(z-.14*sin(x*18.-age*3.)*s)*2.),6.)*.42;
 float lines=pow(max(.0,1.-abs(z+(.11+.45*wave)*cos(x*12.+age*4.)*s)*4.),3.);
 float streak=pow(max(0.,field-.59)*2.8,2.);
 float hot=0.;
 if(mode==0){
   burn+=whorl*whorl*1.48*exp(-abs(z)*4.2)+lines*.8;
   hot=nerve*(.32+.81*tex)+streak*.4+lines*.45;
 }else if(mode==1){
   float tongues=f(vec2(x*19.-age*9.,z*6.+wave*3.1));
   burn=exp(-abs(z)*4.1)*(.91+whorl+max(0.,tongues-.5)*4.1);
   hot=pow(max(0.,.86-abs(z)*2.49+.71*(tongues-.35)),2.3)+streak*.3;
 }else if(mode==2){
   float e=abs(y)*2.6;
   float halo=exp(-e*e);
   burn=halo*(1.71+tex*2.45)+whorl*exp(-e);
   hot=exp(-e*e*11.)*1.55+lines*.26;
 }else{
   float bar=sin((z+wave*.21)*44.+age);
   burn=(1.-smoothstep(.0,.89,abs(z)))*(.4+whorl*1.34+.31*bar);
   hot=pow(nerve,1.76)+streak*.66+lines*.64;
 }
 vec3 rgb=hue.rgb*burn*weight+heart.rgb*hot;
 COLOR=vec4(rgb,fade*window*(1.-smoothstep(.62,1.,abs(y))));
}
