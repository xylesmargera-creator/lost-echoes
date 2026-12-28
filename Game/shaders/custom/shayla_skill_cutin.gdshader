shader_type canvas_item;
render_mode unshaded;

uniform float cut_reveal : hint_range(0.0,1.0) = 1.0;
uniform float art_reveal : hint_range(0.0,1.0) = 1.0;
uniform bool white_mode = false;
uniform float effect_time = 0.0;
uniform float cut_opacity : hint_range(0.0,1.0) = 1.0;
uniform bool soul_crystal = false;

uniform sampler2D paper_frame : source_color, filter_linear, repeat_disable;
uniform sampler2D wallpaper_aperture : filter_linear, repeat_disable;

float hash(float x) { return fract(sin(x*127.1)*43758.5453); }
void fragment() {
    vec2 uv=UV;
    float mask = texture(wallpaper_aperture, uv).r;
    vec4 paper = texture(paper_frame, uv);
    float wipe=1.0-smoothstep(cut_reveal-.012,cut_reveal,uv.x);
    if(cut_reveal>=1.0)wipe=1.0;
    if(cut_reveal<=0.0)wipe=0.0;
    vec4 base=texture(TEXTURE,uv);
    // Both looks keep the face still. The Soul Crystal sweep only lights the
    // purple shapes at the sides, so the faceted outlines remain fixed.
    float ends=smoothstep(.24,.40,abs(uv.x-.5));
    vec3 art = base.rgb;
    if (soul_crystal) {
        float violet = smoothstep(.06,.32,base.b-base.g)*ends;
        float sweep = smoothstep(.64,1.0,sin(abs(uv.x-.5)*23.0+uv.y*35.0-effect_time*7.0));
        art += vec3(.14,.08,.23)*violet*sweep;
    } else {
        float gust=smoothstep(.03,.24,base.g-base.r)*ends;
        vec2 drift=vec2(sin(uv.y*29.0-effect_time*6.0),sin(uv.x*37.0+effect_time*8.0))*.012*gust;
        art=texture(TEXTURE,clamp(uv+drift,vec2(0.0),vec2(1.0))).rgb;
        art*=1.0+gust*.085*sin(uv.y*18.0+effect_time*11.0);
    }
    for(int i=0;i<18;i++) {
        float k=float(i),age=fract(effect_time*.9+k*.618034);
        float x=mix(.02,.20,hash(k+3.0));
        if(i>8)x=1.0-x;
        float y=.72-.44*x+.13-age*.29;
        vec2 d=(uv-vec2(x+sin(age*5.0+k)*.008,y))/vec2(.0015+.001*hash(k),.006);
        float shape = soul_crystal ? abs(d.x) + abs(d.y) : length(d);
        float spark=(1.0-smoothstep(.15,1.0,shape))*sin(age*3.14159265);
        vec3 spark_color = soul_crystal ? vec3(.91,.70,1.0) : vec3(.62,1.0,.78);
        art=mix(art,spark_color,spark*.9);
    }
    float reveal=1.0-smoothstep(art_reveal-.012,art_reveal,uv.x);
    if(art_reveal>=1.0)reveal=1.0;
    vec3 color=white_mode?vec3(1.0):mix(vec3(1.0),art,reveal);
    float art_alpha = mask * (1.0 - paper.a);
    float alpha = paper.a + art_alpha;
    vec3 rgb = (paper.rgb * paper.a + color * art_alpha) / max(0.00001, alpha);
    COLOR = vec4(rgb, alpha * wipe * cut_opacity);
}
