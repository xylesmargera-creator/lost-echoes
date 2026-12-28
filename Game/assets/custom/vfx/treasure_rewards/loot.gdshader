shader_type canvas_item;
render_mode unshaded;
uniform vec4 tint:source_color;
uniform vec2 area;
uniform float sweep;
uniform float born;
uniform float flare;
varying vec2 v;
void vertex(){v=VERTEX/area+.5;}
void fragment(){
    vec4 art=texture(TEXTURE,UV);
    float k=(v.x+.44*v.y)/1.44;
    float d=abs(k-sweep);
    float streak=(1.-smoothstep(.025,.109,d))*.44+.21*(1.-smoothstep(.0,.017,d));
    vec3 col=art.rgb+mix(tint.rgb,vec3(1.),.68)*streak*(.21+art.rgb);
    col=mix(col,vec3(.66)+tint.rgb*.47,flare);
    COLOR=vec4(col,art.a*born);
}
