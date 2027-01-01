shader_type canvas_item;
render_mode unshaded;
uniform float time = 0.0;
uniform float curtain = -1.0;
uniform bool table = false;
uniform float finish=0.0;
uniform float shine=0.0;

float glow(vec2 p,float width){
    vec2 d=p/width;
    return exp(-dot(d,d));
}

void fragment(){
    vec2 p=UV*vec2(1920.,1080.);
    vec2 offset=p-vec2(960.,540.);
    vec4 c=texture(TEXTURE,UV);
    vec3 pearl=vec3(1.,.80,.49);
    if(!table){
        vec2 st=(p-vec2(1092.,500.))/vec2(1220.,1060.);
        float d=length(st);
        float mask=1.;
        float flare=0.;
        if(curtain>=0.){
            vec2 tile=vec2(p.x+p.y,p.y-p.x)/115.;
            vec2 q=abs(fract(tile)-.5);
            float checker=mod(floor(tile.x)+floor(tile.y),2.);
            float edge=max(q.x,q.y);
            float phase=(d+.125*checker+.064*(1.-edge*2.)-curtain*1.48+.045);
            mask=smoothstep(-.037,.027,phase);
            flare=1.-smoothstep(.0,.088,abs(phase));
            c.rgb=mix(c.rgb,vec3(.88,.77,1.),.2*(1.-smoothstep(0.,.26,phase)));
            c.rgb+=flare*vec3(.88,.6,1.);
        }
        float sky=clamp(1.0-p.y*.0014,0.,1.);
        float sun=.5+.5*sin(p.x*.007+p.y*.005+time*.6)+.2*sin(p.x*.034+p.y*.024-time*.15);
        c.rgb+=vec3(.21,.135,.071)*sky*sun*sun;
        c.rgb+=shine*vec3(.95,.77,.67)*glow(p-vec2(1092.,500.),240.);
        c.a*=max(mask,flare*.87);
    }else{
        float d=length(offset);
        float a=atan(offset.y,offset.x+.0001);
        float k=1.-smoothstep(.0,1.8,time);
        float centre=1.-smoothstep(480.,855.,abs(offset.x));
        float crown=glow(offset/vec2(1.,1.16),530.);
        float shaft=pow(.5+.5*cos(a*12.+.0017*d+time*.44),4.);
        float wave=(.5+.5*sin(d*.025-5.*time+a*2.));
        c.rgb*=mix(vec3(1.),vec3(.38,.34,.61),centre);
        c.rgb+=vec3(.10,.10,.29)*(crown+centre*shaft*.14);
        c.rgb+=centre*(.14+.7*k+finish*.55)*vec3(.26,.26,.44)*shaft*smoothstep(8.,390.,d);
        c.rgb+=vec3(.60,.34,.52)*(k*.58*wave*wave+shine*.62)*crown;
        c.rgb+=vec3(.31,.15,.34)*glow(offset-vec2(0.,-525.),365.);
        c.rgb+=vec3(.16,.10,.29)*glow(offset-vec2(0.,505.),420.);
        c.rgb+=vec3(.30,.16,.34)*finish*crown;
        c.rgb+=vec3(.33,.31,.52)*glow(p-vec2(114.,160.),124.)*(.46+.33*sin(time*1.6));
    }
    COLOR=c;
}