shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform sampler2D nexus : filter_linear_mipmap;
uniform float t;
uniform float glow;
uniform float force;
uniform float catch_angle;
varying vec3 pos;
void vertex(){pos=NORMAL;}
void fragment(){
    vec3 n=normalize(pos);
    vec2 p=n.xy*vec2(1.,-1.);
    float r=length(p);
    vec4 art=texture(nexus,p*.48+.5);
    float a=atan(p.y,p.x+.00001);
    vec3 inner=vec3(.046,.018,.082)+vec3(.28,.11,.48)*pow(r,2.)*(.92+.08*cos(a*3.+t*4.));
    vec3 c=mix(inner,art.rgb,art.a);
    float edge=smoothstep(.876,1.,r);
    float ray=pow(max(0.,cos(a*3.5-t*3.35+sin(a*5.+t))),8.);
    float angle=1.-cos(a-catch_angle);
    float liquid=.37+.63*ray+force*.31+1.2*glow;
    c+=vec3(.44,.07,.87)*edge*liquid;
    c+=vec3(.94,.58,.98)*smoothstep(.975,.992,r)*(.6+.65*liquid);
    c+=vec3(.42,.093,.82)*exp(-angle*7.)*pow(r,3.)*force;
    c+=vec3(.51,.21,.76)*glow*(.17+.85*r*r);
    // The approved Compatibility palette is in display space. Forward+
    // applies its own output transform, so convert the finished color once.
    vec3 srgb = max(c,vec3(0.));
    ALBEDO = OUTPUT_IS_SRGB ? srgb : mix(srgb / 12.92, pow((srgb + .055) / 1.055, vec3(2.4)), step(vec3(.04045), srgb));
}
