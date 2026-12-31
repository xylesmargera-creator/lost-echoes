shader_type canvas_item;
render_mode unshaded;
uniform vec2 anchor;
uniform float time;
uniform float flash;
uniform float afterimage=0.;
uniform float pulse=0.;
varying vec2 ink;
void vertex(){
    UV.y=1.-UV.y;
    vec2 p=VERTEX;
    ink=p;
    // The full pose rotates at the pelvis. Hair and jacket tails lag the lift.
    vec2 hip=vec2(515.,715.);
    float a=.041*sin(3.1*time)-.087*exp(-time*5.);
    float hair=smoothstep(618.,836.,p.x)*smoothstep(169.,276.,p.y)*(1.-smoothstep(388.,448.,p.y));
    float jacket=smoothstep(623.,817.,p.x)*smoothstep(460.,569.,p.y)*(1.-smoothstep(629.,700.,p.y));
    p.y+=hair*(16.*sin(7.*time+p.x*.018)-14.)+jacket*23.*sin(6.*time+p.x*.009);
    vec2 q=hip+mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*(p-hip);
    VERTEX=q-anchor;
}
void fragment(){
    vec4 c=texture(TEXTURE,UV);
    float edge=max(0.,1.-texture(TEXTURE,UV+vec2(-.005,-.002)).a);
    float hands=1.-smoothstep(72.,360.,ink.y);
    c.rgb+=vec3(1.,.045,.082)*((.41+.6*flash)*edge+hands*(.19+.41*flash));
    c.a=smoothstep(.015,.98,c.a);
    if(afterimage>0.){
        float rim=max(edge,1.-texture(TEXTURE,UV+vec2(.008,.003)).a);
        float detail=dot(c.rgb,vec3(.37,.5,.13));
        c.rgb=mix(vec3(.98,.004,.046),vec3(1.,.095,.128),detail);
        c.rgb+=vec3(.85,.28,.13)*rim;
        c.a*=afterimage*min(1.48,1.14+.24*detail+.41*rim);
    }else{
        c.rgb+=pulse*vec3(.49,.025,.054)*(.16+1.6*edge+.39*hands);
    }
    COLOR=c;
}
