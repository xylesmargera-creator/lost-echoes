shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 extent;
uniform vec2 mic;
uniform vec2 listener;
uniform float elapsed;
uniform float impact;
uniform float duration;
uniform float launch;
uniform float beat;
// 0 = full chorus, 1 = Lyra's white solo, 2 = the crowd's reply.
uniform float voice = 0.0;

float gaussian(float d) {
    return exp(-d * d);
}

void fragment() {
    vec2 p = UV * extent - mic;
    float length_px = max(1.0, distance(mic, listener));
    vec2 axis = (listener - mic) / length_px;
    vec2 perp = vec2(-axis.y, axis.x);
    float x = dot(p, axis) / length_px;
    float y = dot(p, perp) / length_px;
    float t = elapsed;
    float finish = duration;
    float attack = voice > .5 ? .075 : .145;
    float release = voice > .5 ? .28 : .48;
    float strength = smoothstep(0.0, attack, t) * (1.0 - smoothstep(finish - release, finish, t));
    float phase = (t-impact) / max(.001,beat);
    float pulse = pow(.5+.5*cos(TAU*phase),4.0);
    float u = clamp(x,0.,1.);
    float cone = smoothstep(-.018,.03,x)*(1.0-smoothstep(1.06,1.34,x));
    float radius = length(vec2(x,y));
    float reach = (t-launch)/max(.001,impact-launch);
    float front = reach - radius;
    float filled = smoothstep(-.035,.13,front);
    float travel = 8.8*x - t*7.65;
    float bend = (.075*sin(travel) + .032*sin(1.75*travel + 2.0)) * sin(PI*u);
    float width = .023 + .15*u + .035*sin(PI*u);
    if (voice > .5) width *= .88;
    float h = (y-bend) / width;
    float inside = gaussian(h*.54)*cone;
    // Five silver threads of a single undulating staff. Beam widens on its way
    // out of the microphone. The moving comb picks up the vocal rhythm.
    float spacing = .46 + .08*sin(travel*1.25);
    float measure = h / spacing;
    float staff = (h - spacing*clamp(round(measure),-2.,2.))*width;
    float bulk = gaussian(h*.77)*filled*cone;
    float filaments = (gaussian(staff*510.)*.83 + gaussian(staff*141.)*.26)*cone*filled;
    float tick = x * 96.;
    float pitch = .32 + .33*pulse + .41*sin(floor(tick)*.72 - t*12.) + .3*sin(floor(tick)*2.1 + t*8.);
    float bars = gaussian((fract(tick)-.5)*5.) * (1.-smoothstep(.0,.13,abs(h)-abs(pitch))) * filled * cone;
    float burst = length(p - (listener - mic)) / length_px;
    float crash = gaussian((t-impact-.045)*6.8);
    float ring = gaussian((burst - (t-impact)*.92)*46.) * exp(-max(0., t-impact)*4.5);
    float beat_wave = fract((t-launch - radius*(impact-launch))/(max(.001,beat)*2.)+.5)-.5;
    float fronts = inside * (gaussian(front*45.) + filled * gaussian(beat_wave*18.));
    float flare = gaussian(radius*19.)*(.54+.46*pulse);
    float glint = gaussian(burst*7.7) * (1.6*crash + (.16+.45*pulse)*filled);
    vec2 refraction = axis * (fronts*.014 + bulk*.004*sin(travel*2.))
        + perp * (.0038*bulk*cos(travel*3.) + .006*ring);
    vec3 bg = texture(screen,SCREEN_UV + strength*refraction).rgb;
    vec3 aqua = vec3(.035,.98,.90);
    vec3 deep = vec3(.0,.48,.62);
    float rim = gaussian((h - .14)*.76) * cone * filled;
    vec3 light = deep*(.37*bulk+.38*inside*filled+.28*rim)
        + aqua*(.75*bars + .52*filaments + .91*fronts + .84*ring + .76*glint)
        + vec3(.88,1.,1.)*(.49*filaments + .85*flare + .58*glint + .31*fronts);
    // Keep the singer's face and the player's recovery readable between peaks.
    light *= (1.0 - .41*gaussian(burst*6.2)*(1.0-crash)) * smoothstep(-.04,.011,x);
    float stage = .23 + .20*min(1.,bulk + fronts);
    if (voice > .5) {
        float shimmer = .47*bars + .72*filaments + .29*bulk + .68*fronts + .48*ring + .47*glint + .74*flare;
        shimmer = 1.18*(1.-exp(-shimmer));
        light = (voice < 1.5 ? vec3(1.,.98,1.) : vec3(.12,1.,.88)) * shimmer
            * smoothstep(-.04,.011,x) * (1.-.62*gaussian(burst*5.7)*(1.-.42*crash));
        stage = .08 + .16*bulk;
    }
    COLOR = vec4(bg*(1.-strength*stage) + light*strength,1.);
}
