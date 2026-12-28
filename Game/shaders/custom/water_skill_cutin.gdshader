shader_type canvas_item;
render_mode unshaded;

uniform float cut_reveal : hint_range(0.0,1.0) = 1.0;
uniform float art_reveal : hint_range(0.0,1.0) = 1.0;
uniform bool white_mode = false;
uniform float effect_time = 0.0;
uniform float cut_opacity : hint_range(0.0,1.0) = 1.0;

uniform sampler2D paper_frame : source_color, filter_linear, repeat_disable;
uniform sampler2D wallpaper_aperture : filter_linear, repeat_disable;

void fragment() {
    vec2 uv=UV;
    float mask = texture(wallpaper_aperture, uv).r;
    vec4 paper = texture(paper_frame, uv);
    float wipe=1.0-smoothstep(cut_reveal-.012,cut_reveal,uv.x);
    if(cut_reveal>=1.0)wipe=1.0;
    if(cut_reveal<=0.0)wipe=0.0;
    vec3 pixel = texture(TEXTURE,uv).rgb;
    float water = smoothstep(0.08,0.40,pixel.b-pixel.r);
    float sides = smoothstep(0.17,0.34,abs(uv.x-0.51));
    float flow = water*sides;
    vec2 shift = vec2(sin(uv.y*18.0+effect_time*4.5)*0.0026,
                      cos(uv.x*21.0-effect_time*4.0)*0.0032)*flow;
    vec3 art = texture(TEXTURE,clamp(uv+shift,vec2(0.0),vec2(1.0))).rgb;
    float glint = smoothstep(0.86,1.0,sin(uv.x*34.0+uv.y*21.0-effect_time*6.0));
    art += vec3(0.025,0.065,0.085)*flow*glint;
    float reveal=1.0-smoothstep(art_reveal-.012,art_reveal,uv.x);
    if(art_reveal>=1.0)reveal=1.0;
    vec3 color=white_mode?vec3(1.0):mix(vec3(1.0),art,reveal);
    float art_alpha = mask * (1.0 - paper.a);
    float alpha = paper.a + art_alpha;
    vec3 rgb = (paper.rgb * paper.a + color * art_alpha) / max(0.00001, alpha);
    COLOR = vec4(rgb, alpha * wipe * cut_opacity);
}
