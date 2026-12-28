shader_type canvas_item;
render_mode unshaded;
uniform float t;
float h(vec2 p){
 vec3 a=fract(vec3(p.xyx)*vec3(.1031,.11369,.13787));
 a+=dot(a,a.yzx+19.19);
 return fract((a.x+a.y)*a.z);
}
float n(vec2 p){
 vec2 a=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(h(a),h(a+vec2(1,0)),f.x),mix(h(a+vec2(0,1)),h(a+1.),f.x),f.y);
}
float fb(vec2 p){return n(p)*.54+n(p*2.35+11.)*.28+n(p*4.77-5.)*.13+n(p*9.51)*.05;}
float beam(float x,float w){return exp(-abs(x)/w);}
float sat(float x){return clamp(x,0.,1.);}

void fragment(){
 vec2 p=UV*vec2(1920.,1080.);
 // Confine cloud movement and sunlight to the open arches and floor.
 float arch=smoothstep(1210.,1300.,p.x)*(1.-smoothstep(1740.,1810.,p.x));
 float gap=arch*(1.-smoothstep(558.,630.,p.y));
 float clouds=fb(p*vec2(.006,.016)-vec2(t*.082,0.));
 float bank=smoothstep(.35,.76,clouds)*gap*(.38+.62*smoothstep(340.,520.,p.y));
 float slit=p.x+p.y*.47+55.*sin(t*.30);
 float fade=1.-smoothstep(540.,990.,p.y);
 float striae=pow(n(vec2(slit*.010,t*.088)),2.);
 float rays=(.36*beam(slit-1620.,145.)+.42*striae+.2*beam(slit-1764.,12.))*smoothstep(1230.,1490.,slit)*fade;
 float edge=beam(slit-1407.,5.)+beam(slit-1567.,13.)+beam(slit-1790.,10.);
 float floor_mask=smoothstep(730.,860.,p.y)*max(smoothstep(1660.,1830.,p.x),1.-smoothstep(32.,70.,p.x));
 float reflect=pow(n(vec2(p.y*.18+sin(t*.6),.001*p.x+t*.28)),4.)*floor_mask;
 vec2 d=p-vec2(1570.,264.);
 float r=length(d),a=atan(d.y,d.x+.0001);
 float glow=(.36+.2*sin(t*1.6))*(beam(r-92.,2.8)+beam(r,70.)+pow(max(0.,cos(16.*a+.29*t)),64.)*beam(r,86.));
 float corners=beam(p.x-1134.,6.)+beam(p.x-1871.,4.)+beam(p.x-36.,5.);
 float gold=beam(p.y-540.-440.*sin(t*.56+p.x*.001),45.)*corners;
 float archShade=gap*.10*(1.-clouds);
 float title=.49*exp(-pow(abs(p.x-960.)/360.,2.)-pow(abs(p.y-50.)/66.,2.));
 float light=bank*.48+rays*.56+edge*fade*.19+glow+reflect*.74+gold*.81;
 float dust=0.;
 for(int j=0;j<2;j++){
    float idx=float(j);
    vec2 g=p/(113.+idx*44.)+vec2(t*.047,t*(.11+.087*idx));
    vec2 grid=floor(g);
    vec2 off=fract(g)-vec2(.5)-.28*sin(vec2(9.2,21.)*h(grid)+vec2(t*.63,t*.46));
    float b=.5+.5*cos(t*2.+10.*h(grid));
    dust+=(beam(length(off),.008)*2.+beam(length(off),.027)*.25)*b;
 }
 light+=dust*(.28+smoothstep(1130.,1510.,p.x));
 vec3 l=mix(vec3(1.,.774,.32),vec3(1.,.992,.89),sat(rays*.76+bank+glow+reflect+dust));
 float shade=archShade+title;
 COLOR=vec4(mix(l,vec3(.14,.059,.02),shade/max(.0001,shade+light)),sat(shade+light));
}
