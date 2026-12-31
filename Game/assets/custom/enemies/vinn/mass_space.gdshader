shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D distance_glass: hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 viewport;
uniform vec2 center;
uniform float unit_px;
uniform float radius;
uniform float mass;
uniform float consumed;
uniform float age;
uniform float spin_time;
uniform float blue_shift;
uniform float ingest;
uniform float burst;
uniform float surge;

float pulse(float d,float sharp){return exp2(-abs(d)*sharp);}
vec3 plasma(float e){
    return vec3(1.,.026,.061)*e+vec3(.45,.19,.075)*e*e+vec3(.07,.16,.12)*max(0.,e-1.6);
}

mat2 turn(float a){float c=cos(a),s=sin(a);return mat2(vec2(c,s),vec2(-s,c));}
float ga(float x){return exp(-x*x);}
float hash(vec2 p){
    vec3 v=fract(p.xyx*vec3(.1031,.1030,.0973));
    v+=dot(v,v.yzx+33.33);
    return fract((v.x+v.y)*v.z);
}
float noise(vec2 p){
    vec2 i=floor(p),u=fract(p);
    u=u*u*(3.-2.*u);
    return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+1.),u.x),u.y);
}
float stream(vec2 p){
    return .57*noise(p)+.28*noise(p*2.35+6.4)+.15*noise(p*5.1-9.2);
}
// Tapered, asymmetric cuts like the smaller orb in horizon.gdshader.
float coil(float a,float x,float start,float span,float r0,float r1,float thickness){
    float t=clamp(mod(a-start,6.2831853)/span,0.,1.);
    float shape=sin(t*3.141592);
    float line=mix(r0,r1,t*(.61+.39*t));
    float edge=abs(x-line)-thickness*shape;
    return (1.-smoothstep(-.004,.004,edge))*smoothstep(.0,.08,shape);
}

