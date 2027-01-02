shader_type canvas_item;
render_mode unshaded;
uniform float age=0.0;
varying vec4 tint;
void vertex(){tint=COLOR;}
float hash21(vec2 a) {
    vec3 p=fract(vec3(a.xyx)*vec3(.1031,.1030,.0973));
    p+=dot(p,p.yzx+33.33);
    return fract((p.x+p.y)*p.z);
}
float noise2(vec2 a){
    vec2 i=floor(a),f=fract(a);
    f=f*f*(3.-2.*f);
    return mix(mix(hash21(i),hash21(i+vec2(1.,0.)),f.x),mix(hash21(i+vec2(0.,1.)),hash21(i+vec2(1.)),f.x),f.y);
}
void fragment(){
    vec4 s=texture(TEXTURE,UV)*tint;
    vec2 q=(UV-vec2(.452,.4))*vec2(1.5,1.);
    float wave=noise2(UV*vec2(17.,8.)+vec2(0.,age*.85))*0.10+noise2(UV*vec2(86.,50.))*.10;
    float cell=hash21(floor(UV*vec2(178.,126.)))*.07;
    float spread=length(q*vec2(1.,.85))+wave+cell;
    float edge=(1.03-smoothstep(.03,2.10,age)*1.12)-spread;
    float rim=1.-smoothstep(.0,.115,abs(edge));
    float glow=1.-smoothstep(.06,.27,abs(edge));
    vec3 color=mix(s.rgb*vec3(1.,.99,1.),vec3(1.,.44,.04),glow*.52);
    color=mix(color,vec3(1.,.982,.76),rim);
    color+=vec3(.75,.49,.11)*(glow+smoothstep(.9,1.73,age)*.44);
    COLOR=vec4(color,s.a*smoothstep(-.012,.03,edge));
}
