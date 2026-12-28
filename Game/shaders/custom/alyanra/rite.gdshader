shader_type canvas_item;
render_mode unshaded;
uniform float t;
uniform float seal;
uniform float hit;
uniform float wrap;
uniform float shadow;
uniform float gold;
uniform float reach;
uniform float phase;
uniform float kind; // 0 equipment, 1 purification, 2 / 3 Attack and Skill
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

float ring(float r,float at,float stroke){return beam(r-at,stroke);}
float line_wheel(float a,float count,float width){
 return 1.-smoothstep(width*.5,width,abs(fract(a*count/TAU+.5)-.5));
}
float sector(float d,float low,float high){
 return smoothstep(low-.004,low,d)*(1.-smoothstep(high,high+.004,d));
}
void fragment(){
 vec2 p=(UV-.5)*2.;
 float r=length(p);
 vec2 dir=p/max(.0001,r);
 float a=atan(p.y,p.x+.00001);
 float turn=t*(kind==1.?1.12:.87)+phase;
 float weight=kind==1.?.737:(kind==0.?.542:.713);
 float k=r/weight;
 float wheel=0.;
 if(seal>.002){
    float angle=a+turn*.47;
    float edge=abs(fract((a-turn*.65)*12./TAU+.5)-.5);
    float facets=cos((edge*2.-.0)*PI/12.);
    float f=k*facets;
    wheel+=ring(k,1.,.005)+.52*ring(k,.98,.004)+ring(f,.746,.005)+.54*ring(k,.712,.003);
    wheel+=sector(k,.83,.97)*line_wheel(angle,96.,.094)*.78;
    wheel+=ring(k,.79,.008)*smoothstep(.25,.68,cos(angle*12.));
    float tooth=abs(fract(angle*12./TAU+.5)-.5);
    float diamond=abs(k-.999)+tooth*.48;
    wheel+=beam(diamond-.111,.007)+.86*beam(diamond,.067);
    float needle=abs(fract((a-turn*.28)*8./TAU+.5)-.5);
    wheel+=beam(needle+.16*abs(k-.73)-.084,.005)*1.3;
    wheel+=pow(max(0.,cos(8.*(a-turn*.28))),160.)*beam(k-1.,.16)*.68;
    wheel+=.88*ring(f,.621,.006)*step(.3,cos((a+turn)*4.));
    wheel+=.19*ring(k,.85,.155);
    if(kind>1.5){
        float sword=pow(max(0.,cos(a*8.+1.57)),170.)*beam(k-.78,.32);
        float petal=ring(k,.825+.168*cos(6.*a-t*3.),.028);
        float bloom=ring(k,.71+.17*cos(6.*a+t*3.),.014)+petal;
        wheel=kind<2.5?wheel*.65+sword*1.6:wheel*.26+bloom+.21*ring(k,.82,.22);
    }
    wheel*=seal;
 }
 float ink=0.,purple=0.;
 if(shadow>.002){
    float m=fb(dir*4.+vec2(k*3.+t,t*1.49));
    float w=fb(dir*6.8+vec2(t*1.26,k*5.7-t));
    float v=.58+.6*m+.28*w;
    ink=smoothstep(.57,.84,v-k*.31)*sat(1.-abs(k-.82)*1.78)*1.34;
    purple=(beam(k-v,.018)+.59*beam(k-v+.07,.056))*m+beam(k-v+.28,.08)*.71;
 }
 float coil=0.;
 if(wrap>.001){
    float b=abs(fract((a+t*4.)*2./TAU+k*.94-.5)-.5);
    coil=(beam(b,.009)+.38*beam(b,.064))*beam(k-.81,.39)*wrap;
    coil+=.48*pow(max(0.,sin(16.*a+turn)),12.)*ring(k,.69,.32)*wrap;
 }
 float flare=0.;
 if(hit>.001){
    float edge=kind==2.?12.:8.;
    flare=beam(k,.52)*1.55+beam(p.y,.018)*beam(p.x,.49);
    flare+=(pow(max(0.,cos(a*edge+t*1.4)),44.)+.76*pow(n(dir*43.+t),3.))*ring(k,.53,.52);
    flare+=ring(k,reach*1.35,.032)*(1.-reach);
    flare*=hit;
 }
 float shaft=(beam(p.x,.026)+beam(p.x,.128)*.52+beam(p.x+.084,.006)*.3+beam(p.x-.084,.006)*.3);
 shaft*=gold*(1.-smoothstep(.01,.52,p.y))*(.84+.25*n(vec2(57.*p.x,t*11.)));
 float glint=wheel+coil+flare+shaft;
 vec3 tint=mix(vec3(1.,.585,.067),vec3(1.,.965,.74),sat(glint*.78+gold*.3));
 vec3 stain=mix(vec3(.048,.014,.105),vec3(.51,.118,.91),sat(purple));
 float blackout=(ink+purple)*shadow;
 vec3 rgb=mix(stain,tint,sat(glint*1.32));
 COLOR=vec4(rgb,sat(blackout+glint)*(1.-smoothstep(.9,1.,r)));
}
