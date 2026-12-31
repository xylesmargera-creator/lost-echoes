shader_type canvas_item;
render_mode unshaded;
uniform float age;
uniform float bloom;
uniform float power;
uniform float pulse;
uniform float radius;
uniform float swallow;
float ga(float x){return exp(-x*x);}
float cut(float x,float softness){return 1.-smoothstep(-softness,softness,x);}
float coil(vec2 p,float a,float from,float to,float arc,float thick){
    float r=length(p);
    float t=mod(atan(p.y,p.x+.00001)-a+6.2831853*10.,6.2831853)/arc;
    float spine=mix(from,to,t*t*.39+t*.61);
    float shape=pow(max(0.,sin(clamp(t,0.,1.)*3.141592)),.8);
    return cut(abs(r-spine)-thick*shape,.009)*smoothstep(.0,.09,t)*(1.-smoothstep(.94,1.,t));
}
void fragment(){
    vec2 p=(UV-.5)*410.;
    float r=length(p);
    float x=r/max(.3,radius);
    vec2 n=p/max(1.,radius);
    float a=atan(p.y,p.x+.00001);
    float light=smoothstep(-.48,1.,n.y+.21*n.x);
    
    vec3 wine=vec3(.31,.038,.086);
    vec3 red=vec3(1.,.026,.061);
    vec3 black=vec3(.042,.025,.073);
    float heat=.62*light+.48*light*light;
    // Dense opaque mantle with a dim violet top, red light catching from below.
    vec3 mantle=mix(vec3(.076,.056,.117),vec3(.155,.071,.151),ga((x-.48)/.42));
    mantle=mix(mantle,wine,clamp(heat*.94+.14*n.x,0.,1.));
    mantle+=vec3(.51,.019,.018)*heat*pow(min(1.,x),2.6);
    mantle+=vec3(.051,.009,.025)*pulse;
    float edge=ga((x-.971)/.036);
    mantle+=vec3(.27,.012,.024)*edge*(.23+light);
    // The mantle brightens where the tide folds. A single red crescent remains legible.
    float slow=sin(age*.082)*.14;
    float chisel=sin(5.*a+age*.18+x*5.)*.012+sin(11.*a-age*.12)*.013;
    vec2 skew=n*(1.+chisel);
    float cut1=coil(skew,.76+slow,.64,1.04,1.74,.073);
    float cut2=coil(skew,.16+slow,.86,.54,1.46,.027);
    float cut3=coil(skew,2.22+slow,.53,.98,1.12,.025);
    float contrast=max(cut1,max(cut2,cut3));
    mantle=mix(mantle,mix(vec3(.52,.018,.047),red,.25+.75*light),contrast*(.72+.24*pulse));
    float glow=ga((x-.91+chisel)/.1);
    mantle+=vec3(.29,.006,.02)*glow*(.5+.43*sin(a*3.+age*.21)+.51*pulse);
    mantle+=vec3(.11,.0,.013)*ga((x-.76)/.19)*light;
    float eye=.329-.025*pulse;
    mantle=mix(mantle,black*(.76+.2*min(1.,x)),1.-smoothstep(eye-.018,eye+.012,x));
    mantle=mix(mantle,vec3(.15,.016,.047),.43*ga((x-.999)/.012));
    float inner=cut(r-radius,.59)*smoothstep(.15,2.5,radius);
    float halo=.35*ga((r-radius)/13.)+.22*ga((r-radius)/46.);
    float hot=.82*ga((r-radius)/3.2)*(.16+.51*light+.21*pulse);
    float wind=swallow*ga(r/91.)*(.24+.19*cos(3.*a+5.9*log(1.+r/29.)-age*.56));
    float alpha=power*clamp(halo+hot+wind,0.,.9);
    vec3 col=mix(vec3(.89,.008,.063),mantle,inner);
    // A very short corona reveals the complete form on contact.
    float reveal=bloom*(ga((r-radius)/15.)*.82+ga(r/110.)*.36);
    col=mix(col,vec3(1.,.23,.155),reveal*mix(1.,.25,inner));
    COLOR=vec4(col,max(inner,max(alpha,reveal)));
}
