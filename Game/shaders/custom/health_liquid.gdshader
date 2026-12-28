shader_type canvas_item;
uniform sampler2D housing : filter_linear;
uniform vec4 aperture;
render_mode unshaded;
uniform float fill : hint_range(0.0,1.0) = 1.0;
uniform bool warm = false;
uniform bool standalone = false;
uniform bool foreground_frame_clips = false;
void fragment(){
    vec2 p=UV;
    // A horizontal reservoir: the moving meniscus is vertical, never a rising
    // water-level bar. Flow/reflections stay inside its clipped glass channel.
    // Inverse alpha alone also includes the transparent OUTSIDE corners of
    // this enclosing rectangle. A loose chamfer envelope isolates the channel;
    // the original housing alpha still supplies its exact inner painted edge.
    vec2 channel=p*aperture.zw*vec2(2172.0,724.0);
    float bevel=warm ? 32.0 : 46.0;
    float inset=max(0.0,bevel-min(channel.y,aperture.w*724.0-channel.y));
    float enclosed=step(inset,channel.x)*step(channel.x,aperture.z*2172.0-inset);
    // The visible housing is drawn above this fill. Keep liquid solid behind
    // its soft inner edge, so that edge is composited once rather than squared
    // (which made the bottom look inset and too thin).
    float shape=foreground_frame_clips ? 1.0 : (standalone ? enclosed : enclosed*(1.0-smoothstep(.98,1.0,texture(housing,aperture.xy+p*aperture.zw).a)));
    float wave=sin(p.y*17.0+TIME*2.1)*.0035+sin(p.y*31.0-TIME*1.7)*.0018;
    float coverage=fill>=.9999 ? 1.0 : fill<=.0001 ? 0.0 : 1.0-smoothstep(fill+wave-.002,fill+wave+.002,p.x);
    vec3 liquid=mix(vec3(.33,.025,.085),vec3(.79,.10,.23),.35+.65*(1.0-p.y));
    float ribbons=pow(max(0.0,sin(p.y*19.0+sin(p.x*16.0-TIME*1.4)*.45)),7.0);
    liquid+=vec3(.12,.035,.045)*ribbons*.3;
    liquid+=vec3(.28,.12,.12)*exp(-pow((p.y-.16)/.07,2.0));
    liquid+=vec3(.14,.045,.05)*exp(-pow((p.x-fill-wave)/.008,2.0));
    if(warm){
        liquid=mix(vec3(.48,.17,.015),vec3(.95,.64,.12),1.0-p.y);
        liquid+=vec3(.10,.055,.01)*ribbons*.3;
    }
    COLOR=vec4(mix(vec3(.012,.018,.035),liquid,coverage),shape)*COLOR;
}
