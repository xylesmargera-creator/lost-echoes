shader_type canvas_item;
render_mode unshaded;
uniform float frame;
uniform float pulse;
uniform vec3 beats;

const vec3 INK=vec3(.010,.002,.025);
const vec3 RED=vec3(1.,.008,.044);
const vec3 HOT=vec3(1.,.275,.012);
const vec3 IRIS_GOLD=vec3(1.,.765,.19);

float hash(vec2 p){
    vec3 a=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
    a+=dot(a,a.yzx+33.33);
    return fract((a.x+a.y)*a.z);
}
float flow_noise(vec2 p){
    vec2 i=floor(p);
    vec2 f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),
               mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
float fall(float d,float w){return exp(-abs(d)/w);}
float shard(vec2 p){return abs(p.x)*1.84+abs(p.y);}

// Bend opposite sides around the same point. An odd displacement field
// keeps the core, glowing seam and every expanding front concentric.
vec2 bend(vec2 p,float t){
    float r=length(p);
    vec2 q=p;
    float angle=.067*sin(4.2*t-r*.076)+.026*sin(r*.17-8.*t);
    q+=vec2(-p.y,p.x)*angle;
    q.x+=sin(p.y*.126)*(1.3+1.6*sin(.081*r-8.*t));
    q.y+=sin(p.x*.174)*(1.8+1.5*cos(.133*r-5.*t));
    return q;
}

// A few tapered branches grow from the edges and dissolve into the haze.
float arc(vec2 q,float t,float i){
    float seed=i*17.83;
    float a=i*2.400+.36*sin(t*3.1+seed);
    vec2 v=vec2(cos(a),sin(a));
    vec2 p=vec2(dot(q,v),dot(q,vec2(-v.y,v.x)));
    float x=(p.x-45./shard(v))/(28.+hash(vec2(seed,17.))*45.+14.*pulse);
    float j=x*7.;
    float k=floor(t*13.+i);
    float y=mix(hash(vec2(floor(j)+seed,k)),hash(vec2(floor(j)+1.+seed,k)),fract(j))-.5;
    float dist=abs(p.y-y*19.*smoothstep(.0,.32,x));
    float tail=1.-smoothstep(.33,1.,x);
    float life=smoothstep(.13,.82,flow_noise(vec2(i,t*6.)));
    return (fall(dist,.82*tail+.16)+.29*fall(dist,3.8))*smoothstep(-.03,.12,x)*tail*life;
}

void fragment(){
    vec2 p=(UV-.5)*vec2(384.,336.);
    float t=(frame-21.)/60.;
    float enter=smoothstep(21.,34.,frame);
    float exit_fade=1.-smoothstep(132.,156.,frame);
    float life=enter*exit_fade;
    vec2 warped=bend(p,t);
    float r=length(p);
    float dist=shard(warped);
    // Flow out along both diagonals. Use finer filaments near the tips.
    vec2 flow=vec2(dist*.061-t*4.9,dot(p,vec2(.077,.046)));
    float smoky=flow_noise(flow);
    float cinder=flow_noise(flow*2.41-vec2(t*4.3,t*.81));
    float grain=flow_noise(p*.38+vec2(t*1.7,-t*8.));
    float plume=.54*smoky+.29*cinder+.17*grain;
    // Opposite radii get equal displacement. Only their light and arc
    // intensity differ, so even a frayed tip cannot shift the contour.
    float split=flow_noise(vec2(flow.x,abs(flow.y)*1.4+t*.5));
    float fray=.65*(split-.5)+.35*(flow_noise(abs(p)*.207+vec2(t,4.*t))-.5);
    float size=(.19+.81*life)*(1.+.129*pulse+.035*sin(t*10.1));
    float d=dist/size;
    float edge=d-51.+(20.*fray+3.*sin(t*12.-r*.37))*smoothstep(20.,61.,d);
    float haze=fall(edge,19.)*(.44+.4*pulse)*(.41+plume);
    float alpha=haze;
    vec3 col=RED*(.38+.35*smoky);

    // Soft, broken incandescent fringes instead of a copy of the full gem.
    for(int i=0;i<3;i++){
        float u=clamp((frame-beats[i])/33.,0.,1.);
        float push=1.-pow(1.-u,2.);
        float strength=smoothstep(.0,.13,u)*(1.-smoothstep(.19,1.,u));
        float front=dist-(54.+72.*push);
        float ragged=front+fray*(25.+23.*push);
        float torn=smoothstep(.16,.67,plume+.15*sin(dist*.18-t*14.));
        float shadow=fall(ragged+10.,9.+9.*push)*strength;
        float rim=fall(ragged,3.6+3.*push)*strength*torn;
        float fire=fall(ragged+4.,9.)*strength*(.26+smoky*.74);
        col=mix(col,INK,.94*shadow);
        col+=RED*(fire+rim*.44)+HOT*rim*2.35;
        alpha=max(alpha,min(1.,.88*shadow+.87*fire+rim));
    }

    // Deep gravity shadow, a thin wandering rupture and a tapered hot pupil.
    float inside=1.-smoothstep(-14.+4.*pulse,14.,edge);
    float strand=fall(edge+4.,3.2)*smoothstep(.15,.66,cinder);
    float embers=fall(edge,9.3)*(.16+.96*smoky);
    float dark=1.-smoothstep(-16.,4.,edge);
    col=mix(col,INK+vec3(.044,.002,.018)*smoky,inside);
    col+=RED*(strand*.65+embers*.77)+HOT*strand*(.26+.73*pulse);
    alpha=max(alpha,max(.94*inside,.83*embers+.71*strand));
    vec2 q=warped/size;
    float pupil=(abs(q.x)*2.28+abs(q.y))/(1.+.17*pulse);
    float iris=pupil-16.5+2.6*fray;
    float flare=fall(iris,2.4);
    col+=dark*(RED*fall(iris,8.)+HOT*fall(iris,4.1)+IRIS_GOLD*flare*(.64+.44*pulse));
    col=mix(col,INK,(1.-smoothstep(4.,15.,pupil))*.98);
    float forks=0.;
    for(int i=0;i<8;i++)forks=max(forks,arc(q,t,float(i)));
    forks*=.55+pulse*.78;
    col+=mix(RED,HOT,pulse*.58)*forks;
    alpha=max(alpha,forks);
    // Let the tips evaporate first as she rises.
    float dissolve=smoothstep(-.18,.24,life-.43*(1.-plume)-.003*r);
    alpha*=life*dissolve*(1.-smoothstep(127.,160.,r));
    COLOR=vec4(col,clamp(alpha,0.,1.));
}
