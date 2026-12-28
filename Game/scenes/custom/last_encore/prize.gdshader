shader_type canvas_item;
render_mode unshaded, blend_add;

uniform vec4 glow : source_color = vec4(1.0,0.64,0.29,1.0);
uniform float age = 0.0;
uniform float impact = 0.55;

float spot(vec2 p, float side, float drift) {
    float x = side*mix(.68+drift,.0,p.y/.56);
    float w = .032+.205*p.y;
    float d = (p.x-x)/w;
    return exp(-d*d*1.6) * (1.-smoothstep(.2,.65,p.y));
}

void fragment() {
    vec2 p = vec2((UV.x-.5)*1.77778, UV.y);
    float hit = age-impact;
    float flash = exp(-65.*hit*hit);
    float drift = .24*(1.-smoothstep(0.,impact,age)) + .032*sin(age*1.74);
    float key = spot(p,1.,drift)+spot(p,-1.,drift);
    float halo = length(p-vec2(0.,.42));
    float wash = exp(-halo*halo*19.);
    float floor_spot = length((p-vec2(0.,.62))*vec2(1.6,18.));
    float base = exp(-floor_spot*floor_spot*6.);
    vec3 ink = mix(glow.rgb,vec3(1.),.18+.33*flash);
    float power = key*.13 + wash*(.135+.35*flash) + base*(.28+.3*flash);
    COLOR = vec4(ink,power*smoothstep(.0,.32,age)*COLOR.a);
}
