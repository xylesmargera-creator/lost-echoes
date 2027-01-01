shader_type canvas_item;
render_mode unshaded;
uniform sampler2D arena : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 pupil;
uniform float phase;
// x controls a single light pulse, y scales the optical push by the shake setting.
uniform vec2 surge = vec2(0.0);

// Two-dimensional value noise. Sampling along the unit direction keeps the
// filaments continuous across the polar seam and the iris open at its center.
float seed(vec2 p) {
    vec3 n = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
    n += dot(n, n.yzx + 33.33);
    return fract((n.x + n.y) * n.z);
}
float noise2(vec2 x) {
    vec2 i = floor(x), f = fract(x);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(seed(i), seed(i+vec2(1.,0.)), f.x),
               mix(seed(i+vec2(0.,1.)), seed(i+1.), f.x), f.y);
}
float bell(float x) { return exp2(-x * x); }

void fragment() {
    float t = phase;
    vec2 aspect = vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.);
    // Reframe the whole arena around the player for one short impact.
    vec2 view_uv = mix(SCREEN_UV, vec2(.5,.52), .056 * surge.y);
    vec2 p = (view_uv - pupil) * aspect;
    float r = max(length(p), .0001);
    vec2 dir = p / r;
    vec2 cross_dir = vec2(-dir.y, dir.x);

    // Lids part at .28. Pool the light in the real painted iris first.
    float awaken = smoothstep(.01,.53,t);
    float inhale = awaken * (1. - smoothstep(.66,.84,t));
    float light = smoothstep(.26,.64,t) * (1. - smoothstep(.75,1.56,t));
    float dark = awaken * (1. - smoothstep(1.34,2.38,t));
    float flash = bell((t-.725)*10.5);
    float release = smoothstep(.66,.77,t) * (1. - smoothstep(1.72,2.1,t));
    float u = max(0., t-.689);
    // A pressure front refracted through the iris. It reaches the player as
    // the debuff lands, then breaks into a slow, colder wake at the edges.
    float radius = .045 + u*(.96 + .24*u);
    float warp = noise2(p*4. - dir*u*2.7 + vec2(0.,t*.38));
    float tuft = noise2(p*19. + warp*2.4 - dir*u*8.6);
    float vapor = noise2(p*49. + tuft*2.2 - dir*u*22.);
    float fold = .65*warp + .25*tuft + .10*vapor;
    float d = r - radius + (fold-.5) * min(.225, .43*r);
    float front = exp2(-abs(d)*135.) * release;
    float flare = bell((d+.006)*19.) * release;
    float trail = bell((d+.085)*7.4) * release;
    float echo = exp2(-abs(d+.096+.059*(tuft-.5))*67.) * release;

    // Comb fine strands inwards, then reverse their drift with the shock.
    vec2 comb = dir + cross_dir*(.06*warp + .02*tuft - .085*r + .026*t);
    float pull = r*4.6 + min(t,.7)*3. - u*5.2;
    float rays = noise2(comb*39. + pull);
    float silk = noise2(comb*148. + pull*2.);
    float fibers = pow(clamp(.51*rays+.49*silk,0.,1.),4.);
    float web = fibers * (1.1 + warp) + .11*tuft;
    float edge = smoothstep(.04,.64,r);
    float rim = smoothstep(.048,.12,r);
    float fall = 1. - smoothstep(.14,.94,r);
    float bend = .022*inhale*fall + .037*flare - .017*trail + .014*echo;
    vec2 uv = view_uv + (dir*bend + cross_dir*(fold-.5)*(.015*inhale+.047*trail))*rim/aspect;
    vec2 split = dir*(.004*flare + .0015*inhale + .003*trail)*rim/aspect;
    vec3 col = texture(arena,uv).rgb;
    col.r = texture(arena,uv+split).r;
    col.b = texture(arena,uv-split).b;

    // Eclipse the field from the outside in, leaving the central pupil black.
    float shade = dark * smoothstep(.06,.36,r) * (.54 + .25*edge);
    float lum = dot(col,vec3(.299,.587,.114));
    col = mix(col, vec3(.105,.041,.249)*lum + vec3(.009,.002,.025),shade);
    col *= 1. - .43*bell((d-.069)*13.)*release;
    vec3 blue = vec3(.17,.18,1.);
    vec3 violet = vec3(.57,.083,1.);
    vec3 orchid = vec3(1.,.24,.79);
    float lace = .5 + 2.15*web;
    col += mix(blue,orchid,tuft) * web * (inhale*.84*fall + trail*1.30 + flare) * rim;
    col += (blue*.26 + violet*.28) * trail * (.23+tuft*tuft);
    col += mix(violet,orchid,warp) * flare * (.25 + .58*tuft);
    col += vec3(.82,.66,1.) * (front*lace + .22*echo) * (.48+.87*vapor);

    // Light follows the slit and the edges of the original face. No second
    // eye sprite or full-screen whiteout is drawn over Luminaria.
    float slit = abs(p.x) + 2.55*p.y*p.y;
    float mask = smoothstep(.010,.022,slit);
    float bloom = bell(r*6.4);
    col += orchid * exp2(-abs(slit-.021)*104.) * (light+.55*flash) * bell(p.y*10.);
    col += mask * (violet+.49*orchid) * (light*.36 + flash*.56) * bloom * (.28+web);
    col += vec3(.98,.68,1.) * mask * flash * .84 * bell(p.y*120.) * bell(p.x*2.95);
    col += vec3(.43,.11,.73) * mask * flash * fall * (.13+web);
    // A soft violet exposure change rolls over the shadowed periphery.
    // Preserve the eye, the bright shock front and the true blacks.
    float border = smoothstep(.16, .83, length((SCREEN_UV-.5)*aspect));
    vec3 gleam = mix(vec3(.32,.23,.64), vec3(.63,.31,.98), border);
    col += surge.x * (.32 * col + gleam * (.11 + .23*border)) * (1. - clamp(col,0.,1.)) * rim;
    COLOR = vec4(col,1.);
}
