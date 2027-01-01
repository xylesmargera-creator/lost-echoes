shader_type canvas_item;
render_mode unshaded,blend_add;
uniform float time=0.;
void fragment(){
    vec2 st=UV;
    float y=1.-st.y;
    float t=time*1.45;
    float intensity=0.;
    for(int i=0;i<3;i++){
        float f=float(i);
        float phase=5.1*f+9.*y-t*(1.+f*.13);
        float dx=(.045+.154*y)*sin(phase)+(.016+.062*y)*sin(phase*1.55-t*.18);
        float width=.022+.082*y+.019*(.5+.5*sin(phase));
        float x=(st.x-.5+dx-.093*(f-1.))/width;
        intensity+=exp(-x*x)*(.56+.36*sin(phase*.66+f*2.));
    }
    float fade=smoothstep(.00,.09,y)*(1.-smoothstep(.03,1.,y));
    COLOR=vec4(vec3(.9,.78,1.),COLOR.a*fade*intensity*.36);
}