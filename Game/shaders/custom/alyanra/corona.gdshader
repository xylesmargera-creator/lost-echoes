shader_type canvas_item;
render_mode unshaded;
uniform float t;
uniform float power=0.;
uniform float squeeze=0.;
uniform float surge=0.;
uniform float small=0.;
uniform vec2 pointer;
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
 vec2 uv=UV*2.-1.;
 vec2 p=uv/(1.+power*.14+surge*.42-squeeze*.48);
 float r=length(p);
 vec2 dir=p/max(.0001,r);
 float a=atan(p.y,p.x+.00001);
 float twist=t*.68;
 float gas=fb(dir*5.+vec2(twist,-t*.96)+r*2.);
 float hot=fb(dir*9.+vec2(t*.3,r*7.-t*.8));
 float rim=.232+(gas-.5)*.045;
 float winds=beam(r-rim,.018+hot*.035);
 float ob=pow(max(0.,cos(20.*a+t*1.52+gas*2.)),26.);
 float concentric=pow(max(0.,cos(12.*a-t*.87)),90.);
 float tendrils=pow(n(dir*32.+t*.34),4.);
 float align=pow(max(0.,cos(8.*a+t*.24)),52.);
 float rays=(concentric*.65+ob*.72+tendrils*1.6+align*power*1.35)*beam(r-.22,.155+.09*power);
 float flare=0.;
 for(int i=0;i<3;i++){
    float q=float(i);
    float phase=fract(t*.205+q*.354);
    float angle=floor(t*.205+q*.354)*2.399+q*2.01+phase*.49;
    vec2 g=vec2(cos(angle),sin(angle))*.225;
    float d=length(p-g)-(.019+phase*.175)*(1.+.13*sin(17.*a+5.*t)+.19*gas);
    flare+=(beam(d,.0035)+.52*beam(d,.014))*smoothstep(.225,.285,r)*sin(phase*PI)*sin(phase*PI);
 }
 float energy=power+surge;
 float burn=(1.-smoothstep(.085,rim+.014,r));
 vec3 amber=vec3(1.,.51,.055),gold=vec3(1.,.815,.32);
 float ring=beam(r-rim,.005)*1.5+beam(r-rim*(1.34+.012*sin(t*2.)),.002)*(.16+.48*power);
 float stream=0.;
 for(int i=0;i<19;i++){
    float k=float(i);
    float u=fract(t*(.197+.013*mod(k,7.))+k*.437);
    float an=k*2.4+t*.16+u*u*1.9;
    vec2 c=vec2(cos(an),sin(an))*(.86-.65*u);
    c+=pointer*power*(1.-u)*.5;
    float d=length(uv-c);
    stream+=(beam(d,.005)*2.+.16*beam(d,.016))*sin(u*PI)*(.34+power);
 }
 float b=ring+winds*(.38+hot*.55)+rays+flare+burn*1.4+stream;
 b+=.20*beam(r,.38)+surge*.35;
 b+=.25*beam(uv.y,.004)*beam(uv.x,.54)*(1.+power);
 vec3 col=mix(amber,gold,sat(.25+gas*.62+energy*.48));
 col=mix(col,vec3(1.,.98,.86),sat(burn*.92+ring*.52+flare*.45+stream+.37*surge));
 COLOR=vec4(col,sat(b)*(.85+.12*power)*(1.-smoothstep(.79,1.,length(uv))));
}
