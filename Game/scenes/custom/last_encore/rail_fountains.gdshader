shader_type canvas_item;
render_mode unshaded, blend_add;

uniform float song_seconds;
uniform float accent;
uniform vec2 rail_y;

varying flat vec4 hot;
varying flat float jet;
varying flat float glint;
varying vec2 rail_space;
varying float outward;

// Different launch times and trajectories on each side, independent of the
// gameplay random stream. The phase offsets prefill the shower at 4x.
vec3 scatter(float id) {
    vec3 n = fract(vec3(id) * vec3(.1031, .1030, .0973));
    n += dot(n, n.yzx + 33.33);
    return fract((n.xxy + n.yzz) * n.zyx);
}

void vertex() {
    float side = INSTANCE_CUSTOM.x;
    float depth = INSTANCE_CUSTOM.y;
    float kind = INSTANCE_CUSTOM.z;
    float id = float(INSTANCE_ID) + 1.;
    vec3 seed = scatter(id);
    vec2 quad = UV - .5;
    float scale = .54 + .52 * depth;
    float pulse = 1. + .24 * accent;
    float fade = smoothstep(0., .20, depth);
    vec2 p;
    jet = 0.;
    glint = 0.;
    if (kind < 1.5) {
        // Overlapping hot sources along the rake. A small shimmer travels
        // down the rail while the whole length remains lit.
        jet = 1.;
        float flux = (.89 + .11 * sin(depth * 55. - 19. * song_seconds)) * pulse;
        vec2 axis = vec2(.878,-.479);
        vec2 along = vec2(.479,.878);
        bool foot = kind > .5;
        float width = foot ? 32. : 140.;
        float offset = foot ? 5. : 26.;
        p = axis * ((quad.x * width + offset) * scale) + along * quad.y * (foot ? 37. : 65.);
        hot = vec4(foot ? vec3(1.,.69,.36) : vec3(1.,.18,.047), (foot ? 1.12 : .23)*flux*fade);
    } else {
        // A fast, fine spray with some long tracer sparks and slower flakes.
        bool tracer = kind < 11.5;
        bool ember = kind > 24.5;
        bool spray = kind > 31.5;
        float lifetime = mix(.24,.51,seed.x) + (ember ? .16 : 0.);
        float cycles = song_seconds/lifetime + seed.y;
        vec3 a = scatter(id + floor(cycles)*.738);
        vec3 b = scatter(id*1.272 - floor(cycles)*.637);
        float age = fract(cycles);
        float t = age * lifetime;
        float angle = mix(.04,1.04,a.y) + (ember ? .16 : 0.);
        float speed = mix(290.,750.,a.x) + (tracer ? 150. : 0.);
        float gravity = mix(530.,1410.,b.x);
        if (spray) {
            speed *= .49;
            gravity *= .2;
        }
        vec2 start = vec2(cos(angle),-sin(angle))*speed;
        vec2 velocity = start + vec2(0.,gravity*t);
        vec2 center = (start + vec2(0.,.5*gravity*t))*t*scale;
        vec2 axis = normalize(velocity);
        float length_px = mix(7.,23.,b.z) * (tracer ? 2.45 : 1.);
        if (ember) {
            length_px = 2.5 + 6. * b.y;
        }
        length_px = min(length_px, t * length(velocity)) * scale;
        float width_px = mix(2.9,6.45,seed.z) * (.71 + .29*scale);
        p = center + axis * (quad.x-.5) * length_px + vec2(-axis.y,axis.x) * quad.y * width_px;
        float power = (1.-smoothstep(.42,1.,age))*(.75+.56*b.y)*pulse;
        if (ember) {
            power *= .88 + .37*sin(t*49.+seed.z*50.);
        }
        float heat = 1.-smoothstep(.02,.85,age);
        vec3 tint = mix(vec3(1.,.20,.06), vec3(1.,.73,.19), a.z);
        tint = mix(tint,vec3(1.,.96,.81),heat*(.64+.35*b.z));
        hot = vec4(tint, power * fade);
        glint = ember ? .8 : .24;
    }
    // Reduce spill around the grade and multiplier without interrupting
    // the stream at the base. Keep the deck and singer's face clear.
    rail_space = vec2(INSTANCE_CUSTOM.w + p.x, mix(rail_y.x,rail_y.y,depth) + p.y);
    outward = dot(p,vec2(.878,-.479));
    VERTEX = vec2(side*p.x,p.y);
}

void fragment() {
    float mask = smoothstep(rail_y.x-74.,rail_y.x+36.,rail_space.y);
    // At the front, light the edge past the silhouettes but leave the fans readable.
    mask *= 1.-.91*smoothstep(835.,1010.,rail_space.y)*smoothstep(20.,115.,outward);
    vec2 d = abs(rail_space-vec2(533.,662.));
    float text = (1.-smoothstep(108.,174.,d.x)) * (1.-smoothstep(85.,155.,d.y));
    mask *= 1.-.94*text;
    float shape = texture(TEXTURE,UV).a;
    if (jet > .5) {
        vec2 r = (UV-.5)*2.;
        shape = max(0.,1.-dot(r,r));
        shape *= shape;
    } else {
        // A narrow tapered trail with the white-hot head at its leading end.
        float spread = .12+.86*sqrt(UV.x);
        float core = 1.-smoothstep(.0,spread,abs(2.*UV.y-1.));
        float flare = smoothstep(.60,.88,UV.x) * (1.-smoothstep(.90,1.,UV.x));
        shape = mix(core * (sqrt(UV.x)+.62*flare) * (1.-smoothstep(.91,1.,UV.x)), shape, glint);
    }
    COLOR = vec4(hot.rgb, shape*hot.a*mask);
}
