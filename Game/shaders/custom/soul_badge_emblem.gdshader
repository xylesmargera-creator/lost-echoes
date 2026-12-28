shader_type canvas_item;
render_mode unshaded;
uniform bool winged;
uniform float born;
uniform float wings;
uniform float sheen;
uniform float heat;
void fragment(){
    vec2 uv=UV;
    vec4 c=texture(TEXTURE,uv);
    float y=uv.y;
    float x=abs(uv.x-.5);
    float mask=1.;
    if (winged){
        // Keep the cameo intact while feather tips light from the inner roots out.
        float edge=.13+.154*exp(-pow(abs(y-.46)*4.,2.))-.061*smoothstep(.57,.74,y);
        float extent=x-edge;
        float spread=clamp(wings*1.25-abs(y-.5)*.49,0.,1.);
        float feather=smoothstep(-.02,.022,extent);
        float cut=extent-(spread*.56-.065);
        mask=1.-smoothstep(-.034,.04,cut);
        c.rgb=mix(c.rgb,vec3(1.,.79,.96),.82*feather*(1.-spread));
        c.rgb+=vec3(.71,.55,.42)*exp(-abs(cut)*18.)*(1.-spread);
    }
    float plane=uv.x+.48*uv.y;
    float strip=exp(-abs(plane-sheen)*14.)+.17*exp(-abs(plane-sheen+.14)*44.);
    c.rgb+=strip*vec3(.65,.67,.59);
    c.rgb=mix(c.rgb,vec3(1.,.99,.92),heat);
    c.a*=born*mask;
    COLOR=c;
}
