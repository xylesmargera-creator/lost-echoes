shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

// Local stage coordinates, in units of Lyra's posed height.
uniform vec2 stage_size;
uniform vec2 feet;
uniform float height;
uniform float elapsed;
uniform float switch_on = 0.22;
uniform float fade = 1.0;

// A fast shutter, a brief hot lamp, then steady illumination.
float ignition(float age) {
    return smoothstep(0.0,0.085,age) * (1.0 + 0.29*(1.0-smoothstep(0.085,0.24,age)));
}

// A narrow shaft above the proscenium opens into a foreshortened pool.
// Both parts follow the same moving mark on the stage.
float spot(vec2 p, float rig, float mark, float top, float radius, float t) {
    float depth = clamp((p.y-top)/(-top),0.0,1.0);
    float axis = mix(rig,mark,depth);
    float half_width = mix(0.038,radius,depth);
    float u = (p.x-axis)/half_width;
    float edge = 1.0-smoothstep(0.78,1.08,abs(u));
    float haze = exp(-1.22*u*u);
    float rays = 0.96 + 0.047*sin(12.0*u+1.6*t) + 0.028*sin(21.0*u-t);
    float shaft = (0.25*edge*rays + 0.24*haze) * mix(1.0,0.42,depth);
    float foot = (p.x-mark)/radius;
    float r = length(vec2(foot, p.y/(radius*0.16)));
    float pool = 0.29*(1.0-smoothstep(0.80,1.08,r)) + 0.32*exp(-1.55*r*r);
    float spill = 0.14*exp(-0.74*foot*foot - 12.0*p.y*p.y);
    return shaft*(1.0-smoothstep(-0.13,0.012,p.y)) + pool + spill;
}

void fragment() {
    vec2 p = (UV*stage_size-feet)/height;
    float t = elapsed;
    float top = -feet.y/height - 0.33;
    float left_rig = -1.54;
    float right_rig = min(1.36,(stage_size.x-feet.x)/height-0.06);
    // Stagger the switches. Sweep across one another, then find the mark.
    float settle = smoothstep(0.94,1.91,t);
    float white_x = mix(-1.26,0.48,smoothstep(0.25,1.03,t));
    float teal_x = mix(0.93,-0.52,smoothstep(0.42,1.16,t));
    white_x = mix(white_x, -0.07+0.12*sin(4.5*t),settle);
    teal_x = mix(teal_x, 0.08+0.14*cos(4.9*t),settle);
    float white = ignition(t-switch_on) * spot(p,left_rig,white_x,top,0.43,t);
    float teal = ignition(t-switch_on-0.17) * spot(p,right_rig,teal_x,top,0.47,t+1.6);
    float dim = 0.36*smoothstep(0.0,0.41,t);
    // Keep the surrounding stage in deep violet. Only the light is additive.
    vec3 glow = white*vec3(0.95,0.98,1.0) + teal*vec3(0.012,1.0,0.86);
    COLOR = vec4(glow + dim*vec3(0.018,0.006,0.048), dim) * fade;
}
