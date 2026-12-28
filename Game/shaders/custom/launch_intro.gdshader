shader_type canvas_item;
render_mode unshaded;

uniform sampler2D lost_echoes : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D studio_top : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D studio_spine : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D studio_base : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D studio_name : source_color, filter_linear_mipmap, repeat_disable;
uniform float elapsed = 0.0;
uniform vec3 lock_times;
uniform float handoff;

float hash(vec2 p) {
    vec3 n = fract(p.xyx * vec3(0.1031,0.1030,0.0973));
    n += dot(n,n.yzx + 33.33);
    return fract((n.x+n.y)*n.z);
}

float stars(vec2 p, float t, float count) {
    vec2 grid = (p+vec2(.004,-.009)*t)*count;
    vec2 cell = floor(grid);
    float h = hash(cell);
    vec2 point = fract(grid)-.16-.68*vec2(hash(cell+7.13),hash(cell+21.53));
    float size = (.010+.032*h);
    vec2 d = point/size;
    return smoothstep(.44,1.,h)*exp(-dot(d,d))*(.64+.36*sin(3.*t+128.*h));
}

float pulse(float distance_to_beat, float width) {
    float x = distance_to_beat/width;
    return exp(-x*x);
}

// Sweep two tapering tails around the vanishing point. Each point on the
// trail follows the orbit the head traced a fraction of a second earlier.
vec3 arc(vec2 p, float now, float phase, vec3 tint) {
    vec2 q = vec2(p.x,p.y*1.52);
    float angle = 6.3*now+phase;
    float back = mod(angle-atan(q.y,q.x+.00001)+TAU,TAU);
    float then = now-back/6.3;
    float r = .55*pow(max(0.,1.-then),1.25);
    float trail = smoothstep(-.4,.15,then)*(1.-smoothstep(.0,2.95,back));
    float d = abs(length(q)-r);
    float core = pulse(d,.0019+.0013*trail);
    float glow = pulse(d,.013)+.30*pulse(d,.046);
    vec2 head = .55*pow(max(0.,1.-now),1.25)*vec2(cos(angle),sin(angle));
    float h = length(q-head);
    return (tint*(glow*.63+core)+vec3(.78,.89,1.)*core)*trail
        + (tint*pulse(h,.036)+vec3(1.)*pulse(h,.009))*smoothstep(.0,.24,now);
}

vec3 flare(vec2 p, float radius) {
    vec2 q = abs(p)/radius;
    float core = exp(-7.*sqrt(q.x*q.y)-1.4*length(q));
    return vec3(1.35,1.35,1.6)*core + vec3(.36,.14,.95)*exp(-3.2*length(q))
        + vec3(.85,.65,1.)*exp(-q.y*42.-q.x*.62);
}

vec3 emblem(vec3 sky, vec2 p, float t) {
    float orbit = min(t/.69,1.);
    float burst = pulse(t-.69,.14);
    float leaving = smoothstep(1.88,2.29,t);
    float radius = length(p);
    vec3 violet = vec3(.46,.20,1.);
    if (t < 1.06) {
        sky += (arc(p,orbit,1.4,violet)+arc(p,orbit,1.4+PI,vec3(.24,.60,1.)))
                * (1.-smoothstep(.64,1.06,t));
    }
    float wake = smoothstep(.2,.8,t)*(1.-leaving);
    sky += violet*pulse(radius,.243)*(.31*wake+burst*.23);
    float wave = max(0.,t-.665);
    float rim = .42*(1.-exp(-4.2*wave));
    sky += violet*pulse(radius-rim,.004+.014*wave)*exp(-5.*wave)*smoothstep(.0,.08,wave);
    float scale = .344+.092*exp(-5.3*wave)-.018*leaving;
    vec2 uv = p/scale+vec2(.503,.483);
    vec4 mark = texture(lost_echoes,uv);
    float front = (.015+wave*.85)-radius;
    float reveal = smoothstep(-.06,.02,front)*smoothstep(.49,.69,t);
    float sweep = p.x+.34*p.y;
    float edge = sweep-mix(.31,-.34,leaving);
    float presence = reveal*smoothstep(-.07,.05,-edge);
    float shine = sweep-mix(-.35,.35,smoothstep(.89,1.73,t));
    vec3 face = mark.rgb*(1.+.45*pulse(shine,.042)+.17*pulse(shine+.072,.009));
    face += vec3(.48,.27,.87)*(pulse(front,.035)+pulse(edge,.022));
    sky = mix(sky, face, mark.a*presence);
    sky += flare(p,.125)*burst + flare(p,.034)*wake*(.34+.20*sin(8.*t));
    return sky;
}

