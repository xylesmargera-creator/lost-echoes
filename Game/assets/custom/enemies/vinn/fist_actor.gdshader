shader_type canvas_item;
render_mode unshaded;
uniform vec2 root;
uniform vec2 spine;
uniform vec2 glove;
uniform vec2 lean;
uniform vec2 hair;
uniform float wind;
uniform int recovery=0;
uniform float step_in=0.;
uniform float afterimage = 0.0;
uniform float pulse = 0.0;
uniform float power;
varying vec2 ink;
void vertex(){
    vec2 p=VERTEX;
    ink=p;
    UV.y=1.-UV.y;
    // The full upper body moves as one rigid region, including both gloves.
    // The waist absorbs a small lean. Nothing reaches the knees or boots.
    float belt=spine.y;
    float torso=1.-smoothstep(belt-42.,belt+75.,p.y);
    if(recovery>0){
        // Blend down to the hips, leaving the planted knee and palm fixed.
        torso=1.-smoothstep(belt-216.,belt+211.,p.y);
    }
    vec2 arm=p-spine;
    vec2 q=spine+mat2(vec2(cos(wind),sin(wind)),vec2(-sin(wind),cos(wind)))*arm;
    vec2 result=mix(p,q+lean,torso);
    // Only the free ends of the bob trail the head. Stay above the sleeve.
    float edge=spine.x+36.;
    float tips=smoothstep(edge,edge+132.,p.x)*(1.-smoothstep(127.,182.,p.y));
    if(recovery>0){
        tips=smoothstep(spine.x-150.,spine.x+29.,p.x)*(1.-smoothstep(190.,301.,p.y));
        if(recovery==1){
            float ankle=smoothstep(745.,1260.,p.y);
            result.x+=step_in*ankle*mix(141.,-93.,smoothstep(373.,570.,p.x));
        }
    }
    VERTEX=result+hair*tips-root;
}
void fragment(){
    vec4 c=texture(TEXTURE,UV);
    vec2 d=ink-glove;
    float bloom=exp(-dot(d,d)/15500.);
    float rim=max(0.,1.-texture(TEXTURE,UV+vec2(.0025,.0015)).a);
    c.rgb+=power*vec3(1.,.026,.061)*(.25*bloom+.18*rim);
    if(afterimage>0.0){
        // Use the charged silhouette and the original hair alpha, including the red locks.
        float line=1.-texture(TEXTURE,UV+vec2(.007,-.005)).a;
        float light=dot(c.rgb,vec3(.37,.5,.13));
        c.rgb=vec3(.91,.006,.052)+vec3(.26,.26,.13)*(line+light*.61);
        c.a*=afterimage*(.58+.42*max(light,line));
    }else{
        c.rgb+=pulse*vec3(.43,.025,.048)*(.2+1.6*rim+.84*bloom);
    }
    COLOR=c;
}
