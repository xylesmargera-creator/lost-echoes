shader_type canvas_item;
render_mode unshaded;
uniform sampler2D plate:filter_linear,repeat_disable;
uniform float time;
uniform float angel_x=304.;
uniform bool foreground;
uniform bool has_body;
uniform sampler2D body_pose:filter_linear_mipmap,repeat_disable;
uniform vec3 body_u;
uniform vec3 body_v;
const vec2 FRAME=vec2(1920.,1080.);
varying vec2 pic;
varying vec4 tint;
varying vec4 detail;
float rnd(float x){return fract(sin(44.78*x+.819)*7991.341);}
float pulse(float x){return exp(-x*x);}
vec3 chroma(float a){
    return mix(vec3(.046,.26,1.),vec3(.57,.118,1.),smoothstep(.39,.65,a));
}
void vertex(){
    vec4 entry=INSTANCE_CUSTOM;
    float seed=float(INSTANCE_ID)*.01991;
    float a=rnd(seed+.47), b=rnd(seed+3.1), c=rnd(seed+9.34), q=rnd(seed+24.14);
    float v=rnd(seed+42.);
    vec2 p=entry.xy;
    vec2 size=abs(entry.zw);
    // A half-pixel centre would be rounded above x=1024 on half-float
    // vertex attributes. Send the integer origin and recover centres here.
    if(!foreground && entry.w>0.)p+=.5*size;
    vec2 unit=UV-.5;
    float rot=0.;
    vec2 drift=vec2(0.);
    vec3 blue=chroma(v);
    vec3 cold=mix(blue,vec3(.7,.9,1.),.46);
    vec3 ink=vec3(.002,.003,.012)+(.01+.092*q*q)*mix(blue,vec3(.12,.11,.21),.6);
    float alpha=step(-5.,time);
    pic=(p+unit*size)/FRAME;
    detail=vec4(0.);
    if(!foreground){
        bool chip=entry.w<0.;
        float height=1.-p.y/1080.;
        float ripple=.095*sin(p.x*.008+p.y*.012)+.055*cos(p.x*.021-p.y*.01)+.047*sin(p.x*.047);
        float release=max(.058,.15+3.03*height+ripple+.143*(a-.5));
        float dt=time-release;
        float age=max(0.,dt);
        float u=age/(.84+.89*b+.25*q);
        float tear=pulse(dt*12.);
        float cast=sin(min(age*10.,3.141592));
        float speck=float(chip);
        float flow=sin(p.x*.006+p.y*.011+age*2.7)+.4*sin(p.x*.012-age*.91);
        drift=vec2((flow*72.+(q-.5)*182.)*age+sin(age*4.+b*21.)*age*42.,
            -(88.+c*157.+speck*90.)*age-(124.+b*95.)*age*age);
        drift+=vec2((b-.5)*23.,(v-.5)*12.)*cast;
        rot=(.07+.59*pow(a,2.))*(sin(3.21*age+v*5.)-sin(v*5.))*(1.+speck*.71);
        size*=vec2(1.-.33*smoothstep(0.,.28,dt),1.-.21*smoothstep(0.,.21,dt))*(1.-smoothstep(.44,1.,u));
        if(chip)size*=smoothstep(-.069,.021,dt);
        if(c>.673 && c<.865)ink=blue*(.63+.37*q)+vec3(.12*b*b);
        if(c>=.865)ink=vec3(.94,.96,1.)*(c>.954?.94:.29+.36*a);
        ink+=blue*tear*(.14+.53*speck)+cold*pulse((dt-.087)*15.)*step(.74,q)*.45;
        ink*=1.-smoothstep(.4,.96,u);
        detail=vec4(chip?0.:1.-smoothstep(.014,.27+.13*v,dt),tear,step(.67,q),b);
    }else{
        float kind=entry.w;
        float ride=clamp((time-2.95)/2.06,0.,1.);
        float travel=2590.*ride*ride*(2.42-1.42*ride);
        if(kind<.5){
            // Opaque strips form the last layer behind the smaller rising pieces.
            float lane=sin(p.x*.0091)+.52*cos(p.x*.021);
            float edge=p.y-1390.;
            p.y+=112.*lane+50.*(b-.5);
            p.y-=travel;
            p.x+=17.*sin(time*2.27+p.y*.003)+21.*(a-.5);
            size.y=134.+38.*c;
            rot=.083*(q-.5);
            ink*=.39+.61*c;
            ink+=blue*(.022+.102*pow(c,4.))*pulse(edge*.006)*pulse((time-3.85)*1.8);
        }else if(kind>4.5){
            float lane=sin(p.x*.0091)+.52*cos(p.x*.021);
            p.y=1390.+lane*112.-travel-54.+(p.y-.56)*316.;
            p.x+=sin(time*(3.45+a)+b*12.)*47.;
            p.y+=37.*cos(time*5.+v*24.);
            rot=.17*sin(5.*time+17.*a);
            size.y=size.x/(1.6+2.7*c);
            size*=smoothstep(3.,3.46,time);
            if(q>.68)ink+=blue*(.32+.61*b);
            if(q>.947)ink=mix(cold,vec3(.88,.9,.98),.59);
            if(q>.78 && a>.68)size=vec2(2.,size.x*1.35);
        }else{
            float dt=time-entry.y;
            float age=max(0.,dt);
            float nearplane=clamp((kind-1.)/3.,0.,1.);
            float u=age/((1.57-.53*nearplane)*(.81+.37*b));
            float step_y=(1180.+182.*q)*u*(.65+.54*u);
            float wide=entry.z;
            float ratio=1.26+2.14*a+.35*sin(b*14.);
            size=vec2(wide,wide/ratio);
            if(q>.89 && kind<3.5)size=size.yx;
            p.y=1092.+max(size.x*.46,size.y)+v*109.-step_y;
            p.x+=age*(93.*sin(p.x*.005)+(c-.5)*163.)+(sin(age*2.5+q*6.28)-sin(q*6.28))*(36.+b*84.);
            // Scatter to either side of Angel while the rear field is clearing.
            float dx=p.x-angel_x;
            p.x+=sign(dx)*smoothstep(0.,85.,abs(dx))*(1.-smoothstep(118.,258.,abs(dx)))*117.*(1.-smoothstep(3.25,3.83,time));
            rot=(1.-.67*nearplane)*(.11+.9*v*v)*(sin(age*(2.7+1.6*a)+b*9.)+.36*(q-.5));
            size*=smoothstep(.0,.093,dt)*(.81+.42*u);
            if(u>1.45)size=vec2(0.);
            float col=c*(1.-.33*step(3.5,kind));
            if(col>.694 && col<.864)ink=blue*(.61+.39*a)+vec3(.12*q*q);
            if(col>=.864)ink=vec3(.91,.934,1.)*(col>.946?.87+.13*b:.29+.39*abs(sin(age*3.+q*10.)));
            float surge=sin(time*4.74-p.x*.0057)+cos(time*2.7+p.x*.0184);
            ink*=mix(.48+.39*sin(2.42*age+q*7.)+.18*surge,1.,step(.82,a));
            ink=max(ink,vec3(.002,.003,.009));
            float spark=pulse((p.y-1390.+travel)*.0053);
            float accent=(.56+.44*sin(3.1*age+.07*p.x));
            ink+=blue*spark*(.069+.39*pow(v,5.));
            if(kind<2.5 && b>.7){
                size=vec2(1.3+2.3*c,(.31+1.09*a)*size.x);
                rot=.17*surge;
            }
            ink+=cold*accent*pulse((time-4.34)*6.)*.047;
        }
        float afterglow=pulse((time-4.29)*5.7);
        ink+=blue*afterglow*(.03+.067*q)*(.64+.36*sin(p.x*.029+17.*time));
        float extinct=smoothstep(4.58+.22*b+.24*(1.-p.y/1080.),5.12+.14*q+.22*(1.-p.y/1080.),time);
        ink*=1.-extinct;
    }
    tint=vec4(ink,alpha);
    float sn=sin(rot),cs=cos(rot);
    VERTEX=p+drift+mat2(vec2(cs,sn),vec2(-sn,cs))*(unit*size);
}
vec3 stopped(vec3 src){
    return dot(src,vec3(.2126,.7152,.0722))*vec3(.93,.95,1.);
}
vec3 transition(vec2 uv,vec3 src,float cue){
    float z=clamp((cue-.02)/1.108,0.,1.);
    float x=-.044+1.236*mix(z,z*z*(3.-2.*z),.19);
    float h=(uv.y-.548)*1.92;
    float left=x-.126*h*h+.005*sin(14.*h+z*15.)+.003*sin(24.*h-19.*z);
    float gap=left-uv.x;
    float shard=rnd(floor(uv.y*82.));
    float tooth=rnd(floor(uv.y*210.)+.216);
    float cut=gap+.022*(shard-.44)+.005*(tooth-.5);
    float hot=pulse(cut*14.5);
    float seam=pulse(cut*285.);
    float first=pulse((cue-.148)*13.);
    float ease=smoothstep(.02,.106,cue)*(1.-smoothstep(1.02,1.204,cue));
    float displacement=hot*(.008+.016*pow(shard,3.))+first*.0015;
    vec2 sample_at=uv+vec2(displacement,hot*h*.008);
    vec3 split=texture(plate,sample_at).rgb;
    split.r=texture(plate,sample_at+vec2(.46*displacement,0.)).r;
    split.b=texture(plate,sample_at-vec2(.65*displacement,0.)).b;
    vec3 scene=mix(split,stopped(split),smoothstep(-.012,.025,cut));
    vec3 blue=chroma(.5+.29*sin(uv.y*7.+14.*z)+.12*tooth);
    float back=pulse((cut-.034)*56.)*.43+pulse((cut-.065)*47.)*.18;
    float inner=pulse((cut-.009)*116.);
    float edge=pulse((gap+.006)*519.);
    float thin=pulse((gap-.034)*740.);
    float ring=pulse((gap-.099)*464.)*step(.43,shard);
    scene*=1.-ease*(.42*hot+.23*back+.096*first);
    scene+=ease*(blue*(.30*hot+.58*back+.43*inner)+vec3(.43,.62,1.)*edge
        +vec3(.58,.8,1.)*seam+blue*(thin*.68+ring*.64));
    scene+=vec3(.03,.065,.17)*first;
    return mix(scene,stopped(src),smoothstep(1.106,1.216,cue));
}
void fragment(){
    vec3 col=tint.rgb;
    if(!foreground && detail.x>0.){
        vec3 src=texture(plate,pic).rgb;
        float cue=time+4.75;
        vec3 base=stopped(src);
        if(cue<=.0)base=src;
        else if(cue<1.23)base=transition(pic,src,cue);
        float image_weight=detail.x;
        if(has_body && time>0. && (detail.y>.001 || detail.x<1.)){
            vec3 uv=vec3(pic,1.);
            vec2 mask=vec2(dot(body_u,uv),dot(body_v,uv));
            if(all(greaterThan(mask,vec2(0.))) && all(lessThan(mask,vec2(1.)))){
                float body_alpha=textureLod(body_pose,mask,1.).a;
                image_weight*=1.-smoothstep(.01,.8,body_alpha)*max(step(detail.x,.999),smoothstep(.06,.77,detail.y));
            }
        }
        col=mix(col,base,image_weight);
        vec2 dist=abs(UV-.5);
        float edge=smoothstep(.416,.495,max(dist.x,dist.y));
        col+=detail.y*(vec3(.09,.13,.43)+vec3(.56,.71,1.)*detail.z*(.25+.75*edge));
    }
    COLOR=vec4(col,tint.a);
}

