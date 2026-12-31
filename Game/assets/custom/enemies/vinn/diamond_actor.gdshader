shader_type canvas_item;
render_mode unshaded;
uniform vec2 anchor;
uniform bool bent=false;
uniform float angle;
uniform float step_out;
uniform float tension;
uniform float time;
uniform float afterimage=-1.;
uniform float pulse;

void vertex(){
    UV.y=1.-UV.y;
    vec2 p=VERTEX;
    vec2 hip=bent ? vec2(564.,657.) : vec2(510.,664.);
    // The drawings change elbow, shoulder, spine and knee silhouettes.
    // Keep the glove, glasses and face on a single rigid head transform.
    float torso=1.-smoothstep(508.,833.,p.y);
    float hair=smoothstep(bent?318.:467.,bent?468.:612.,p.x)
        *(1.-smoothstep(bent?263.:177.,bent?322.:230.,p.y));
    p.y+=hair*(13.*sin(10.*time+p.x*.018)-16.*pulse);
    vec2 q=p-hip;
    vec2 turn=hip+mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)))*q;
    p=mix(p,turn,torso);
    p.y+=tension*torso;
    // Transfer weight out through the two ankles without stretching the boots.
    float leg=smoothstep(770.,1320.,p.y);
    float side=smoothstep(387.,539.,p.x)*2.-1.;
    p.x+=leg*side*step_out;
    VERTEX=p-anchor;
}

void fragment(){
    vec4 c=texture(TEXTURE,UV);
    vec2 d=vec2(.007,.003);
    float edge=1.-min(texture(TEXTURE,UV-d).a,texture(TEXTURE,UV+d).a);
    if(afterimage>=0.){
        float ink=dot(c.rgb,vec3(.39,.5,.11));
        float rim=max(edge,1.-texture(TEXTURE,UV-vec2(.025,.013)).a);
        c.rgb=mix(vec3(.026,.002,.033),vec3(.97,.002,.048),max(rim,smoothstep(.15,.83,ink)));
        c.rgb+=edge*vec3(.53,.073,.018);
        c.a*=afterimage*(.94+.34*rim);
    }else{
        c.rgb+=vec3(.94,.047,.021)*(.18+.64*pulse)*(edge+.19*max(0.,1.-UV.y));
    }
    COLOR=c;
}
