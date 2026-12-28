shader_type canvas_item;
render_mode unshaded;
uniform vec2 anchor=vec2(.72,.20);
uniform int portrait=0;
uniform float z=0.155;
uniform float focus=0.;
uniform vec3 ink : source_color;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
    vec2 p=UV-.5;
    vec2 q=anchor;
    vec4 c;
    if(portrait==1){
        q+=p*vec2(z*1.11,z*1.7778)*(1.-.048*focus);
        vec2 st=abs(p*vec2(60.,54.));
        float e=max(max(st.x-29.4,st.y-26.55),(st.x+st.y-45.5)*.707);
        c=texture(TEXTURE,q);
        c.rgb=mix(c.rgb,ink,smoothstep(-1.6,-.7,e)*(.68+.25*focus));
        c.a*=1.-smoothstep(-.4,.4,e);
    }else{
        q.x=(UV.x-.738)*.874+anchor.x-.033*(1.-focus);
        q.y=anchor.y+p.y*.244+.017*(1.-focus);
        c=texture(TEXTURE,clamp(q,vec2(.001),vec2(.999)));
        c.a*=smoothstep(.0,.56,UV.x)*(1.-smoothstep(.86,1.,UV.x))*smoothstep(.0,.08,UV.y)*(1.-smoothstep(.83,1.,UV.y));
    }
    COLOR=c*tint;
}
