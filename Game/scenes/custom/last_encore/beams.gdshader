shader_type canvas_item;
render_mode unshaded, blend_add;
uniform vec4 lamp0;
uniform vec4 lamp1;
uniform vec4 lamp2;
uniform vec4 lamp3;
uniform float pulse;
uniform float phase;
uniform float variation;

vec3 spotlight(vec2 coord, vec4 lamp, vec3 tint) {
    float angle = lamp.w;
    vec2 pivot = lamp.xy;
    vec2 axis = vec2(sin(angle), -cos(angle));
    vec2 diff = (coord - (pivot + .363 * lamp.z * axis)) * 392.0/lamp.z;
    float y = dot(diff, axis);
    float x = dot(diff, vec2(-axis.y, axis.x));
    float cone = x / (86.0 + .205 * max(y,0.0));
    float falloff = exp(-max(y,0.)*.0017) * smoothstep(-8.,12.,y);
    float bars = .08*sin(cone*16.+phase) + .05*sin(cone*33.-phase*.5);
    float shaft = (1.-smoothstep(.72,1.05,abs(cone)))*(.48+bars);
    shaft += .24*exp(-cone*cone*4.) + .18*exp(-cone*cone*.36);
    float lens = exp(-pow(abs(y)/22.,2.)-pow(abs(x)/86.,4.));
    float glow = exp(-dot(diff,diff)/17000.);
    return tint*(falloff*shaft+.4*glow) + (vec3(.75)+tint)*lens;
}
void fragment() {
    vec2 pos = UV * vec2(1920.,1080.);
    vec3 a = mix(vec3(.23,.48,1.),vec3(.73,.18,1.),variation);
    vec3 b = mix(vec3(1.,.09,.61),vec3(.45,.22,1.),variation);
    vec3 light = spotlight(pos,lamp0,a) + spotlight(pos,lamp1,b)
               + .80 * (spotlight(pos,lamp2,b) + spotlight(pos,lamp3,a));
    COLOR = vec4(light*(.78+.22*pulse),1.);
}
