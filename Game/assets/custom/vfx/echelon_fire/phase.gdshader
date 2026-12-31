shader_type canvas_item;
render_mode unshaded;
uniform vec3 lit;
uniform vec2 hotspot;
uniform float power=0.;
uniform float fill=0.;
uniform float shift=1.;
uniform float polarity=1.;
uniform float shock=0.;
uniform float shadow=0.;
float seed(float x){return fract(sin(x*49.3246)*773.123);}
void fragment(){
    vec2 uv=UV;
    float row=floor(uv.y*53.);
    float randline=seed(row);
    float axis=(1.-uv.y)*.86+uv.x*.14;
    float border=shift*1.52-.26-axis+(randline-.5)*.136;
    float open=smoothstep(-.032,.016,border);
    float fringe=1.-smoothstep(.0,.175,abs(border));
    uv.x+=polarity*fringe*fringe*(randline-.26)*.23;
    vec4 ink=texture(TEXTURE,uv);
    vec2 d=(uv/TEXTURE_PIXEL_SIZE-hotspot);
    vec2 s=TEXTURE_PIXEL_SIZE*vec2(8.);
    float edge=texture(TEXTURE,uv-vec2(s.x,0.)).a*texture(TEXTURE,uv+vec2(s.x,0.)).a;
    edge*=texture(TEXTURE,uv-vec2(0.,s.y)).a*texture(TEXTURE,uv+vec2(0.,s.y)).a;
    float glint=(1.-edge)*.87+fill*.53;
    float energy=power*exp(-dot(d,d)*.0000045);
    vec3 outcol=ink.rgb+glint*energy*lit+max(0.,energy-.4)*.26*vec3(1.,.51,.32);
    outcol=mix(outcol,vec3(.08,.02,.094)+vec3(.9,.045,.195)*(1.-edge),shadow);
    outcol=mix(outcol,vec3(.95,.11,.21)+vec3(.64,.8,.82)*(1.-edge),shock);
    outcol=mix(outcol,vec3(.95,.015,.142),fringe);
    outcol+=vec3(.48,1.,.91)*pow(fringe,2.);
    COLOR=vec4(outcol,ink.a*open);
}
