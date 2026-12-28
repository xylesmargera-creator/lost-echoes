shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture,filter_linear,repeat_disable;
uniform vec2 anchor;
uniform float pitch;
uniform float phase;
uniform float hit;
uniform bool is_death;
void fragment(){
    vec2 uv=SCREEN_UV;
    vec2 d=(uv-anchor)*vec2(1.7778,1.);
    float r=length(d);
    float shock=exp(-pow(abs((r-phase*3.0)*9.),2.))*exp(-max(phase,0.)*4.)*step(0.,phase);
    vec2 st=(uv-anchor)/(1.+.037*shock)+anchor;
    vec3 c=texture(scene,st).rgb;
    float edge=pow(clamp(length(uv-.5)*1.36,0.,1.),2.);
    c=mix(c,vec3(dot(c,vec3(.26,.64,.10))),pitch*.81);
    c*=1.-edge*pitch*.72;
    c+=vec3(.91,.935,.96)*(shock*.064+exp(-abs(phase)*21.)*exp(-r*5.7)*(is_death?(phase<0.?0.:.21):.46));
    if(hit>=0.&&hit<.06)c+=vec3(.88,.9,.91)*exp(-r*3.)*exp(-hit*41.)*.13;
    COLOR=vec4(c,1.);
}
