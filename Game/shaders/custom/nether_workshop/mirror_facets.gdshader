shader_type canvas_item;
render_mode unshaded;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"

// Each triangle receives the same rest pivot at its three vertices.
// UV carries the original paint. A pivot past the atlas marks loose glass.
uniform float span=148.;
varying vec3 bary;
varying vec3 normal3;
varying vec4 flight;
varying vec3 shard;
varying vec2 reflection;

vec3 tumble(vec3 v,vec3 angles) {
    v.yz=rot(angles.x)*v.yz;
    v.xz=rot(angles.y)*v.xz;
    v.xy=rot(angles.z)*v.xy;
    return v;
}

void vertex(){
    int corner=VERTEX_ID%3;
    bary=vec3(corner==0?1.:0.,corner==1?1.:0.,corner==2?1.:0.);
    vec2 pivot=VERTEX;
    bool loose=pivot.x>1.;
    vec2 h=hash2(pivot*247.+vec2(13.,52.));
    vec2 k=hash2(pivot.yx*421.+9.);
    vec2 center=pivot-.5;
    float rush=bell(2.345,2.426,2.64);
    float dim=si(3.43,2.79);
    float size=span*mix(aux,1.,si(2.91,3.44));
    vec3 spin;
    vec2 pos;
    vec3 v;
    float move=1.;
    float opacity=1.;
    float depth=0.;
    float slam=0.;
    if(loose){
        // Two separate blows. The first spits out slivers which stall and
        // get pulled back. The last sheds splinters under gravity.
        bool late=mod(pivot.x,3.)<1.;
        float start=(late?2.395:.915)+k.y*.11;
        float age=max(0.,t-start);
        float release=1.-exp(-age*(late?5.7:7.8));
        float pull=late?0.:si(1.76+ .23*h.y,2.35);
        vec2 speed=dir(tau*h.y);
        vec2 outward=vec2(speed.x*1.05,speed.y*.71);
        pos=outward*(.19+(.32+.45*h.x)*release)*(1.-pull);
        pos.y+=late?age*age*.93-.33*age:.105*age*age-.13*age;
        pos.x+=(k.x-.5)*age*.21;
        spin=vec3(k.x*3.+age*4.3,k.y+age*(4.+4.1*h.y),tau*h.y+(k.y-.5)*age*5.);
        float blade=.045+pow(k.x,2.)*.18;
        v=tumble(vec3(UV*blade,0.),spin);
        depth=(k.x-.4)*.35;
        opacity=ramp(.0,.05,age)*(late?ramp(.95,.36,age):si(2.37,2.09));
    }else{
        // A running break along the diagonal. Long, edge-on reflections
        // hang for a beat, then the lower ledge pulls the other panes in.
        float bias=sat(.51+center.y*.93+center.x*.36);
        float start=.875+.108*bias+.068*h.y;
        float age=max(0.,t-start);
        float burst=1.-exp(-age*(6.3+3.*k.y));
        float pause=si(1.27,1.98);
        float finish=2.415-.28*bias-.13*k.y;
        float fall=ramp(1.72-.19*bias+.19*k.x,finish,t);
        move=1.-fall*fall;
        slam=gaus(t-finish,.047);
        vec2 away=normalize(center+vec2(.31,-.27)*(h.y-.5)+.01);
        vec2 shear=vec2(-away.y,away.x);
        vec2 throw0=away*(.08+.35*h.x)*vec2(1.19,.94)+shear*(k.x-.5)*.32;
        vec2 suspended=center+throw0*burst+vec2(.032*(k.y-.5),-.079)*pause;
        suspended+=shear*(.16*(1.-burst)+.041*age)*(h.y-.51);
        pos=mix(center,suspended,move);
        pos.y+=.045*move*age*age;
        vec3 axis=vec3(h.x-.47,k.y-.51,k.x-.47);
        spin=axis*(4.75*burst+age*1.24)*move;
        spin.z+=move*fall*(h.y-.48)*1.17;
        depth=(k.y-.41)*.53*burst*move;
        v=tumble(vec3(UV-pivot,0.),spin);
        opacity=ramp(-.042,.035,t-start);
        pos+=move*(1.-burst)*vec2(.022,-.032);
        pos+=center*(.018*rush-.032*bell(2.38,2.405,2.478));
    }
    vec3 n=tumble(vec3(0.,0.,1.),spin);
    normal3=n;
    vec2 projected=(pos+v.xy)/(1.-.52*(v.z+depth));
    VERTEX=projected*size;
    reflection=vec2(.51,.52)+projected*vec2(.61,.76)+n.xy*.24;
    flight=vec4(move,opacity,slam,dim);
    shard=vec3(h,loose?1.:0.);
    COLOR=vec4(1.);
}

void fragment(){
    vec3 metres=bary/max(fwidth(bary),vec3(.00001));
    float d=min(metres.x,min(metres.y,metres.z));
    float rim=1.-smoothstep(.15,1.17,d);
    float inner=heat(d,3.);
    vec4 paint=texture(TEXTURE,UV);
    vec3 reflected=texture(sprite1,clamp(reflection,vec2(.01),vec2(.99))).rgb;
    float away=flight.x;
    float lock=bell(2.359,2.42,2.66);
    vec3 n=normal3;
    float glancing=pow(1.-abs(n.z),2.);
    float plane=abs(dot(n,normalize(vec3(-.57,-.39,.72))));
    float silver=pow(plane,15.);
    float darkSide=smoothstep(-.04,.18,n.z);
    float edgeLight=clamp(.19+.62*abs(n.y)+.41*silver+.36*glancing,.14,1.);
    float breakLight=gaus(t-.986,.062);
    vec3 cold=vec3(.51,.61,.695);
    vec3 wine=vec3(.65,.069,.042);
    vec3 reflectedGlass=reflected*(.64+.81*darkSide)+vec3(.008,.015,.022);
    reflectedGlass+=cold*(.16*silver+.081*glancing);
    vec3 raw=paint.rgb;
    float alpha=paint.a<.03?0.:(paint.a>.97?1.:paint.a);
    // Keep black facets solid during the break, including pieces which
    // will leave negative space between the three reflected worlds.
    if(shard.z>.5){
        raw=reflectedGlass*.47+(cold*edgeLight+wine*lock*.68)*rim*.82;
        alpha=1.;
    }else{
        float sweep=gaus(t-2.59-(UV.x-.5)*.36,.083);
        float shadow=si(.74,1.25)*si(3.31,2.33);
        vec3 under=paint.rgb*vec3(.79,.81,.94)+reflectedGlass*.24;
        under+=wine*pow(sat(paint.r-paint.b*.75),.7)*.53;
        raw=mix(raw,under,shadow);
        raw=mix(raw,reflectedGlass,away*(.56+.44*(1.-darkSide)));
        float showGlass=away*si(2.38,1.90);
        alpha=mix(alpha,1.,showGlass);
        float coldRim=away*edgeLight*(.59+.42*shard.y)+.12*shadow+.57*breakLight;
        float heatEdge=(.48*flight.z+lock*(.83+.47*shard.x)+.31*sweep);
        raw+=cold*(rim+.18*inner)*coldRim+wine*(rim+.27*inner)*heatEdge;
        raw+=lock*(.05+.12*shard.x)*wine+.10*sweep*cold;
        raw*=1.-.29*bell(2.25,2.349,2.40);
    }
    COLOR=vec4(clamp(raw,vec3(0.),vec3(1.)),alpha*flight.y);
}
