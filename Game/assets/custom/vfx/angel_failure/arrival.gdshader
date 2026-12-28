shader_type canvas_item;
render_mode unshaded;
uniform float cue;
float n(float x){return fract(sin(53.613*x+2.42)*8699.417);}
void fragment(){
    vec2 uv=UV;
    float band=n(floor(uv.y*44.));
    float tooth=n(floor(uv.y*101.)+144.);
    float delay=.102+.109*uv.x+.085*band+.024*tooth+.033*abs(uv.y-.45);
    float local=cue-delay;
    float split=1.-smoothstep(.0,.198,local);
    vec2 sample_at=uv+vec2(.124*split*split*(.25+band),0.);
    vec4 ink=textureLod(TEXTURE,sample_at,2.25);
    vec4 echo=textureLod(TEXTURE,uv-vec2(.052*split,0.),2.25);
    float f=smoothstep(-.032,.048,local);
    float g=exp(-pow(abs((local-.042)*14.),2.));
    vec3 blue=mix(vec3(.12,.27,1.),vec3(.62,.31,1.),tooth);
    vec3 lit=mix(blue,vec3(.78,.93,1.),.78*band+.19);
    vec3 c=mix(ink.rgb,lit,min(.98,g*1.25));
    float ghost=echo.a*split*(1.-ink.a)*.74;
    COLOR=vec4(mix(c,blue,ghost),max(ghost,ink.a)*f);
}