void fragment(){
    vec2 p=(SCREEN_UV*viewport-center)/max(unit_px,.001);
    float d=max(.001,length(p));
    vec2 n=p/d;
    float a=atan(p.y,p.x+.0001);
    float x=d/max(1.,radius);
    vec3 c=vec3(.005,.002,.013);
    // Trace an inward spiral to the actual edge of the moving painting.
    // Once the last piece has passed the rim no scenery is sampled.
    if(consumed<1.){
        float lens=1./(1.+d*d*.000005);
        float pull=smoothstep(.0,1.,consumed);
        float spin=pow(consumed,.74);
        float twist=spin*(.38+6.6*lens)+.13*burst*lens*mass;
        float rip=stream(n*8.+vec2(0.004*d,age*.48))-.5;
        float sc=1.-pull*(.75+.15*rip);
        vec2 src=turn(twist+.29*rip*consumed)*p/max(.06,sc);
        src*=1.+lens*consumed*(.31+.47*burst);
        vec2 uv=(center+src*unit_px)/viewport;
        // A collapsing, frayed spiral reaches across the whole screen.
        // Sample beyond the four edge texels only on the trailing ribbons.
        float wind=a+twist*.87+1.9*log(1.+d*.0026);
        float braid=.14*sin(3.*wind)+.084*sin(7.*wind+1.62)+.48*rip;
        float front=length(max(center,viewport-center))/max(unit_px,.001);
        float limit=mix(front*1.08,0.,pow(consumed,.97));
        float fray=d-limit*(1.+braid*4.*consumed*(1.-consumed));
        float outside=smoothstep(-54.,4.,fray);
        float rim=ga((fray+16.)/24.)*smoothstep(.10,.53,consumed);
        float boundary=max(abs(uv.x-.5),abs(uv.y-.5));
        vec2 tap=1.-abs(mod(uv,vec2(2.))-1.);
        vec3 scene=texture(distance_glass,tap).rgb;
        scene*=vec3(1.+.61*consumed,1.-.56*consumed,1.-.47*consumed);
        scene*=1.-.66*smoothstep(.46,.79,boundary)*smoothstep(.02,.43,consumed);
        float sweep=ga((d-(age-.35)*1280.)*.014)*mass;
        c=mix(c,scene,(1.-outside)*(1.-smoothstep(.9,1.,consumed)));
        c+=vec3(.66,.039,.087)*(rim*.76+sweep*.23)*(1.-consumed);
    }
    if(mass>.0001){
        float lower=smoothstep(-.59,1.,n.y+.23*n.x);
        float flare=.5+.5*cos(age*2.62);
        vec2 bent=turn(1.34*log(max(.3,x))+.21*spin_time)*n;
        float streak=stream(bent*7.4+vec2(3.9*x+spin_time*.64,.7*x));
        float mist=stream(bent*20.+vec2(6.*x+spin_time,spin_time*.43));
        float curl=streak*.67+.33*mist;
        float seam=.014*sin(a*5.+spin_time*.86+x*4.)+.009*cos(a*9.-spin_time*1.1)+.027*(curl-.5);
        float warp=x+seam;
        float pressure=.88+.16*flare+.34*ingest+.4*burst+.27*surge;
        // The torn background leaves a moving halo of backlit dust.
        // Lock the atmosphere to stage units while the aperture opens.
        float r=d/280.;
        vec2 orbit=turn(1.59*log(1.+r)+spin_time*.046)*n;
        vec2 clouds=orbit*(2.9+r*.46)+vec2(1.7*r+spin_time*.092,.19*r);
        float billow=stream(clouds+.54*stream(clouds*3.1));
        float lace=stream(clouds*vec2(5.,9.)+.36*billow);
        float plume=smoothstep(.33,.85,billow*.71+.29*lace);
        float flow=sin(5.*a+9.*log(r+.36)+spin_time*.4+1.9*billow);
        vec3 smoke=mix(vec3(.066,.029,.092),vec3(.205,.116,.255),plume);
        smoke+=vec3(.32,.021,.065)*plume*(.57+.43*flow);
        smoke+=vec3(.087,.009,.043)*lace*lace;
        c+=smoke*consumed*(.93+.4*burst+.21*surge);
        vec2 plane=turn(.154+.021*sin(age*.61))*p/max(radius,.01);
        float dx=plane.x;
        float bend=1./(1.+1.47*dx*dx);
        float back=plane.y+1.16*bend;
        float underside=plane.y-.96*bend;
        float front_sheet=plane.y-.416/(1.+.49*dx*dx);
        float envelope=1.-smoothstep(1.11,4.35,x);
        float belt=pulse(back,5.1)+.52*pulse(underside,6.1);
        float fall=pulse(x-1.13,1.83);
        float vapour=(.14+1.13*curl*curl)*fall+(.09+.65*curl)*belt;
        c+=plasma(vapour*pressure*envelope*mass*.79);
        // Two expanding wavefronts share the hits in the release sample.
        float wave=pulse(d-age*1520.,.019)+pulse(d-250.-(age-.72)*1420.,.023);
        c+=vec3(1.,.13,.14)*wave*mass*(.27+.54*curl);
        vec3 red=vec3(1.,.017,.082);
        // Retain the orb's broken red arcs around the distal rim.
        float corona=ga((warp-1.)/.22);
        float veil=exp2(-max(x-1.,0.)*2.7);
        float fume=veil*(.085+.54*curl*curl+.045*flare);
        float rim=ga((warp-1.026)/.037);
        float turbulence=ga((warp-1.14+.27*(curl-.45))/.067);
        float fronts=ga((warp-1.28+.28*(curl-.48))/.028);
        float glow=fume+corona*(.18+.26*lower)+rim*(.34+.5*lower)
                     +turbulence*(.055+.42*curl*curl)+fronts*.11;
        c+=mass*pressure*(red*glow*.77+vec3(.062,.019,.067)*veil);
        if(x<1.02){
            // Blue-black upper mantle, red underside, hard almost black core.
            float slow=.16*sin(spin_time*.72);
            float light=.49*lower+.54*lower*lower;
            vec3 shell=mix(vec3(.048,.028,.083),vec3(.144,.060,.155),ga((x-.55)/.43));
            shell=mix(shell,vec3(.29,.012,.061),clamp(.95*light+.16*n.x,0.,1.));
            shell+=vec3(.35,.009,.025)*light*pow(x,2.55);
            float crescent=coil(a,warp,.73+slow,1.93,.655,1.035,.059);
            float cuts=coil(a,warp,.12+slow,.99,.9,.57,.018)
                      +coil(a,warp,2.38+slow,1.38,.565,.965,.016);
            float arcs=coil(a,warp,3.98+slow,1.51,.61,.985,.014)
                      +coil(a,warp,.57-slow,1.37,.82,1.04,.008);
            float tint=.67+.19*sin(3.*a+spin_time*1.77)+.31*ingest;
            shell+=red*(.18*ga((warp-.84)/.14)*lower+.19*(curl-.42)*x*x);
            shell+=red*pressure*(.23*ga((warp-.929)/.069)*tint+.18*ga((x-.991)/.012));
            shell=mix(shell,red,clamp((crescent+.84*cuts+.48*arcs)*(.47+.46*lower+.24*ingest),0.,1.));
            float eye=.663-.023*ingest-.013*flare;
            float fringe=ga((x-eye-.016)/.032);
            shell+=vec3(.47,.007,.057)*fringe*(.21+lower*.47);
            shell=mix(vec3(.006,.003,.017)+vec3(.027,.009,.026)*ga((x-eye)/.15),
                      shell,smoothstep(eye-.006,eye+.013,x));
            c=mix(c,shell,1.-smoothstep(.987,1.006,x));
        }
        float photon=pulse(x-.995-.009*(mist-.45),82.)*1.64+.41*pulse(x-1.015,21.);
        c+=plasma(photon*mass*pressure*(.78+.45*curl));
        // A thin inclined disk passes in front of the sphere. The bright
        // lanes rotate at different speeds, with room for an unlit core.
        float lane=front_sheet*(1.+.36*bend);
        float cutoff=1.-smoothstep(.7,4.14,abs(dx));
        float speed=spin_time*1.67;
        vec2 gas=vec2(dx*1.24+speed*.84+length(vec2(dx,front_sheet*4.))*.65,
                      lane*35.+speed+2.7*sin(dx*1.35+spin_time*.48));
        float grit=stream(gas+noise(gas*.31)*2.);
        float gaslight=(.12+grit*grit*1.81)*pulse(lane,.4+8.9/(1.+.37*abs(dx)));
        float shine=.69*pulse(lane-.044*sin(dx*3.+spin_time*.63),52.);
        float thread=.29*pulse(lane+.107+.017*cos(dx*4.-spin_time),74.);
        float sheet=(gaslight+(shine+thread)*(.41+grit))*cutoff;
        float intensity=(.91+.12*sin(age*2.)+.65*burst+.21*surge+.22*ingest)*mass;
        c+=plasma(sheet*intensity*1.34);
        c+=vec3(1.,.042,.016)*mass*(.15+.73*burst)*pulse(front_sheet,13.)*cutoff;
    }
    // Remap only the consumed sky. Fade this out with the field so that
    // the original Mirror colors return even if Vinn dies in blue.
    vec3 cold=vec3(.024*c.r+.39*c.b+.13*c.g,
                   .117*c.r+.94*c.g+.13*c.b,
                   .92*c.r+.77*c.b+.075*c.g);
    COLOR=vec4(mix(c,cold,blue_shift*consumed),1.);
}
