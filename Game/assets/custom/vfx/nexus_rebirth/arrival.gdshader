shader_type canvas_item;
render_mode unshaded;
uniform float time;
uniform float opening;
uniform float span;
uniform float release;
uniform float recoil;
uniform float fire;
uniform float wake;
float g(float a){return exp(-a*a);}
float sat(float v){return clamp(v,0.,1.);}
float rand2(vec2 uv) {
    vec3 p=fract(vec3(uv.xyx)*vec3(.1031,.1030,.0973));
    p+=dot(p,p.yzx+33.33);
    return fract((p.x+p.y)*p.z);
}
float noise(vec2 p){
    vec2 i=floor(p); vec2 w=fract(p);w=w*w*(3.-2.*w);
    return mix(mix(rand2(i),rand2(i+vec2(1.,0.)),w.x),mix(rand2(i+vec2(0.,1.)),rand2(i+1.),w.x),w.y);
}
vec2 rotate_at(vec2 p,float angle){
    vec2 v=vec2(cos(angle),sin(angle));
    return vec2(p.x*v.x-p.y*v.y,p.x*v.y+p.y*v.x);
}
// A cell contains one star. Its footprint is measured in screen pixels so
// the dense, distant layer stays visible at the map zoom without strobing.
vec3 cluster(vec2 p,float freq,float density,float size,float speed){
    vec2 uv=p*freq;
    vec2 cell=floor(uv);
    float id=rand2(cell);
    vec2 delta=fract(uv)-(.16+.68*vec2(rand2(cell+63.2),rand2(cell-14.28)));
    vec2 dist=delta/max(fwidth(uv),vec2(.0001));
    float intensity=rand2(cell-157.24);
    float radius=size*(.35+.79*intensity);
    float d=length(dist)/max(.21,radius);
    float star=g(d)+.21*g(d*.32)+.054*g(d*.15);
    if(intensity>.80 && size>1.3){
        vec2 ray=abs(dist)/radius;
        star+=.9*(g(ray.x*.16)*g(ray.y*3.)+g(ray.x*3.)*g(ray.y*.21));
    }
    float light=(.77+.23*sin(time*speed+id*57.))*(.32+.81*intensity);
    vec3 pearl=mix(vec3(.50,.37,.99),vec3(1.,.72,1.),rand2(cell+5.1));
    return pearl*star*light*step(id,density);
}

// Local negative time is pre-ignition, then split from the center, then
// pull the torn sides apart. The stars beyond are independent of this motion.
void fragment(){
    vec2 p=UV*2.-1.;
    float bend=(noise(vec2(8.7*p.x,.14))-.5)*.136;
    bend+=(noise(vec2(28.1*p.x,1.56))-.5)*.060;
    bend+=(noise(vec2(94.*p.x,4.8))-.5)*.018;
    bend*=smoothstep(.0,.17,abs(p.x));
    float angle=atan(p.y,p.x+.00001);
    float r=length(p);
    float warp=noise(p*13.+time*.19)*.66+noise(p*44.-time*.23)*.34;
    float along=abs(p.x)+abs(p.y-bend)*.17;
    float travel=abs(p.x)+.31*abs(p.y-bend)+.051*(warp-.5);
    float here=1.-smoothstep(span-.084,span+.036,travel);
    float flanks=1.-smoothstep(.0,.58,length(p*vec2(.72,1.)));
    float throat=opening*(.32+.68*(1.-smoothstep(span-.68,span,travel)));
    float dilation=.008+throat*(.78+.04*sin(time*4.2)+.18*recoil+.13*flanks);
    float y=(p.y-bend*(1.-.91*throat))/dilation;
    vec2 lip=vec2(p.x,y);
    vec2 src=lip*.5+.5;
    float bounds=1.-smoothstep(.9,1.,abs(lip.y));
    vec4 torn=texture(TEXTURE,clamp(src,.0001,.9999));
    float fissure=torn.a*bounds;
    float blue_light=g((travel-span+.044)*20.);
    float hair=abs(p.y-bend);
    float seed=(g(hair*186.)+.45*g(hair*43.))*here*(1.-smoothstep(.0,.17,throat));
    vec3 pearl=vec3(.75,.83,1.);
    vec3 azure=vec3(.23,.41,1.);
    vec3 mauve=vec3(.78,.32,1.);
    float hot=pow(sat(torn.b*1.1),2.);
    float contour=g((travel-span+.063)*28.);
    float lightning=.57+.46*cos(14.*angle+5.*time+17.*warp);
    vec3 color=torn.rgb*vec3(1.05,1.05,1.2);
    color+=hot*(azure*.34+mauve*.22+pearl*(.08+contour*1.5+fire*.93+recoil*.34+lightning*.35));
    float dist=length(lip*vec2(1.,.98));
    // The projected tunnel contains the original painted spiral, spiraling outwards.
    vec2 q=p*vec2(.97,1.09);
    float depth=length(q);
    float spin=time*-.65-1.6*release;
    float twist=spin*(1.12-.33*smoothstep(.04,.81,depth))+.3*sin(depth*8.-time*2.);
    vec2 tunnel=rotate_at(q,twist)*(.88+.21*exp(-depth*4.)-.12*release);
    float cloud=noise(tunnel*17.)*.46+noise(tunnel*54.)*.34+noise(tunnel*113.)*.2;
    vec3 original=texture(TEXTURE,tunnel*.5+vec2(.494,.505)).rgb;
    vec3 gas=vec3(.012,.006,.062)+original*vec3(1.26,1.54,1.86);
    float bright=smoothstep(.056,.41,original.b);
    gas+=azure*bright*cloud*.41;
    float field=.92-.33*release;
    gas+=(cluster(rotate_at(q,spin*.14)*field,49.,.86,.75,2.4)*.69
        +cluster(rotate_at(q,spin*.31)*field,27.,.38,1.15,3.8)*.87
        +cluster(tunnel,13.,.32,1.8,4.2))*(.64+.65*bright);
    gas+=azure*g(5.2*depth)*.45*(.34+.38*fire);
    float entry=1.-smoothstep(.393,.601,dist);
    float shine=smoothstep(.55,.88,torn.b);
    color=mix(color,gas,entry*(1.-shine));
    color+=vec3(.15,.43,1.)*fire*(.11+g(3.92*depth)*.41);
    color+=vec3(.63,.56,1.)*(recoil*.21+fire*.56)*g(4.5*depth);
    float rips=smoothstep(.012,.20,throat);
    float a=here*max(fissure,entry)*(.68+.32*rips);
    float spark=here*blue_light*(g(hair*21.)+.68*g(hair*64.));
    float halo=g(hair*19.)*here*(1.-rips)*.38;
    color+=seed*pearl*1.88+spark*azure*1.2+halo*mauve;
    color+=pearl*contour*hot*here;
    a=max(a,sat(halo+seed+spark));
    COLOR=vec4(color,sat(a*wake));
}

