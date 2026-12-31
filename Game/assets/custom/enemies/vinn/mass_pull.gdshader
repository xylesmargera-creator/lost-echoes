shader_type canvas_item;
render_mode unshaded, blend_disabled;

// The captured stage ends at BackCombatVfxContainer, before the actors and HUD.
uniform sampler2D arena : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 viewport_size;
uniform vec2 seed_position;
uniform float foot_y;
uniform float unit_px;
uniform float squeeze;
uniform float progress;
uniform float release_time;

float bell(float x){return exp(-x*x);}

void fragment(){
    vec2 pixel=SCREEN_UV*viewport_size;
    vec2 delta=(pixel-seed_position)/unit_px;
    float r=max(length(delta),.001);
    vec2 dir=delta/r;
    float focal=bell(r/825.);
    float edge=bell(r/1320.);
    // Trace outward to find the point that has moved toward her hands.
    // The second, tighter contraction follows the collapsing seed.
    float fold=squeeze*(.26*focal+.067*edge+.46*bell(r/305.)*progress);
    float wave=bell((r-(1.-progress)*1090.-65.)/86.);
    float rebound=smoothstep(.0,.038,release_time)*bell((r-release_time*3010.-37.)/86.)*(1.-smoothstep(.10,.34,release_time));
    float bend=fold*r+min(1.,r/132.)*(wave*squeeze*18.-rebound*37.);
    vec2 travel=dir*bend;
    // Keep the walkable surface under the boots while its reflection
    // and the upper and lower parts of the painting bow toward Vinn.
    travel.y*=1.-.94*bell((pixel.y-foot_y)/(116.*unit_px));
    travel*=unit_px;
    vec2 margin=max(vec2(1.),mix(pixel,viewport_size-pixel,step(vec2(0.),travel)));
    // Ease to zero before the screen edge so the outermost shards don't smear.
    travel*=smoothstep(vec2(0.),vec2(235.)*unit_px,margin);
    travel=margin*tanh(travel/margin);
    vec2 uv=SCREEN_UV+travel/viewport_size;
    vec2 split=travel*.016/viewport_size;
    vec3 col=texture(arena,uv).rgb;
    col.r=texture(arena,uv+split).r;
    col.b=texture(arena,uv-split).b;
    // The reflected highlights draw short trails toward the seed.
    vec3 streak=texture(arena,uv-travel*.13/viewport_size).rgb
               +texture(arena,uv-travel*.28/viewport_size).rgb;
    col=mix(col,streak*.5,.34*squeeze*focal);
    float rim=bell((r-125.+92.*progress)/48.);
    float heat=squeeze*(.17*focal+.25*wave+.19*rim);
    col*=1.-vec3(.11,.37,.31)*squeeze*focal;
    col+=vec3(.92,.026,.067)*(heat+.16*rebound);
    col+=vec3(.17,.057,.04)*rebound*bell(r/544.);
    COLOR=vec4(col,1.);
}
