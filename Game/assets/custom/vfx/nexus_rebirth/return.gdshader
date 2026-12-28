shader_type spatial;
render_mode unshaded,shadows_disabled,fog_disabled;
uniform sampler2D nexus:filter_linear_mipmap;
uniform float time;
uniform float flare;
uniform float charge;
varying vec3 local;
void vertex(){local=NORMAL;}
float beam(float v){return exp(-v*v);}
void fragment(){
    vec3 n=normalize(local);
    vec3 eye=normalize(NORMAL);
    vec2 p=n.xy*vec2(1.,-1.);
    vec4 art=texture(nexus,p*.48+.5);
    float edge=pow(1.-clamp(eye.z,0.,1.),1.8);
    float flicker=.5+.5*cos(atan(eye.y,eye.x+.0001)*5.+time*3.);
    vec3 color=mix(vec3(.051,.025,.113)+vec3(.18,.12,.43)*pow(length(p),2.),art.rgb,art.a);
    vec3 pearl=vec3(.77,.85,1.);
    vec3 dusk=vec3(.34,.18,1.);
    vec3 sky=vec3(.18,.55,1.);
    float sweep=dot(eye,normalize(vec3(.48,.91,.32)));
    float band=1.62-2.95*smoothstep(1.95,2.95,time);
    float fillet=beam((sweep-band)*84.)+.4*beam((sweep-band-.037)*160.);
    color+=charge*(sky*beam((sweep-band)*13.)*.27+pearl*fillet*.92);
    color+=dusk*edge*(.66+charge*1.43+flicker*.71);
    color+=pearl*pow(edge,3.)*(1.18+.65*charge+flare);
    color+=charge*sky*(.18+flicker*1.11)*edge;
    color+=flare*(.09+1.66*edge)*pearl;
    float glint=dot(eye,normalize(vec3(-.69,.75,.34)));
    color+=sky*pow(max(0.,glint),17.)*charge*.26+pearl*pow(max(0.,glint),180.)*.64;
    // The approved Compatibility palette is in display space. Forward+
    // applies its own output transform, so convert the finished color once.
    vec3 srgb = max(color,vec3(0.));
    ALBEDO = OUTPUT_IS_SRGB ? srgb : mix(srgb / 12.92, pow((srgb + .055) / 1.055, vec3(2.4)), step(vec3(.04045), srgb));
}