float arrive(float t) {
    // Keep moving up to contact, with no overshoot through the adjoining edge.
    float x = clamp(t,0.,1.);
    return x*x*(2.45-1.45*x);
}

// Keep mip-filtered border texels from stretching outside their canvas.
vec4 decal(sampler2D art, vec2 uv) {
    vec4 texel = texture(art,uv);
    if (any(greaterThan(abs(uv-.5),vec2(.5)))) texel.a = 0.;
    return texel;
}

vec3 studio(vec3 sky, vec2 p, float t) {
    vec3 beat = vec3(t)-lock_times;
    float a = arrive(1.+beat.x/.35);
    float b = arrive(1.+beat.y/.35);
    float c = arrive(1.+beat.z/.35);
    vec2 center = vec2(0.,-.056);
    vec2 q = (p-center)/.265+.5;
    vec4 top_face = decal(studio_top,q-vec2(.49,-.80)*(1.-a));
    vec4 side = decal(studio_spine,q-vec2(-1.,0.)*(1.-b));
    vec4 foot = decal(studio_base,q-vec2(.49,.80)*(1.-c));
    top_face.rgb += vec3(.16)*pulse(beat.x,.048);
    side.rgb += vec3(.17,.22,.24)*pulse(beat.y,.048);
    foot.rgb += vec3(.12,.19,.28)*pulse(beat.z,.064);
    float lock = pulse(beat.z,.16);
    vec3 blue = vec3(.10,.51,1.);
    sky += blue*pulse(length(p-center),.185)*(.09*a+.12*lock);
    sky = mix(sky,top_face.rgb,top_face.a*smoothstep(.02,.85,a));
    sky = mix(sky,side.rgb,side.a*smoothstep(.02,.85,b));
    sky = mix(sky,foot.rgb,foot.a*smoothstep(.02,.85,c));
    float open = smoothstep(0.,.36,beat.z);
    vec2 name_uv = (p-vec2(0.,.132+.016*(1.-open)))/vec2(.493,.05003)+.5;
    vec4 label = decal(studio_name,name_uv);
    sky = mix(sky,label.rgb,label.a*open);
    float sheen = pulse(p.x+.4*p.y-(beat.z-.45)*.68,.041);
    sky += vec3(.31,.38,.55)*sheen*max(max(top_face.a,side.a),foot.a)*open;
    sky += vec3(.20,.56,.82)*pulse(p.y+.063,.0016)*pulse(p.x,.27)*lock*.33;
    return sky;
}

void fragment() {
    vec2 extent = 1./SCREEN_PIXEL_SIZE;
    vec2 p = (UV-.5)*extent/min(extent.x,extent.y);
    float t = elapsed;
    float switch_stage = smoothstep(1.88,2.48,t);
    vec3 sky = vec3(.008,.009,.029);
    vec3 tint = mix(vec3(.32,.13,.69),vec3(.05,.24,.50),switch_stage);
    float r = length(p);
    float drift = t*.09;
    float mist = .62+.21*sin(11.*p.x+5.*p.y+drift)+.17*sin(11.*p.y-9.*p.x+drift);
    sky += tint*(.17*mist)*exp(-r*r*4.);
    float dust = stars(p,t,16.)+.42*stars(p,-t,34.);
    sky += vec3(.70,.74,1.)*dust*smoothstep(.10,.40,r)*(.56-.23*switch_stage);
    if (t < 2.32) sky = emblem(sky,p,t);
    // Clear the lettering before profile text fades up. Only the sky crosses over.
    if (t > lock_times.x-.35 && t < handoff) {
        sky = mix(studio(sky,p,t), sky, smoothstep(handoff-.32,handoff,t));
    }
    COLOR = vec4(sky*smoothstep(0.,.22,t),COLOR.a);
}
