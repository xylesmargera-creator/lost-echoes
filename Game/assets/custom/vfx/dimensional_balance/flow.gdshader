shader_type canvas_item;
render_mode unshaded,blend_add;
uniform float time;
uniform vec2 ratio;
uniform vec2 change;
uniform vec2 impulse;
uniform vec2 summit;
float glow(float x, float r){return exp(-abs(x)/r);}
float square(float x){return x*x;}
float haze(float x,float y){return exp(-x*x-y*y);}
float star(vec2 d){return haze(d.x/1.3,d.y/16.)+haze(d.y/1.2,d.x/24.)+1.6*haze(d.x/4.,d.y/4.);}
void fragment(){
    vec2 p = (UV-.5)*vec2(680.,170.);
    bool danger=p.x<0.;
    float x=abs(p.x);
    float y=p.y;
    float amount=danger?ratio.x:ratio.y;
    float boost=danger?impulse.x:impulse.y;
    float full=danger?summit.x:summit.y;
    float dir=danger?change.x:change.y;
    vec3 light=danger?vec3(.75,.20,1.):vec3(.08,.72,1.);
    vec3 base=danger?vec3(.30,.025,.66):vec3(.015,.23,.70);
    float speed=time;
    float pulse=.5+.5*cos(time*3.8);
    float inner=33.-.7*abs(y);
    float outer=258.-abs(y)*.88;
    float pos=(x-inner)/(outer-inner);
    float front=inner+amount*(outer-inner);
    float beam=x-front;
    float f=smoothstep(-1.,.5,x-inner)*(1.-smoothstep(-.8,.5,beam))*smoothstep(0.,.002,amount);
    float groove=1.-smoothstep(9.3,10.,abs(y));
    float a=sin(.045*x-speed*3.6+sin(.062*x-speed*2.7))*3.5;
    float b=cos(.095*x-speed*3.2)*2.5;
    float ray=glow(y-a,1.3)+.58*glow(y-b-1.,1.);
    float sweep=fract(pos*.9-speed*.53);
    float drift=glow(fract(pos*.92-time*dir*1.25)-.5,.065);
    vec3 color=base*(.91+.14*sin(x*.049-speed*3.)) + light*(.14+.15*cos(y*.36)+ray*(.49+.5*boost));
    color+=vec3(.43,.58,.67)*(ray*.44+.72*glow(y+7.5,1.2)+.32*glow(y-8.,1.));
    color+=light*.35*drift*boost;
    color+=light*(.34+.42*full)*glow(sweep-.4,.075);
    color+=vec3(.78,.89,1.)*glow(beam,1.7);
    vec3 ink=color*f*groove;
    ink+=light*f*glow(y,12.)*(.115+full*(.26+.2*pulse));
    ink+=light*haze(beam/12.,y/18.)*(.30+boost*.36)*smoothstep(0.,.025,amount);
    ink+=star(vec2(beam,y))*(light+.43)*(.66*boost+.12*full);
    ink+=full*(.45+.32*pulse)*light*(glow(abs(y)-14.,3.)*smoothstep(28.,45.,x)*(1.-smoothstep(245.,260.,x))+haze((x-258.)/20.,y/24.));
    ink+=light*boost*haze(x/44.,y/26.)*.54;
    float arc=mod(time*115.,400.)-58.;
    ink+=light*.4*star(vec2(x-arc,y+15.))*smoothstep(48.,70.,x)*(1.-smoothstep(220.,250.,x))*full;
    if (danger) {
        float split=abs(y+4.*sin(x*.23+speed*3.3)+1.4*cos(x*.61-speed*4.1));
        ink+=vec3(1.,.52,.88)*glow(split,.81)*full*groove*f*(.4+pulse*.5);
    }
    // Additive light follows the same parent fade as the meter frame.
    COLOR=vec4(ink * COLOR.a,1.);
}
