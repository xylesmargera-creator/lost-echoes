shader_type canvas_item;
render_mode unshaded;

// Move the image of the stage in alternating compression and release.
// The pressure itself has no painted surface or emissive outline.
uniform sampler2D arena : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 horn;
uniform float age = 0.0;
uniform float bend = 1.0;
varying vec2 from_bell;

void vertex() {
    from_bell = VERTEX - horn;
}

float hash(float n) {
    return fract(sin(n * 34.18 + .17) * 13631.19);
}

// Stereo RMS of fan_roar.wav in 40 ms windows, with zero padding at the tail.
const float RMS[64] = float[64](
    .004,.041,.147,.260,.228,.234,.192,.193,.205,.211,.203,.203,.231,.172,.182,.267,
    .181,.183,.182,.204,.219,.168,.162,.150,.185,.203,.194,.173,.183,.230,.226,.250,
    .249,.262,.280,.266,.248,.147,.200,.244,.173,.208,.167,.213,.182,.152,.150,.159,
    .133,.084,.057,.051,.034,.025,.018,.013,.009,.006,.003,.002,.001,.000,.000,.000
);

float volume_at(float seconds) {
    float s = clamp(seconds*25.-.5,0.,62.);
    int n = int(floor(s));
    return mix(RMS[n],RMS[n+1],smoothstep(0.,1.,fract(s)))/.28;
}

void fragment() {
    vec2 p = vec2(-from_bell.x, from_bell.y);
    p.y += .038*p.x;
    float x = max(p.x,0.);
    float d = length(vec2(x, .92*p.y));
    float angle = atan(p.y, x + 24.);
    float rise = smoothstep(-8.,46.,p.x);
    float fan = 1.-smoothstep(.42,.91,abs(angle));
    float boundary = (1.-smoothstep(935.,1350.,d))*(1.-smoothstep(354.,539.,abs(p.y)));
    float field = fan*boundary*rise;
    vec2 normal = normalize(vec2(-x-1., p.y*.83));
    float compression = 0.;
    float energy = 0.;
    float bell = 0.;
    float glints = 0.;
    float streak = 0.;

    // Sparkle in short, scattered rays parallel to the travel direction.
    float sector = angle*38.;
    float lane = floor(sector);
    float seed = hash(lane);
    float cross_ray = abs(fract(sector)-.23-.54*seed)*(d+28.)/38.;
    float thickness = 1.75+2.6*hash(lane+77.);
    float ray = (1.-smoothstep(.0,thickness,cross_ray))*smoothstep(60.,215.,d);

    // Time each impulse to its corresponding burst from Effekseer.
    for(int i=0; i<4; i++) {
        float delay = i==0 ? .05 : (i==1 ? .4333 : (i==2 ? .90 : 1.4167));
        float t = (age-delay);
        if(t<=0. || t>=1.) {continue;}
        float life = smoothstep(0.,.065,t)*(1.-smoothstep(.62,1.,t));
        float travel = t*(1530.-210.*t);
        float offset = d-travel;
        float z = offset/(159.+.09*travel);
        float envelope = exp(-z*z)*life;
        float phase = offset/(42.+.009*travel);
        compression += envelope*(sin(phase)+.16*sin(phase*2.));
        energy += envelope;
        bell += exp(-t*7.)*smoothstep(.0,.034,t);

        float r = hash(lane+float(i)*17.);
        float sweep = d-travel*(.60+.49*r)+hash(lane+6.)*82.;
        float strip = max(0.,1.-abs(sweep)/(53.+164.*seed));
        streak += ray*strip*strip*life*(.17+.83*r);
        glints += ray*life*(1.-smoothstep(0.,6.,abs(sweep)))*smoothstep(.62,.95,r);
    }

    // Taper distortion at actor height before it reaches the other side.
    float clear = 1.-smoothstep(450.,629.,x)*smoothstep(-134.,15.,p.y);
    float force = field*clear*smoothstep(50.,186.,d)*(1.-.44*smoothstep(634.,1010.,d));
    vec2 step_uv = SCREEN_PIXEL_SIZE*normal*bend;
    vec2 uv = SCREEN_UV + step_uv*(compression*force*15.);
    vec2 fringe = step_uv * (compression*force*3.1);
    vec3 surface = textureLod(arena,uv,0.).rgb;
    surface.r = textureLod(arena,uv+fringe,0.).r;
    surface.b = textureLod(arena,uv-fringe,0.).b;

    // A short exposure trail catches only highlights on the moving stage.
    vec2 echo = step_uv*force*(5.+energy*7.);
    vec3 ghost = textureLod(arena,uv-echo,0.).rgb*.58
               + textureLod(arena,uv-echo*1.93,0.).rgb*.30
               + textureLod(arena,uv-echo*2.7,0.).rgb*.12;
    vec3 result = surface + max(ghost-surface,vec3(0.))*energy*force*.53*bend;
    float strength = (streak*.91 + glints*.74)*field*(.21+.79*clear);
    result += mix(vec3(1.,.55,.78),vec3(.62,.89,1.),seed)*strength;
    // Each sliver grows from the delayed voice, then breaks into glints.
    float spacing = 12.;
    float column = floor((x+spacing*.5)/spacing);
    float center = column*spacing;
    float voice_time = age-center/1230.;
    float level = volume_at(voice_time);
    float rhythm = .5+.5*cos(voice_time*18.+.55*sin(voice_time*25.));
    float size = smoothstep(0.,260.,center);
    float edge = abs(x - center);
    float amp = pow(level,1.3)*(.32+.68*rhythm);
    float span = (7.+(68.+87.*size)*amp)*(.37+.69*hash(column+99.));
    float h = (p.y+size*10.*sin(voice_time*21.))/span;
    float taper = max(0.,1.-abs(h));
    float sliver = 1.-smoothstep(.0,1.1+3.4*taper,edge);
    float tips = 1.-smoothstep(.0,3.8,edge+abs(abs(p.y)-span-11.)*.79);
    float graph = sliver*sqrt(taper)+.86*tips*smoothstep(29.,74.,span);
    float note = graph*level*rise*(1.-smoothstep(222.,760.,x))*(1.-smoothstep(1.87,2.38,age));
    vec3 hue = mix(vec3(1.,.26,.55),vec3(.30,.87,1.),smoothstep(130.,540.,x));
    result += (hue+vec3(.42)*taper)*note*1.48;
    strength += note;
    float point = length(p*vec2(1.48,.89));
    float flash = (.11+.58*volume_at(age)+bell)*exp(-point/22.)*(1.-smoothstep(60.,96.,point))
        * smoothstep(.0,.08,age)*(1.-smoothstep(1.72,2.25,age));
    result += vec3(1.,.51,.74)*flash;
    COLOR = vec4(result,clamp(energy*field*3.5+strength*4.+flash*5.,0.,1.));
}
