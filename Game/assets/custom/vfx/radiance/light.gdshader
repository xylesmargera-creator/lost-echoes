shader_type canvas_item;
render_mode unshaded,blend_premul_alpha;
uniform int kind;
uniform vec2 muzzle;
uniform vec2 goal;
uniform vec4 canvas_area;
uniform float impact_age;
uniform vec2 extent;
uniform float time;
uniform float at;
uniform float fade;
uniform float seconds;
uniform float floor_y;
const vec3 GOLD=vec3(1.,.51,.06);
const vec3 LEMON=vec3(1.,.88,.32);
const vec3 SKY=vec3(.045,.76,1.);
const vec3 INDIGO=vec3(.18,.19,1.);
const vec3 RUBY=vec3(1.,.033,.055);
const vec3 FIRE=vec3(1.,.2,.035);
const vec3 PAPER=vec3(1.,.99,.91);
float sat(float x){return clamp(x,0.,1.);}
float ramp(float a,float b,float x){return smoothstep(0.,1.,(x-a)/(b-a));}
float peak(float d,float w){return exp(-abs(d)/w);}
float thin(float d,float w){return 1.-smoothstep(w,w+1.85,abs(d));}
float bell(float x){return exp(-x*x);}
float star(vec2 v,float w){
    return peak(v.x,1.8)*peak(v.y,w)+peak(v.y,1.3)*peak(v.x,w*1.52)+.62*peak(length(v),w*.22);
}
float polar(vec2 v){return atan(v.y,v.x+.0001);}
float spike(float a,float n,float sharp){return pow(max(0.,.5+.5*cos(a*n)),sharp);}
float mark(vec2 v,float r,float rot,float n){
    float angle=polar(v)+rot;
    float ds=length(v)-r;
    float c=cos(n*angle);
    float rim=thin(ds,1.4)*(.54+.46*step(-.4,c));
    rim+=thin(ds+7.,.3)*.65;
    rim+=ramp(.81,1.,c)*thin(ds+4.,6.);
    rim+=spike(angle,n*4.,6.)*thin(ds-5.,3.)*.8;
    return rim;
}
float spiral(vec2 p,float r,float rot,float rays){
    float t=length(p)/max(1.,r);
    return ramp(.06,.68,t)*ramp(1.05,.48,t)*spike(polar(p)+rot+1.45*t,rays,6.);
}

