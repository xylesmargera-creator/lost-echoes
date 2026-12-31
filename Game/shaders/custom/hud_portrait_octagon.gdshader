shader_type canvas_item;
render_mode unshaded;
varying vec4 item_tint;
uniform vec2 region_origin=vec2(0.0);
uniform vec2 region_size=vec2(1.0);
uniform bool together=false;
uniform int motion_style=0;
uniform int frame_style=0;
uniform bool shayla=false;
void vertex(){item_tint=COLOR;}

// Eye coordinates use the untrimmed portraits. Draw the upper lid over the iris,
// keeping the same lower lid and the character's individual eye angle.
vec3 lid(vec3 paint,vec2 at,vec2 center,vec2 radius,float tilt,float closed,vec3 skin){
    vec2 p=at-center;
    p.y-=tilt*p.x;
    p/=radius;
    float arch=sqrt(max(0.,1.-p.x*p.x));
    float low=arch*.97;
    float line=mix(-arch,low-.14,closed);
    float cover=(1.-smoothstep(.97,1.08,abs(p.x)))*smoothstep(-arch-.30,-arch-.12,p.y);
    float shadow=1.-smoothstep(-1.03,-.05,p.y);
    paint=mix(paint,skin*(1.-shadow*.08),cover*(1.-smoothstep(line,line+.12,p.y))*smoothstep(.0,.13,closed));
    float lash=1.-smoothstep(.08,.22,abs(p.y-line)/(.6+.4*arch));
    return mix(paint,vec3(.16,.055,.12),lash*cover*smoothstep(.0,.18,closed));
}
float gleam(vec2 d){
    vec2 k=abs(d);
    return max(0.,1.-length(k)*9.-k.x*k.y*900.);
}
void fragment(){
    vec4 art=texture(TEXTURE,UV);
    vec2 local=(UV-region_origin)/region_size-vec2(.5);
    vec2 p=abs(local);
    float edge=max(max(p.x,p.y)-.5,(p.x+p.y-.72)*.7071);
    if(together){
        float t=TIME;
        float phase=mod(t,4.35);
        float blink=smoothstep(.92,1.01,phase)*(1.-smoothstep(1.065,1.20,phase));
        if(blink>0.){
            if(shayla){
                vec3 skin=vec3(.966,.713,.56);
                vec2 at=UV*vec2(640.,584.);
                art.rgb=lid(art.rgb,at,vec2(350.,267.),vec2(29.,22.),.39,blink,skin);
                art.rgb=lid(art.rgb,at,vec2(451.,293.),vec2(28.,19.),-.20,blink,skin);
            }else{
                vec3 skin=vec3(.997,.929,.885);
                vec2 at=UV*640.;
                art.rgb=lid(art.rgb,at,vec2(261.,298.),vec2(32.,24.),.05,blink,skin);
                art.rgb=lid(art.rgb,at,vec2(379.,283.),vec2(35.,26.),-.16,blink,skin);
            }
        }
        // Two lights trace the octagon and colour the sky behind the silhouette.
        vec2 dir=vec2(cos(t*1.52),sin(t*1.52));
        vec3 amber=vec3(1.,.51,.115),jade=vec3(.045,.97,.96);
        vec3 hue=mix(amber,jade,smoothstep(-.30,.30,dot(local,dir)));
        vec3 sky=vec3(.125,.034,.31)+hue*(.24+.13*sin(t*2.7+local.y*9.));
        art.rgb=mix(sky,art.rgb,art.a);
        art.a=1.;
        float halo=exp(edge*19.);
        vec2 outer=abs(dir);
        float r=.422/max(max(outer.x,outer.y),(outer.x+outer.y)*.695);
        vec2 star=dir*r;
        float glints=gleam(local-star)+gleam(local+star);
        float arc=pow(abs(dot(local/max(.001,length(local)),dir)),5.);
        art.rgb+=hue*halo*(.48+arc)+vec3(1.,.94,.83)*glints*1.65;
        art.rgb+=hue*arc*exp(-abs(edge+.041)*115.)*.91;
        art.rgb+=vec3(.89,.68,1.)*max(0.,1.-abs(local.y+local.x*.73+1.-mod(t*.82,3.8))*7.)*.14;
    }
    if(motion_style>0 && !together){
        float t=TIME;
        vec3 sky=vec3(.055,.032,.17);
        vec3 shine=vec3(0.);
        float rim=exp(min(0.,edge+.045)*18.);
        if(motion_style==1){
            float beat=mod(t,2.38);
            float pulse=exp(-abs(beat-.35)*15.)+.78*exp(-abs(beat-.65)*17.);
            vec3 rose=vec3(1.,.04,.24);
            sky+=rose*(.18+pulse*.5);
            shine+=rose*rim*(.17+.77*pulse);
            // Two little pools of light glow just over the shoulders.
            vec2 d=vec2(p.x-.365,local.y-.213);
            shine+=vec3(1.,.35,.49)*exp(-length(d)*15.)*(.25+1.4*pulse);
        }else if(motion_style==2){
            sky+=vec3(.14,.035,.28);
            for(int i=0;i<3;i++){
                float fi=float(i);
                float angle=t*1.12+fi*(2.094+.67*sin(t*.61))+.23*sin(t*1.65+fi);
                vec2 dir=vec2(cos(angle),sin(angle));
                float r=(.395+.012*fi)/max(max(abs(dir.x),abs(dir.y)),(abs(dir.x)+abs(dir.y))*.695);
                vec2 d=local-dir*r;
                vec3 tint=i==1 ? vec3(.24,.86,1.) : vec3(.74,.37,1.);
                shine+=tint*(exp(-length(d)*18.)*1.15+pow(max(0.,dot(local/max(.001,length(local)),dir)),20.)*rim*.4);
                shine+=vec3(1.,.95,1.)*(1.-smoothstep(.012,.029,length(d)));
                shine+=tint*gleam(d)*.8;
            }
        }else if(motion_style==4){
            float rip=local.y*5.+sin(local.x*8.+t)*.33+t*.85;
            float wave=pow(.5+.5*cos(rip*4.2+sin(t*.7+local.x*14.)),7.);
            sky+=vec3(.035,.46,.74)*(.84+.27*sin(rip))+vec3(.34,.9,1.)*wave*.65;
            shine+=vec3(.13,.74,1.)*rim*(.4+wave*.72);
        }else{
            for(int i=0;i<2;i++){
                float flip=i==0 ? 1. : -1.;
                float beam=abs(local.x*flip-.41+(.5-local.y)*(.43+.25*sin(2.23*t+flip)));
                float cone=1.-smoothstep(.025,.11+(.5-local.y)*.13,beam);
                vec3 light=i==0 ? vec3(1.,.08,.48) : vec3(.37,.21,1.);
                sky+=light*(.29+cone*.85);
                shine+=light*rim*(.15+.93*cone);
            }
        }
        art.rgb=mix(sky,art.rgb,art.a)+shine;
        art.a=1.;
    }
    // A second independent layer is confined to the octagonal surround.
    if(frame_style!=0){
        float a=atan(local.y,local.x+.00001);
        float bevel=clamp(1.-abs(edge+.034)*41.,0.,1.);
        float band=smoothstep(-.075,-.061,edge);
        float light=clamp(.65-local.y*.52-local.x*.27,0.,1.);
        vec3 metal=vec3(.27,.29,.48);
        if(frame_style==1){
            float cut=abs(local.x+local.y+.36);
            float red=max(1.-smoothstep(.06,.069,cut),1.-smoothstep(.015,.022,abs(cut-.116)));
            metal=mix(vec3(.44,.46,.72),vec3(1.,.035,.16),red);
            band=max(band,red*smoothstep(-.12,-.07,edge));
        }else if(frame_style==2){
            float block=step(.24,min(p.x,p.y));
            metal=mix(vec3(.23,.36,.72),vec3(.82,.93,1.),block);
            metal+=vec3(.53)*step(.97,cos(8.*a));
        }else if(frame_style==3){
            float ray=step(.76,cos(32.*a))*step(local.y,-.32);
            band=max(band,ray*smoothstep(-.135,-.061,edge));
            metal=mix(vec3(1.,.33,.03),vec3(1.,.94,.37),light);
            float sun=length(local-vec2(0.,-.47));
            band=max(band,1.-smoothstep(.084,.093,sun));
            metal+=vec3(1.,.73,.19)*(1.-smoothstep(.035,.093,sun));
        }else if(frame_style==4){
            float shard=fract(a*4.77+edge*6.);
            metal=mix(vec3(.25,.13,.8),vec3(.73,.65,1.),shard);
            metal+=vec3(.43,.88,1.)*step(.91,shard);
        }else{
            float cord=sin(a*14.0);
            float strand=abs(edge+.041+cord*.017);
            metal=mix(vec3(.97,.15,.55),vec3(1.,.75,.28),1.-smoothstep(.011,.016,strand));
            metal+=vec3(.34)*exp(-strand*175.);
        }
        metal=metal*(.56+.28*light+bevel*.46)+vec3(.48)*exp(-abs(edge+.014)*190.);
        art.rgb=mix(art.rgb,metal,band);
        art.a=max(art.a,band);
    }
    art.a*=1.0-smoothstep(-.006,.0,edge);
    COLOR=art*item_tint;
}
