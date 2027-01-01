shader_type canvas_item;
render_mode unshaded,blend_add;
uniform vec4 tint:source_color;
uniform float age;
uniform float mixval;
uniform float size=1.;
uniform int kind=0;
uniform vec2 focus=vec2(.5,.46);
float h(vec2 p){vec3 a=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float n(vec2 p){
 vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
 return mix(mix(h(i),h(i+vec2(1.,0.)),f.x),mix(h(i+vec2(0.,1.)),h(i+1.),f.x),f.y);
}
float veins(vec2 p){
 vec2 id=floor(p),f=fract(p);
 float a=3.,b=3.;
 for(int i=-1;i<=1;i++){for(int j=-1;j<=1;j++){
  vec2 k=vec2(float(i),float(j));vec2 u=k+vec2(h(id+k),h(id+k+54.))-f;
  float l=dot(u,u);
  b=min(b,max(a,l));a=min(l,a);
 }}
 return sqrt(b)-sqrt(a);
}
void fragment(){
 vec2 uv=UV;
 vec4 a=texture(TEXTURE,uv);
 vec2 delta=TEXTURE_PIXEL_SIZE*5.;
 float shade=dot(a.rgb,vec3(.34,.45,.21));
 float edge=1.-min(min(texture(TEXTURE,uv+vec2(delta.x,0)).a,texture(TEXTURE,uv-vec2(delta.x,0)).a),min(texture(TEXTURE,uv+vec2(0.,delta.y)).a,texture(TEXTURE,uv-vec2(0.,delta.y)).a));
 float cloud=n(uv*19.+vec2(0.,age*1.65))+.35*n(uv*55.-age);
 float bands=pow(max(0.,cos((uv.x*.88+uv.y+cloud*.064)*17.-age*5.1)),17.);
 float z=length(uv-focus);
 float energy=.0;
 if(kind==0){
   float v=veins(uv*size*8.+.16*n(uv*32.));
   energy=.32*edge+.21*cloud+(.68+.27*sin(age*7.+uv.y*5.))*exp(-v*33.)+bands*.34;
 }else if(kind==1){
   energy=pow(shade,1.71)*(.76*cloud+1.03*bands)+.42*edge;
 }else if(kind==2){
   float th=length((uv-focus)*vec2(1.,1.1));
   energy=pow(max(0.,1.-th*size),1.2)*(.72+cloud*.71+bands*.43);
 }else{
   float front=fract(age*.85);
   energy=pow(max(0.,1.-abs(uv.y+.1*cloud+front*1.48-1.29)*4.),1.8)*1.3+edge*.49;
 }
 COLOR=vec4(mix(tint.rgb,vec3(1.,.98,.85),clamp(energy-.64,0.,.59))*energy,mixval*a.a);
}
