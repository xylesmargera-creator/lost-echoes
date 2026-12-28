shader_type canvas_item;
render_mode unshaded, blend_add;

uniform float age;
uniform float charge_time;
uniform vec2 canvas;

void vertex() {
    // Pad the sprite around its existing anchor. The enlarged silhouettes
    // are free to extend beyond the crown, hand and boots.
    VERTEX += (UV - .5) * .68 * canvas;
    UV = .5 + (UV - .5) * 1.68;
}

void fragment() {
    vec3 shine = vec3(0.);
    vec2 center = vec2(.465,.515);
    float t = age/max(charge_time,.001);
    for (int i=0; i<3; i++) {
        float p = clamp((t-float(i)*.27)/.57,0.,1.);
        float eased = 1.-(1.-p)*(1.-p);
        vec2 q = center + (UV-center+vec2(0.,.042)*eased)/(1.+eased*.47);
        float inside = step(0.,min(min(q.x,q.y),min(1.-q.x,1.-q.y)));
        float a = texture(TEXTURE,q).a;
        float diffuse = textureLod(TEXTURE,q,4.7).a;
        float edge = max(0.,a-diffuse);
        vec3 hue = i==1 ? vec3(.96,1.,1.) : vec3(.025,1.,.86);
        shine += hue*(.46*a + 1.4*edge + .17*diffuse)*inside*sin(3.14159*p)*(1.-p);
    }
    // A pinprick of light gathers just above the raised fingertip.
    vec2 v = (UV-vec2(.781,.008))*vec2(1.,1.5);
    float gate = smoothstep(0.,.14,t)*(1.-smoothstep(.77,1.,t));
    v *= 1. + .24*cos(12.566*t);
    float flare = exp(-35.*length(v)) + exp(-13.*abs(v.x)-295.*abs(v.y))
        + exp(-295.*abs(v.x)-11.*abs(v.y));
    shine += vec3(.62,1.,.98)*flare*gate;
    COLOR = vec4(shine*(1.-smoothstep(.86,1.,t)),1.);
}
