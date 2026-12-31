shader_type canvas_item;
render_mode unshaded;
uniform float age;
uniform bool near_side;

const vec3 INK=vec3(.014,.002,.025);
const vec3 RUBY=vec3(.61,.002,.036);
const vec3 RED=vec3(1.,.017,.055);
const vec3 HOT=vec3(1.,.48,.24);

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

// Each orbit is split at the plane of the fighter. Its far half and
// the central well stay behind her while the near half crosses her suit.
vec4 orbit(vec2 p,float i,float t){
    float u=clamp((t-.072*i)/.73,0.,1.);
    float k=1.-u*u*(2.-u);
    float r=11.+k*(96.+21.*i);
    float y=mix(-39.,100.-58.*i,k);
    float slope=.23*cos(2.42*i+u*3.1);
    vec2 q=vec2(p.x,p.y-y-p.x*slope);
    float side=smoothstep(-1.3,1.3,q.y);
    q.y*=3.55;
    float a=atan(q.y,q.x+.001);
    float sweep=2.*a-u*8.-i*4.9;
    float d=(length(q)-r+1.3*sin(6.*a+u*6.+i))/
             max(1.,length(vec2(cos(a),3.55*sin(a))));
    float strength=smoothstep(.0,.21,u)*(1.-smoothstep(.72,1.,u));
    strength*=near_side ? side : 1.-side;
    float arc=smoothstep(-.76,.46,sin(sweep)+.25*sin(5.*a-i));
    float lobe=fall(d,2.1)*(.36+.64*arc);
    float edge=fall(d+1.05,1.00)*arc;
    float shade=fall(d-2.2,3.8);
    float light=fall(d,7.7);
    vec3 col=mix(INK,RUBY,.31*light);
    col=mix(col,RED,clamp(1.7*lobe+.41*light-.7*shade,0.,1.));
    col=mix(col,HOT,.84*edge);
    float opacity=clamp(.65*light+shade+2.*lobe,0.,1.);
    return vec4(col,opacity*strength*(.20+.80*arc));
}

void fragment(){
    vec2 p=(UV-.5)*400.;
    float t=age;
    float phase=smoothstep(.0,.15,t)*(1.-smoothstep(.49,.94,t));
    vec3 rgb=vec3(0.);
    float alpha=0.;
    if(!near_side){
        // Stretched eddies flow up from the floor. The field contracts
        // towards the same point as the returning motes.
        float pull=smoothstep(.27,.92,t);
        vec2 st=p*vec2(.078,.017)+vec2(.0,t*4.9);
        float w=flow_noise(st+vec2(13.,.37));
        float n=flow_noise(st*.51+w*.61);
        float curl=flow_noise(st*2.7+n*1.6);
        float edge=(1.-pull*.57)*(86.+34.*n-.0025*p.y*p.y);
        float x=abs(p.x+sin(p.y*.058+t*9.)*5.2);
        float d=x-edge+(n-.5)*60.+(w-.5)*24.+(curl-.5)*9.;
        float top=smoothstep(-176.,-62.,p.y+83.*(n-.5)-pull*80.);
        float foot=1.-smoothstep(127.,168.,p.y+pull*121.);
        float haze=fall(d,31.);
        float well=(1.-smoothstep(-18.,13.,d))*(.78+.22*n);
        float flare=fall(d,5.6)*(.35+1.1*w);
        float filament=fall(d+16.-9.*w,1.7)*smoothstep(.36,.8,n);
        float rim=fall(d-11.+3.*curl,1.1)*smoothstep(.39,.7,w);
        float thread=fall(d+9.+24.*w-12.*curl,1.)*smoothstep(.17,.61,w);
        float thread2=fall(d+31.+18.*curl,1.)*smoothstep(.47,.68,n);
        rgb=mix(INK,RUBY,clamp(.78*haze+.23*n-.37*well,0.,1.));
        rgb=mix(rgb,RED,clamp(flare+.9*filament+.63*rim,0.,1.));
        rgb+=HOT*max(0.,flare-.71)*.81+RED*(1.12*thread+.82*thread2);
        alpha=clamp(.94*well+.65*haze+flare+.82*rim+thread*.75,0.,1.)*top*foot;
        float g=length(vec2(p.x,(p.y-152.)*5.));
        float floor_ring=fall(g-(1.-pull)*111.,6.)*(1.-pull);
        float g_low=fall(g,83.)*(1.-pull);
        rgb=mix(rgb,RED,min(1.,.65*g_low+.83*floor_ring));
        alpha=max(alpha,min(1.,g_low*1.73+floor_ring));
        alpha*=phase;
    }
    for(int j=0;j<3;j++){
        vec4 band=orbit(p,float(j),t);
        float combined=band.a+alpha*(1.-band.a);
        rgb=mix(rgb,band.rgb,band.a/max(.0001,combined));
        alpha=combined;
    }
    if(near_side){
        vec2 d=p+vec2(0.,38.);
        float r=length(d);
        float beat=exp(-pow(abs(t-.65)*8.6,2.));
        float spark=fall(r,18.)+.83*fall(length(d*vec2(.45,3.3)),13.);
        float lift=beat*min(1.,spark);
        float a=lift+alpha*(1.-lift);
        rgb=mix(rgb,mix(RED,HOT,smoothstep(.6,1.62,spark)),lift/max(.0001,a));
        alpha=a;
    }
    float crop=(1.-smoothstep(160.,192.,abs(p.x)))*(1.-smoothstep(159.,171.,p.y));
    COLOR=vec4(rgb,alpha*crop);
}
