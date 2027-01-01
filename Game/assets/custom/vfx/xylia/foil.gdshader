shader_type canvas_item;
render_mode unshaded;
uniform float roll=0.;
uniform float active=0.;
uniform float gleam=-1.;
uniform float yes=0.;
uniform float miss=0.;
uniform bool front=false;
uniform float fade=1.;
uniform float kept=0.;
void vertex(){
    VERTEX.y+=(UV.y-.5)*(UV.x-.5)*68.*roll;
}
void fragment(){
    vec2 p=UV;
    vec4 base=texture(TEXTURE,p);
    float band=(p.x*.78+p.y*.40)-gleam;
    float rim=exp(-abs(band)*14.)+.35*exp(-abs(band+.115)*45.);
    float soft=exp(-abs(band)*4.5);
    float border=min(min(p.x,1.-p.x),min(p.y,1.-p.y)*1.4);
    vec2 side=abs(p-.5)*vec2(1.,1.4);
    vec2 d=side-vec2(.416,.594);
    float line=length(max(d,vec2(0.0)))+min(max(d.x,d.y),0.);
    vec3 gold=mix(vec3(.84,.37,.09),vec3(1.,.91,.54),.5+.5*sin(p.y*18.-p.x*6.));
    vec3 light=mix(vec3(1.,.79,.48),vec3(.99,.31,.59),miss);
    float filigree=1.-smoothstep(.004,.012,abs(line-.028));
    filigree+=.7*(1.-smoothstep(.001,.006,abs(line-.012)));
    vec3 c=base.rgb;
    if(!front){
        c=mix(c*vec3(.81,.8,.93),base.rgb,active);
        c+=vec3(.035,.02,.08)*smoothstep(.16,.45,border);
    }
    c*=1.-.40*abs(roll)*smoothstep(.02,1.,roll>0.?p.x:1.-p.x);
    c=mix(c,gold,clamp(filigree*(active+yes+kept),0.,1.));
    c+=rim*vec3(.48,.43,.41)+soft*vec3(.13,.16,.21);
    c+=vec3(.095,.064,.016)*yes;
    c+=light*min(1.,active+yes)*.32*(1.-smoothstep(.074,.21,border));
    c=mix(c,vec3(.99,.31,.53),miss*(.20+.65*(1.-smoothstep(.075,.21,border))));
    COLOR=vec4(c,COLOR.a*fade);
}