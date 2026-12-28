shader_type canvas_item;
render_mode unshaded;
uniform sampler2D island : source_color, filter_linear_mipmap,repeat_disable;
uniform sampler2D scar : source_color, filter_linear_mipmap,repeat_disable;
uniform vec2 island_px = vec2(148.);
uniform vec2 scar_px = vec2(344.,230.);
uniform float sec = 0.0;

// All distances here are in map coordinates. Fit changes with the source aspect ratio.
vec2 turn(vec2 p,float a){float c=cos(a),s=sin(a);return mat2(vec2(c,s),vec2(-s,c))*p;}
float bell(float x){return exp(-x*x);}
float rush(float t,float a,float b){return smoothstep(a,b,t);}
float hash(vec2 p){vec3 a=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float n(vec2 p){
 vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
vec4 over(vec4 dst,vec4 src){return vec4(src.rgb*src.a+dst.rgb*(1.-src.a),src.a+dst.a*(1.-src.a));}
vec4 glow_add(vec4 dst,vec3 l){return vec4(dst.rgb+l, min(1., dst.a+max(l.g,max(l.b,l.r))));}
float inbox(vec2 q){return step(max(abs(q.x),abs(q.y)),.4999);}

void fragment(){
 vec2 p=(UV-.5)*640.;
 float t=sec;
 float hit=t-1.35;
 float r=length(p);
 float a=atan(p.y,p.x+.00001);
 float rise=rush(t,-.06,.53);
 float gather=rise*(1.-rush(t,1.08,1.32));
 float wind=rush(t,.1,1.32);
 float pinch=rush(t,.63,1.29);
 float flare=bell((hit-.05)/.085);
 float burst=rush(hit,-.018,.034)*(1.-rush(hit,.06,.65));
 
 float twist=.8*t+3.1*wind+2.35*pinch;
 float inward=1.-rush(t,.99,1.34);
 
 float reach=mix(92.,147.,rise)*(1.-.94*rush(t,.78,1.34));
 vec3 violet=vec3(.38,.057,1.);
 vec3 amethyst=vec3(.77,.21,1.);
 vec3 frost=vec3(.90,.77,1.);
 vec4 col=vec4(0.);
 // Black gravity well with filamentary purple infall. Cylindrical coordinates keep the seam closed.
 if(t>-.06 && t<1.38){
  float u=r/(reach+6.);
  float phase=a-twist+1.57*log(1.+u*2.85)+u*.93;
  vec2 e=vec2(cos(phase),sin(phase));
  vec2 v=e*vec2(4.1,4.1);
  float foam=n(v+u*1.6+t*2.)*.65+n(v*2.7+u*4.5+t*3.)*.25+n(v*6.+u*14.+t*7.)*.10;
  float braid=sin(phase*3.+.81*sin(phase*2.-u)+.29*sin(phase*5.+t)+.64*(foam-.5));
  float wisp=pow(max(0.,1.-abs(braid-.53)),4.)*.52 + .85*pow(max(0.,braid),5.);
  float env=(1.-smoothstep(.51,1.54,u))*smoothstep(.03,.48,u);
  float cloud=smoothstep(.15,.83,foam+.23*braid)*env;
  col=over(col,vec4(.023,.002,.078,gather*.97*(1.-smoothstep(.13,1.15,u+.17*foam))));
  vec3 fog=(violet*(.66*cloud+.36*wisp*env)+amethyst*(.7*pow(cloud,3.)))*gather;
  float edge=u-.78+.105*braid+.04*(foam-.5);
  float ring=bell(edge/.16)*.36+bell(edge/.021)*.7;
  col=glow_add(col,fog+mix(violet,frost,.25)*ring*foam*gather);
 }
 // The two lips of the rupture part along the diagonal of the actual illustration.
 if(hit>-.075){
  vec2 axis=turn(p,-.489);
  float seam=axis.y+3.8*sin(axis.x*.119)+1.2*sin(axis.x*.38)+.7*sin(axis.x*.74);
  float open=rush(hit,-.027,.255);
  float size=.24+.76*(1.-pow(1.-open,2.4))+.095*bell((hit-.198)/.13);
  vec2 q=vec2(axis.x,axis.y/(.24+.76*open));
  q.y+=sin(q.x*.072+hit*35.)*(1.-open)*9.;
  q=turn(q,.489)/size;
  vec2 uv=q/scar_px;
  vec4 sc=texture(scar,uv+.5);
  sc.a*=inbox(uv)*smoothstep(-.02,.049,hit);
  sc.rgb+=burst*(amethyst*.38+frost*.25);
  col=over(col,sc);
  float front=(1.-smoothstep(0.,27.,abs(axis.x)-mix(2.,196.,rush(hit,-.075,.095))));
  float bolt=(bell(seam/(.95+flare*2.))*1.6+bell(seam/8.)*.50+bell(seam/21.)*.28);
  float hairline=front*rush(hit,-.075,-.015)*(1.-rush(hit,.04,.205));
  col=glow_add(col,(mix(amethyst,frost,flare)*bolt*hairline)+violet*bell(r/127.)*burst*.67);
 }
 // The center turns further than the rim, then the warped stone winds down into a single point.
 float reform=rush(hit,.045,.38);
 float original=1.-rush(t,.76,1.266);
 float scale=original*(1.+.15*rise-.035*bell((t-.35)/.09)) + reform +.136*bell((hit-.335)/.12);
 float bend=wind*inward;
 float spin_total=(.2*rise+2.22*wind+2.90*pinch)*(1.-step(1.285,t));
 float return_rot=-.48*(1.-reform)*step(1.285,t)+.052*bell((hit-.4)/.1);
 float k=r/max(scale, .012)/78.;
 float warp=bend*(.35+(.4+pinch)*1.8);
 float inner=2.40*warp*exp(-k*k*1.31);
 vec2 z=turn(p,-spin_total-inner-return_rot);
 float strain=sin(2.*a-twist*2.+k*3.)*.14+sin(a*3.+k*5.)*.064;
 z*=1.+strain*bend;
 z.x*=1.-.084*bend;
 z.y*=1.+.12*bend;
 vec2 coord=z/(island_px*max(scale,.012));
 vec4 land=texture(island,coord+.5);
 land.a=(land.a<.03?0.:(land.a>.97?1.:land.a))*inbox(coord)*smoothstep(.014,.093,scale);
 float lum=dot(land.rgb,vec3(.24,.62,.14));
 float dye=rush(t,.19,1.07)*(1.-rush(hit,.09,.58));
 vec3 cursed=mix(vec3(.065,.009,.145),vec3(.57,.183,1.),smoothstep(.035,.65,lum))+frost*max(lum-.51,0.)*1.65;
 land.rgb=mix(land.rgb,cursed,dye*.92);
 float sweep=bell((k-1.32+1.51*rush(t,.04,.83))/.11)*gather;
 land.rgb+=sweep*(.35+lum)*frost*.73+amethyst*(1.55*bell((hit-.19)/.105)+.42*pinch*original)*(.55+lum);
 col=over(col,land);
 // Accretion streaks cross the foreground as the last of the rock is pulled inside.
 if(t>0. && hit<.0){
  float u=r/(reach+3.);
  float f=a-twist+u*2.4+.22*sin(a*2.-twist*2.+u*4.);
  vec2 v=vec2(cos(f),sin(f));
  float ridges=sin(f*3.+.21*sin(u*6.));
  float g=n(v*3.1+u*2.+t*4.);
  float bright=pow(abs(ridges),38.)*smoothstep(.36,.79,g);
  float arm=(1.-smoothstep(.58,1.46,u))*smoothstep(.06,.68,u);
  col=glow_add(col,mix(violet,frost,bright)*arm*gather*(bright*1.35+.44*g*pow(abs(ridges),4.)));
  float pupil=smoothstep(.34,1.,pinch);
  float rim=11.*sin(3.14159265*pupil)+4.;
  col=over(col,vec4(.015,.002,.03,smoothstep(.13,.63,pupil)*(1.-smoothstep(rim*.7,rim*1.08,r))));
  col=glow_add(col,pupil*(.76*amethyst*bell((r-rim)/3.)+.59*violet*bell((r-rim)/10.)));
 }
 if(hit>-.14 && hit<.95){
  float speed=1.-pow(1.-rush(hit,.0,.76),1.85);
  float d=r-(24.+217.*speed)*(1.+.033*sin(5.*a+hit*7.)+.026*sin(9.*a-1.));
  float s=pow(sin(a*6.+hit*5.)*.5+.5,.8);
  float pulse=rush(hit,0.,.079)*(1.-rush(hit,.09,.67));
  col=glow_add(col,(violet*bell(d/14.)*.53+mix(amethyst,frost,.32)*bell(d/1.76)*(.29+.94*s))*pulse);
  float core=(bell(r/17.)*.91+bell(r/56.)*.77+bell(r/119.)*.36)*flare;
  col=glow_add(col,core*vec3(1.,.57,1.85)+frost*flare*bell(r/27.));
 }
 COLOR=vec4(col.rgb/max(col.a,.0001),col.a);
}
