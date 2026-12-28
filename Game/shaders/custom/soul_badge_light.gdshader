shader_type canvas_item;
render_mode unshaded;
uniform bool ascend;
uniform float t;
float hash(float n){return fract(sin(n)*3241.813);}
float noise(float v){
    float i=floor(v);
    return mix(hash(i),hash(i+1.),smoothstep(0.,1.,fract(v)));
}
float sq(float a){return a*a;}
float bell(float a){return exp(-a*a);}
void fragment(){
    vec2 p=UV*vec2(1920.,1080.)-vec2(960.,432.);
    float r=length(p);
    float h=t-(ascend?1.65:1.5);
    float a=atan(p.y,p.x+.001);
    float roll=ascend?1.:0.;
    float halo=smoothstep(-.144,.014,h);
    float charge=ascend?smoothstep(.03,.94,t):smoothstep(.42,1.34,t);
    float hit=halo*exp(-max(0.,h)*4.6);
    float peak=bell((h-.042)*11.);
    float pulse=ascend?(bell((t-.305)*11.)+bell((t-.90)*10.)):0.;
    vec3 gold=vec3(1.,.52,.083);
    vec3 blue=vec3(.02,.71,.85);
    vec3 amethyst=vec3(.49,.12,1.);
    vec3 tint=ascend?mix(amethyst,vec3(.99,.48,.96),.29+.23*sin(a*4.+t)):mix(gold,blue,smoothstep(-.45,.45,cos(a)));
    vec3 backdrop=mix(vec3(.016,.03,.095),vec3(.03,.014,.083),roll);
    float settle=halo*(.48+.034*sin(h*3.1));
    float opacity=clamp(.24+.43*smoothstep(.0,.56,t)+charge*.145+.147*bell(r/526.)-.08*halo+.068*smoothstep(730.,1050.,r),.0,.994);
    vec3 l=vec3(0.);
    // Contrasting, slowly rotating bundles of rays refract through the crest.
    float s=a*13.+.46*sin(2.*a+h*.69)+.33*h;
    float br=noise(6.*s+.73)*noise(1.75*s+7.);
    float ray=pow(max(0.,sin(s+.25*cos(a*7.+t*.9))),10.)*.27+br*.45+.19*pow(noise(a*68.-t*.52),7.);
    float fan=(1.-smoothstep(180.,910.+130.*sin(s*.59),r))*(1.-smoothstep(150.,392.,p.y));
    l+=tint*fan*(.079+ray)*(.25*charge+hit*2.35+settle*.85+.52*pulse);
    l+=(tint*.95+vec3(.06,.03,.026))*bell(r/264.)*(settle+hit+.29*charge+.44*pulse);
    // Expanding pressure fronts. The follow-through of the second award has a second wave.
    for(int i=0;i<2;i++){
        float f=h-float(i)*.59;
        if(f>=0. && f<1.38 && (ascend || i==0)){
            float pr=1.-exp(-f*2.77);
            float radius=(ascend?880.:676.)*pr*(i==0?1.:.77);
            float q=length(p*vec2(1.,i==0?1.06:1.47))-radius;
            float age=pow(1.-pr,1.21);
            float d=1.6+7.*pr;
            float layer=.26+.74*noise(4.*s+t);
            l+=mix(tint,vec3(1.,.98,.93),.49)*age*layer*(1.17*bell(q/d)+.75*bell(q/30.)+.37*bell((q+23.)/2.6));
        }
    }
    if(ascend){
        float open=smoothstep(.95,1.61,t);
        float beam=open*(1.-smoothstep(.06,.62,h));
        float w=4.+11.*open+74.*peak+90.*hit;
        l+=(amethyst*.83+vec3(.28,.11,.14))*beam*(bell(p.x/(w*2.64))*.61+bell(p.x/w)*.66);
        l+=vec3(.94,.82,1.)*beam*bell(p.x/(w*.27));
        float shafts=pow(noise(p.x*.011+sin(t*.72+p.y*.001)),4.);
        l+=mix(gold,amethyst,.49)*bell(p.x/500.)*(.09+shafts*.28)*(1.-smoothstep(-230.,400.,p.y))*(settle+hit+beam*.41);
    }
    // A very short centre flash, with quiet corners for the meeting scene.
    l+=vec3(1.,.87,.56)*peak*(1.14*bell(r/302.)+.30*bell(r/590.));
    l+=(vec3(1.,.87,.53)*bell(p.y/(3.+peak*5.))+.55*tint*bell(p.y/32.))*bell(p.x/854.)*(hit*1.3+.12*settle);
    float band=bell((p.y-323.)/144.)*bell(p.x/430.)*smoothstep(.2,.82,h);
    l*=1.-.91*band;
    opacity=mix(opacity,.984,band);
    opacity=mix(opacity,1.,smoothstep(.38,.94,max(l.r,max(l.g,l.b))));
    COLOR=vec4((backdrop+l)*min(1.,charge+.52),opacity);
}
