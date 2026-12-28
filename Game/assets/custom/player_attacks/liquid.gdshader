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

// A travelling sheet with a thin surface film, bands of caustics and torn foam.
void fragment(){
 vec2 uv=UV;
 float u=uv.x;
 float z=uv.y*2.-1.;
 float t=clock;
 float N=kind==1?3.9:6.3;
 vec2 p=vec2(N*u-7.9*t+phase,z*2.35);
 float swell=field(p*vec2(.86,1.)+6.32);
 vec2 q=p+vec2(.92*swell,.96*swell+.24*sin(u*16.-10.*t));
 float n=field(q*vec2(1.,1.62));
 float fine=field(q*vec2(2.6,3.8)+t*2.);
 float taper=pow(max(.0001,sin(u*3.141592)),.61);
 float center=(swell-.5)*.24+.066*sin(u*14.-t*22.);
 float w=(.38+.28*n+.11*sin(u*9.-t*27.))*taper*strength;
 float v=(z-center*taper)/max(.001,w);
 float shell=abs(v);
 float light=sin(v*10.+n*9.+u*4.-t*14.);
 float inner=n*.45+.15*fine+.17*light+.21+.22*v;
 float wet=1.-shell+(fine-.5)*.6+(n-.5)*.69;
 float foam=smoothstep(.02,.23,(v-.54)*.6+(fine-.53)*1.3+(n-.42)*.9);
 vec3 col=mix(vec3(.032,.19,.56),vec3(.015,.57,.97),smoothstep(.19,.62,inner));
 col=mix(col,vec3(.12,.9,1.),smoothstep(.53,.73,inner));
 col=mix(col,vec3(.74,1.,1.),smoothstep(.68,.79,inner));
 float glint=1.-smoothstep(.017,.086,abs(n+.14*v+.09*light-.57));
 col=mix(col,vec3(.82,.99,1.),glint*.79);
 col=mix(col,vec3(.95,1.,1.),max(foam,smoothstep(.76,.99,shell)*.9));
 float alpha=smoothstep(-.06,.095,wet)*(.78+.22*foam);
 float spit=smoothstep(.62,.705,fine)*smoothstep(.55,.78,n+.08)*smoothstep(.0,.44,wet+.61);
 col=mix(col,vec3(.88,1.,1.),spit);
 alpha=max(alpha,spit);
 alpha*=smoothstep(.015,.23,strength)*smoothstep(.0,.04,u)*(1.-smoothstep(.96,1.,u))*(1.-smoothstep(.90,.999,abs(z)));
 COLOR=vec4(col,alpha);
}
