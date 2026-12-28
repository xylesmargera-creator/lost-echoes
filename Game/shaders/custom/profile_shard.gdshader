shader_type canvas_item;
render_mode unshaded;
uniform float clock=0.;
uniform float wake=0.;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
    vec4 tex=texture(TEXTURE,UV);
    float s=UV.x+.65*UV.y;
    float glint=exp(-pow(abs((s-.14-1.6*fract(.29*clock))/.083),2.));
    float inner=exp(-pow(abs((s-.75)/.185),2.));
    tex.rgb+=vec3(.28,.29,.35)*glint+vec3(.20,.112,.12)*inner*wake;
    COLOR=tex*tint;
}
