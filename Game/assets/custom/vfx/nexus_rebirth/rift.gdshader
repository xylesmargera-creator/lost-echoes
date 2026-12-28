shader_type canvas_item;
render_mode unshaded;
uniform float time;
uniform float spread;
uniform float drain;
uniform float spin;
uniform float strike;
uniform float rush;
uniform float flash;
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
void fragment(){
    vec2 p=(UV-.5)*vec2(2.,1.92);
    float r=length(p);
    float a=atan(p.y,p.x+.00001);
    vec4 torn=texture(TEXTURE,UV);
    float raw=noise(p*19.)*.72+noise(p*44.)*.28;
    float wave=.11*sin(8.*a+.27*time+raw)+.07*sin(13.*a+raw*3.);
    float outside=r+.09*raw+wave;
    float along=outside-(1.4*spread-.1);
    float mask=1.-smoothstep(-.072,.081,along);
    float chew=1.-smoothstep(.27,.79,r);
    float black=1.-smoothstep(.02,.16,r);
    float open=mask*smoothstep(.03,.24,spread);
    vec3 color=torn.rgb*(.96+.124*sin(7.*a-4.1*time)+.12*raw);
    float highlight=max(torn.r,torn.b);
    float spark=pow(sat(.47+.53*cos(12.*a+4.*time+2.*sin(4.*r+time*2.))),5.);
    color+=vec3(.56,.19,.99)*spark*pow(highlight,2.)*(.44+strike*2.);
    color+=vec3(.85,.55,1.)*pow(highlight,3.)*strike;
    float new_edge=g(along*29.);
    color+=vec3(.83,.23,1.)*new_edge*(.52+highlight);
    // The existing painting provides the actual spiral and cloud detail.
    // Inside the lips the nearer arms turn faster. Keep the rim in place.
    vec2 q=(UV-vec2(.494,.505))*vec2(2.,2.05);
    float dist=length(q);
    float w=1.-smoothstep(.44,1.08,dist);
    float spin_up=smoothstep(2.4,4.87,time);
    float rotation=spin*.83+.72*spin_up;
    float curl=1.-smoothstep(.05,.70,dist);
    float shear=(rotation*(.72+.30*curl)+.18*curl*rush)*w;
    vec2 galaxy=rotate_at(q,shear);
    // Keep samples away from the lightning on the painted lip.
    float compress=.86+.033*sin(.9*time)+.2*curl*spin_up;
    galaxy*=compress;
    vec2 coord=galaxy/vec2(2.,2.05)+vec2(.494,.505);
    vec3 filaments=texture(TEXTURE,coord).rgb;
    float arm=smoothstep(.062,.36,filaments.b);
    vec2 parallax=rotate_at(q,rotation*.24);
    vec2 sweep=rotate_at(q,rotation*.60+.10*curl*rush);
    float dust=noise(galaxy*38.)*.54+noise(galaxy*86.)*.31+noise(galaxy*219.)*.15;
    vec3 bg=vec3(.009,.002,.025);
    vec3 nebula=filaments*vec3(1.47,1.24,1.54)+bg;
    nebula+=vec3(.16,.047,.29)*arm*pow(dust,2.)*(.65+rush);
    nebula+=vec3(.64,.22,.85)*pow(arm*dust,3.);
    vec3 flecks=cluster(parallax,54.,.70,.69,3.8)*.49;
    flecks+=cluster(sweep,28.,.34,1.06,5.2)*.86;
    flecks+=cluster(galaxy,16.,.28,1.75,3.9)*1.05;
    nebula+=flecks*(.69+.66*arm);
    float horizon=.086+.010*rush;
    float aperture=1.-smoothstep(horizon*.31,horizon*1.32,dist);
    float filament=g((dist-horizon)*93.);
    vec3 rim=vec3(.63,.21,1.)*filament*pow(sat(.25+filaments.b+.27*noise(galaxy*34.)),2.);
    nebula+=rim*(.56+.42*rush)+vec3(.11,.025,.27)*g((dist-.117)*19.)*(.25+arm+noise(galaxy*21.)*.45);
    nebula=mix(nebula,bg*.39,aperture);
    // The original broken edges and small satellite remain visible as the
    // spiral turns. A distant violet crescent floats across the far lane.
    float aperture_weight=1.-smoothstep(.455,.602,dist);
    float bright_edge=smoothstep(.47,.91,torn.b)*smoothstep(.45,.55,dist);
    float painted_world=1.-smoothstep(.018,.021,length((UV-vec2(.7458,.412))*vec2(1.5,1.)));
    float fill=sat(.32+drain*.82)*aperture_weight*(1.-max(bright_edge,painted_world));
    color=mix(color,nebula,fill);
    vec2 near_planet=vec2(-.343,.157);
    vec2 local=(rotate_at(q,rotation*.32-.4)-near_planet)/.029;
    float orb=length(local);
    float crescent=1.-smoothstep(.96,1.04,orb);
    float rimlight=g((orb-.98)*10.);
    float brightness=sat(dot(local,vec2(.69,-.74)));
    vec3 world=vec3(.021,.006,.057)+vec3(.40,.155,.75)*brightness*pow(sat(orb),4.);
    world+=vec3(.71,.32,1.)*g((orb-.91)*12.)*brightness;
    color=mix(color,world,crescent);
    color+=vec3(.54,.31,1.)*(rimlight*.52+.32*g((orb-1.)*2.7))*(.52+brightness);
    color+=vec3(.91,.67,1.)*(g(p.y*50.)*g(p.x*2.45)+g(r*3.5))*flash;
    float alpha=max(torn.a,chew)*open;
    COLOR=vec4(color,alpha);
}
