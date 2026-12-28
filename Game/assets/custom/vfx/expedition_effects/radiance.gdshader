shader_type canvas_item;
render_mode unshaded, blend_add;
uniform float time_s;
uniform bool dark;
uniform float life;
float hash(vec2 p){
 vec3 p3=fract(p.xyx*vec3(.1031,.1030,.0973));
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
float noise(vec2 p){
 vec2 i=floor(p),u=fract(p);
 u=u*u*(3.0-2.0*u);
 return mix(mix(hash(i),hash(i+vec2(1.,0.)),u.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),u.x),u.y);
}
float bell(float x){return exp(-x*x);}
float cut(float x){return 1.-smoothstep(.0,1.,x);}
void fragment(){
 vec2 p=(UV-vec2(.5,.4))*vec2(1.92,1.08);

 float t=time_s, h=t-.9;
 float f=clamp(h,0.,5.);
 float show=smoothstep(.03,.41,t);
 float pressure=smoothstep(.17,.91,t);
 float blast=bell(h*9.6);
 float outwards=1.-exp(-f*6.2);
 float dia=.035+.20*show-.117*pressure+.248*outwards-.024*smoothstep(.45,1.38,h);
 float shiver=dark ? (bell((h-.322)*28.)+.7*bell((h-.455)*28.)+.5*bell((h-.59)*28.)) : 0.;
 vec2 q=p*vec2(.82+.16*float(!dark),1.);
 float r=length(q);
 vec2 n=q/max(.0001,r);
 float op=show*(.65+.35*pressure)+blast;
 float live=1.-smoothstep(.34,1.8,h)*.43;
 vec3 hot=dark ? vec3(.79,.12,1.0):vec3(1.,.51,.075);
 vec3 core=dark ? vec3(.95,.74,1.):vec3(1.,.96,.6);
 vec3 cold=dark ? vec3(.235,.064,.94):vec3(.16,.42,.76);
 float drift=.135*t+.31*outwards;
 vec2 v=mat2(vec2(cos(drift),sin(drift)),vec2(-sin(drift),cos(drift)))*n;
 float rays=.43*noise(v*17.+3.8)+.39*noise(v*41.+9.7)+.18*noise(v*114.);
 float turbulence=noise(q*4.4-vec2(.36*t,.18*t))+.55*noise(q*12.+n*(t*.42))+.21*noise(q*35.+t*.4);
 float strength=(.25+blast*.85+.43*live);
 float beam=pow(clamp(rays*1.14,0.,1.),4.)*exp(-r*3.1)*show*(.4+outwards+2.*blast);
 vec3 col=cold*(.079+.21*turbulence)*bell((r-dia)*4.3)*op;
 float flare=bell(p.y/(.006+blast*.019))*exp(-abs(p.x)*2.65);
 float spark=bell(p.y/.0027)*exp(-abs(p.x)*2.75);
 col+=mix(hot,core,.44)*(flare+spark*.8)*(.15*live+.95*blast);
 col+=hot*bell(p.y/.086)*exp(-abs(p.x)*2.3)*(.18+.88*blast);
 if(!dark){
    col+=mix(hot,core,.32)*beam*1.56;
    col+=hot*(.145+.46*turbulence)*bell((r-dia)*6.)*strength;
    col+=core*(.086+.12*turbulence)*bell((r-dia)*21.)*live;
    float stream=noise(vec2(p.x*19.+p.y*2.,p.y*.8+t*.6));
    col+=mix(hot,core,stream*.67)*pow(stream,2.4)*bell(p.x*3.45)*(.23+.65*blast)*show;
    col+=hot*(1.+.45*turbulence)*exp(-abs(p.x)*13.)*bell(p.y*1.7)*(.34+.99*blast);
    col+=core*bell(p.x*61.)*bell(p.y*2.15)*(.53+.81*blast);
 }else{
    // Ragged eyelids tear open, then form a corona of violet fire.
    float split=.048+.51*smoothstep(0.,.24,t)-.21*pressure+.58*outwards;
    float rr=length(vec2(q.x,q.y/split));
    float speck=noise(v*12.-1.4*t)+.48*noise(v*24.+q*14.+t*.76);
    float fire=rr-dia+.034*(speck-.7)+.058*(turbulence-.8);
    float crown=bell(fire*12.)*.55+bell(fire*37.)*.34+bell(fire*92.)*.27;
    col+=vec3(.29,.038,.72)*pow(turbulence,2.65)*bell(fire*4.7)*(.42+.74*live);
    col+=mix(cold,hot,turbulence*.76)*crown*(.51+blast*.62+shiver*.41)*live;
    col+=mix(hot,cold,rays)*beam*2.32;
    col*=.16+.84*smoothstep(-.116,-.005,fire);
    col+=hot*bell(rr*7.)*1.5;
    col+=core*bell(p.x*154.)*bell(p.y*7.4)*2.;
    col+=hot*bell(p.x*40.)*bell(p.y*4.7);
 }
 float rad=.11+.93*(1.-exp(-f*3.4));
 float ring=bell((r-rad)*83.)+.32*bell((r-rad)*31.);
 col+=mix(hot,core,.65)*ring*cut(f*1.65)*smoothstep(.0,.08,h)*(.33+rays*.61);
 col+=mix(hot,core,.66)*bell(r*2.8)*blast*(.94+.56*rays);

 col*=smoothstep(.0,.13,t)*life*(1.-.29*blast);
 col*=1.-.84*smoothstep(.22,.37,abs(p.y));
 COLOR=vec4(col,1.);
}
