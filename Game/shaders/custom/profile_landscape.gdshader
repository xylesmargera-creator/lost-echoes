shader_type canvas_item;
render_mode unshaded;

// A window onto one of the Echoes, well clear of the row's text.
uniform float focus=0.;
uniform float center_y=.4;
uniform float span=.38;
uniform float brightness=.55;
varying vec4 inherited;
void vertex() { inherited=COLOR; }
void fragment() {
    vec2 p=UV;
    vec2 uv=vec2(.5)+(p-.5)*vec2(.89,span);
    uv.y+=center_y-.5;

    uv.x+=.035-.062*focus;
    uv.y+=.019*focus;
    float veil=smoothstep(.03,.46,p.x)*(1.-smoothstep(.72,.97,p.x));
    veil*=smoothstep(.0,.11,p.y)*(1.-smoothstep(.88,1.,p.y));
    vec4 tex=texture(TEXTURE,uv);
    float grey=dot(tex.rgb,vec3(.2126,.7152,.0722));
    vec3 rgb=mix(vec3(grey)*vec3(.79,.81,1.),tex.rgb,.76+.24*focus);
    COLOR=inherited*vec4(rgb,tex.a*veil*min(.98,brightness+focus*.25));
}