vec4 solar(vec2 p){
    vec2 h=p-goal;
    float x=abs(h.x), y=-h.y;
    float ch=ramp(-.50,.02,time);
    float off=ramp(-.34,.08,fade);
    float contact=ramp(-.03,.026,at);
    float strike=exp(-impact_age*17.);
    float surge=peak(at,.1);
    float intensity=ch*off;
    float dim=(.397*intensity+.13*ch*ramp(.36,.1,abs(at)))*(.8+.35*sat(distance(p,vec2(998.,415.))/910.));
    vec3 col=vec3(.045,.018,.062)*dim;
    // Ground halo, etched arcs and six points that illuminate with each hit.
    vec2 ground=h*vec2(1.,4.);
    float a=polar(ground),d=length(ground);
    float rad=190.+33.*sin(PI*ch)+strike*10.+24.*contact;
    vec2 eclipse=h+vec2(0.,187.);
    float haloRad=191.+strike*21.;
    float haloDist=length(eclipse);
    float haloAngle=polar(eclipse);
    float solarCross=spike(haloAngle,4.,136.)*peak(haloDist-haloRad,81.);
    float petals=spike(haloAngle-seconds*.21,24.,47.)*peak(haloDist-haloRad,23.);
    col+=contact*off*(GOLD*(.79*mark(eclipse,haloRad,seconds*.21,12.)+1.3*solarCross+petals+.47*peak(haloDist-haloRad,18.))+LEMON*(solarCross+.47*thin(haloDist-haloRad-10.,1.4)));
    float sigil=mark(ground,rad,-seconds*.56,12.)+mark(ground,rad*.76,seconds*.64,6.)*.65;
    float rays=spike(a-seconds*.52,6.,25.)*ramp(rad-97.,rad,d)*ramp(rad+55.,rad,d);
    col+=ch*off*.72*(GOLD*(.94*sigil+1.5*rays+peak(d-rad,26.)*.67)+LEMON*(.51*sigil+peak(d,158.)*.57));
    float pre=ramp(-.18,.0,time)*ramp(.29,.03,time);
    col+=LEMON*pre*thin(h.x,1.)*ramp(-8.,5.,y);
    float front=(goal.y-canvas_area.y)*(1.-ramp(-.025,.55,time));
    float wind_tip=sin(h.x*.11+time*16.)*15.;
    float pass=ramp(front-65.+x*.89+wind_tip,front+65.+x*.89+wind_tip,y)*ramp(-.075,.03,time);
    float widen=ramp(-.04,.18,fade);
    float wind=sin(y*.036+time*17.)+sin(y*.095+time*36.)*.51;
    float waist=(51.+5.*wind+19.*strike+19.*surge+max(y,0.)*.052)*widen;
    float edge=x-waist;
    float veil=ramp(34.,-31.,edge);
    float high=ramp(0.,114.,y);
    float stripes=.5+.5*sin(h.x*.51+wind*.43+sin(h.x*.17-1.6*time)*3.);
    float tracer=0.;
    for(int j=0;j<3;j++){
        float f=float(j);
        float b=y*.0115+time*5.2+f*TAU/3.;
        float line=h.x-(waist+33.+12.*wind)*cos(b);
        tracer+=(thin(line,1.45)*1.5+peak(line,8.)*.68)*(.58+.42*sin(b));
    }
    float ripple=peak(mod(y+at*1920.+190.,380.)-190.,35.);
    float alpha=dim;
    float body=sat(.97*veil+.22*peak(edge,40.))*pass;
    float mask=1.-.56*ramp(345.,163.,y)*ramp(136.,30.,x);
    alpha=mix(alpha,1.,body*mask*off);
    col+=pass*off*.68*(GOLD*(.61*peak(edge,34.)+.52*peak(x,157.)+.91*tracer+veil*(.45+.38*stripes))+
             LEMON*(.48*tracer+thin(edge,2.)+veil*(.27+ripple))+
             PAPER*(.91*bell(x/max(6.,waist*.42))+.36*stripes*veil))*mask;
    // Moving speartip, and separate radiant seal in the sky.
    vec2 tip=vec2(h.x,y-front);
    col+=ramp(0.,.11,time)*ramp(.66,.53,time)*LEMON*(1.9*star(tip,90.)+peak(length(tip),48.));
    // Reserve room above the sky seal for the actual combat portrait and HP bar.
    float seal_y=canvas_area.y+.216*canvas_area.w;
    vec2 sun=(p-vec2(goal.x,seal_y))*vec2(1.,2.96);
    float gate=mark(sun,187.*ch+6.,seconds*.62,8.)+mark(sun,172.*ch+6.,-seconds*.5,12.);
    col+=off*ch*(LEMON*gate+GOLD*(peak(length(sun)-183.,18.)+spike(polar(sun),8.,35.)*peak(length(sun)-182.,52.)));
    float shock=impact_age;
    float wave=peak(d-84.-1040.*shock,9.)*strike;
    float plume=0.;
    for(int i=0;i<4;i++){
        float j=float(i);
        float r=.19+.13*j;
        float z=y-r*x+.00069*x*x-14.*sin(x*.018-at*7.+j);
        plume+=peak(z,3.8+j*1.6)*ramp(330.-j*42.,25.,x)*high;
    }
    col+=contact*off*.59*(GOLD*(1.75*plume+1.18*wave+peak(d,232.)*(1.23+surge))+
                  LEMON*(.83*plume+1.3*star(h,112.)+wave)+PAPER*(.66+strike*.75)*peak(h.y,6.)*peak(h.x,224.));
    col+=ch*GOLD*off*(1.+strike)*peak(y+13.,23.)*bell((x-40.)/268.)*.55;
    col+=surge*vec3(.21,.14,.054);
    return vec4(col,sat(alpha));
}
vec4 glass(vec2 p){
    vec2 dir=normalize(goal-muzzle);
    vec2 dv=p-muzzle;
    float u=dot(dv,dir);
    float v=dot(dv,vec2(-dir.y,dir.x));
    float x=abs(v);
    float len=distance(muzzle,goal);
    float up=ramp(-.89,-.01,time);
    float release=ramp(-.08,.14,time);
    float off=ramp(-.2,.04,fade);
    float pre=up*(1.-release);
    float hit=exp(-impact_age*17.);
    float head=extent.y;
    float tail=extent.x;
    float on=ramp(-.01,.035,time)*ramp(tail-20.,tail+4.,u)*ramp(head+20.,head-13.,u);
    float atten=ramp(-.1,.08,fade);
    float alpha=(.27*up+.13*release)*off;
    vec3 col=vec3(.025,.027,.093)*alpha;
    float phi=polar(dv),r=length(dv);
    float shell=up*mix(66.,101.,release)+hit*7.;
    float iris=mark(dv,shell,seconds*1.8,6.)+.58*mark(dv,shell*.74,-seconds*1.2,12.);
    float ice=spike(phi+time*1.45,6.,63.)*peak(r-shell,28.);
    col+=up*off*(INDIGO*(peak(r,104.)+.82*iris)+SKY*(.84*iris+peak(r-shell,16.)+.85*peak(r,68.))+PAPER*(ice+.86*bell(r/(13.+up*23.))+.4*star(dv,53.)));
    col+=pre*SKY*spiral(dv,214.-90.*up,seconds*2.,6.)*1.4;
    float distort=sin(u*.039-time*18.)*2.+sin(u*.097-time*34.)*1.6;
    float w=(21.+hit*8.+distort+13.*exp(-max(0.,u)/136.))*atten;
    float edge=x-w;
    float rail=peak(edge,4.)+peak(edge-11.,2.3)*.51;
    float wrap=u*.018-time*11.;
    float stream=0.;
    for(int i=0;i<2;i++){
        float theta=wrap+float(i)*PI;
        float helix=v-(w+19.)*sin(theta);
        stream+=peak(helix,3.2)*(.61+.39*cos(theta));
    }
    float pulse=peak(mod(u-time*2460.,238.)-115.,32.);
    float core=bell(v/(w*.42+1.));
    float field=ramp(13.,-2.,edge);
    float fan=bell((u-len)/199.)*.14;
    alpha=mix(alpha,1.,on*field*.95);
    col+=on*.81*(INDIGO*(.52*peak(edge,47.)+rail*.56+field*.48)+
             SKY*(.66*field+.31*peak(edge,23.)+stream*.85+rail*.67+.57*pulse*field)+
             PAPER*(core+rail*.22+stream*.51)+vec3(.66,.16,.97)*peak(v+w+9.,5.));
    float along=mod(u-time*1030.,315.)-157.5;
    float run=abs(along);
    float cut=abs(v)*.91+run*.57;
    float shard=ramp(93.,89.,cut)*ramp(30.,48.,abs(v));
    float face=step(0.,along*v);
    col+=on*(mix(INDIGO,SKY,face)*shard*.42+(INDIGO*.86+SKY*.83)*thin(cut-90.,1.5)*ramp(40.,70.,x)+shard*thin(along,1.3)*vec3(.69,.84,1.));
    vec2 tip=vec2(u-head,v);
    col+=ramp(.0,.08,time)*(SKY*1.7*peak(length(tip),44.)+PAPER*star(tip,54.));
    vec2 g=p-goal;
    float land=ramp(-.016,.03,at)*ramp(-.02,.16,fade);
    float age=impact_age;
    float shock=peak(length(g*vec2(.94,.78))-31.-age*620.,3.)*hit;
    col+=land*(INDIGO*(.67*peak(length(g),91.)+shock)+SKY*(.7+hit)*peak(length(g),55.)+PAPER*(shock+(.52+.55*hit)*star(g,71.)));
    col+=land*SKY*peak(p.y-floor_y,18.)*bell((p.x-goal.x+188.)/260.)*(.44+hit*.3);
    return vec4(col,alpha);
}
vec4 railgun(vec2 p){
    vec2 m=p-muzzle;
    float u=-m.x,v=m.y,x=abs(v),r=length(m);
    float ch=ramp(-2.,-.05,time);
    float squeeze=ramp(-.68,.0,time);
    float pre=ch*ramp(.083,-.03,time);
    // Never leak a partial shot when a slow frame prolongs the charge.
    float fire=step(0.,time)*ramp(-.032,.014,time)*ramp(-.11,.12,fade);
    float det=step(0.,time)*peak(time,.105);
    float hit=peak(impact_age,.082);
    float dim=(.33*ch+.28*squeeze)*ramp(-.27,.09,fade);
    float alpha=dim*.73;
    vec3 col=vec3(.027,.004,.03)*dim;
    float rr=125.-70.*squeeze;
    vec2 oval=m*vec2(1.72,1.);
    float drum=mark(oval,rr,time*(2.1+ch*1.3),8.);
    drum+=mark(oval,rr+21.,-time*1.8,4.)*.52;
    col+=pre*(RUBY*(.91*drum+peak(length(oval)-rr,22.)+1.85*peak(r,60.))+
                FIRE*spiral(oval,215.,time*3.,4.)+PAPER*(bell(r/(8.+ch*13.))+.36*star(m,47.)));
    float lock=thin(v,1.)*step(0.,u)*(.55+.45*squeeze);
    float scan=thin(x-62.*(1.-squeeze),.85)*ramp(0.,.45,squeeze)*step(0.,u)*step(.25,fract((u+seconds*162.)/43.));
    vec2 aim=p-goal;
    float sight=thin(length(aim)-106.+squeeze*44.,1.38)*step(.33,cos(polar(aim)*4.+.55));
    sight+=thin(min(abs(aim.x),abs(aim.y)),1.6)*thin(length(aim)-100.+squeeze*44.,18.);
    col+=pre*RUBY*(lock+scan+.94*sight+peak(v,6.)*.44*step(0.,u));
    float w=(36.+45.*det+9.*hit+3.*sin(u*.088-time*47.))*ramp(-.045,.14,fade);
    float dist=x-w;
    float bar=fire*ramp(-8.,5.,u);
    float field=bar*ramp(13.,-6.,dist);
    float hz=mod(u-2650.*time+v*.45,122.);
    float vent=ramp(16.,32.,hz)*ramp(103.,86.,hz);
    alpha=mix(alpha,1.,field);
    col+=RUBY*bar*(.97*peak(dist,19.)+peak(dist,68.)*.24+thin(dist-22.,1.9)*vent+.71*thin(x-w*.67-7.,2.));
    col+=field*(RUBY*.97+FIRE*.67+PAPER*(ramp(w*.79,w*.27,x)+.36*peak(v,8.)));
    col+=bar*FIRE*(peak(dist-10.,3.8)*vent+thin(dist-30.,1.)*step(.81,fract((u-time*3440.)/183.)));
    float shock=0.;
    for(int j=0;j<4;j++){
        float age=time-float(j)*.098;
        vec2 s=vec2((u-age*1940.)*4.15,v);
        float len=length(s);
        shock+=step(0.,age)*ramp(.61,.01,age)*peak(len-71.-age*207.,6.);
    }
    col+=fire*(RUBY*shock*1.85+PAPER*shock*.79);
    float plume=thin(x-56.-.5*u,2.)*peak(u,175.)*step(0.,u);
    col+=fire*plume*(RUBY+FIRE*.63);
    vec2 ventlight=p-vec2(muzzle.x+224.,muzzle.y);
    float cycleSpeed=mod(-m.x+time*520.,77.);
    col+=ramp(-2.,-.8,time)*ramp(.42,.0,time)*ramp(0.,-50.,u)*ramp(-315.,-199.,u)*peak(x,22.)*peak(cycleSpeed-40.,9.)*FIRE;
    float flatten=length(m*vec2(1.14,.72));
    col+=fire*(RUBY*1.32*peak(flatten,96.)+FIRE*peak(flatten,52.)+.89*PAPER*star(m,106.));
    col+=(det+.52*fire)*(FIRE*peak(x,7.)*peak(u,404.)+PAPER*peak(u,2.)*peak(x,163.));
    col+=hit*(FIRE*peak(length(aim),115.)+PAPER*star(aim,130.));
    col+=RUBY*(.51*fire+.13*pre+det*.5)*peak(p.y-floor_y,24.)*ramp(-6.,126.,u);
    col+=vec3(.18,.044,.024)*det;
    return vec4(col,alpha);
}
void fragment(){
    vec2 p=canvas_area.xy+UV*canvas_area.zw;
    if(seconds<.5 || fade<-.35){COLOR=vec4(0.);}
    else if(kind==0){COLOR=solar(p);}
    else if(kind==1){COLOR=glass(p);}
    else{COLOR=railgun(p);}
}
