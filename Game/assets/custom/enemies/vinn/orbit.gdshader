shader_type canvas_item;
render_mode unshaded;

// A light-bent equatorial stream and two coiling filaments surround an opaque core.
// The corona is animated in polar space so the centre never slides off its orbit.
uniform float age;
uniform float phase;
uniform float cool;
uniform float flaring;
uniform float fade = 1.0;
float line(float dist,float width){
    float d=dist/width;
    return exp(-d*d);
}
void fragment(){
    vec2 p=(UV-.5)*2.;
    float t=age+phase;
    float r=length(p);
    float a=atan(p.y,p.x+.00001);
    float w=a-3.2*t+6.*r;
    float vortex=sin(w*3.+.7*sin(a*5.+4.*t));
    float fire=sin(9.*w+2.*sin(4.*a+7.*t));
    float teeth=sin(17.*a+14.*t+1.6*fire);
    float lip=.353+.011*vortex;
    float shade=1.-smoothstep(lip-.026,lip+.022,r);
    float fringe=.48+.057*vortex+.019*fire+.012*teeth;
    float band=line(r-fringe,.084)*(.68+.32*fire);
    float arc=line(r-fringe-.052,.021)*(.55+.45*sin(4.*a-t*7.));
    float bright=line(r-lip-.022,.04)*(.68+.32*cos(a-2.5*t));
    float angle=-.38+.19*sin(2.*t);
    vec2 u=mat2(vec2(cos(angle),-sin(angle)),vec2(sin(angle),cos(angle)))*p;
    float side=sqrt(max(.0,1.-u.x*u.x));
    float stripe=u.y-.099*side+.047*exp(-13.*u.x*u.x);
    float disk=(line(stripe,.012+.023*side)+.49*line(stripe,.063))*smoothstep(.0,.63,abs(u.x))*(1.-smoothstep(.66,1.,abs(u.x)));
    float sparks=line(r-.62-.05*fire-.016*teeth,.015)*smoothstep(.12,1.,vortex)*(.65+.35*teeth);
    float fog=line(r-.434,.214);
    vec3 base=mix(vec3(.86,.008,.063),vec3(.025,.43,1.),cool);
    vec3 hot=mix(vec3(1.,.34,.19),vec3(.49,1.,1.),cool);
    vec3 ink=vec3(.026,.006,.053)+.06*base;
    vec3 color=mix(ink+base*(.38*fog+band+arc+sparks)+hot*(bright+.36*arc), vec3(.009,.001,.025)+.085*base*pow(r/.36,4.),shade);
    color+=disk*hot+flaring*hot*(.95*fog+.4);
    float alpha=max(shade,max(fog*.78,1.-smoothstep(fringe,fringe+.08,r)))+.82*disk+sparks;
    COLOR=vec4(color,clamp(alpha,0.,1.)*fade);
}
