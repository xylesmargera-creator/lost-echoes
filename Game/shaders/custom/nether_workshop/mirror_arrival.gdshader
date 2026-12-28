shader_type canvas_item;
render_mode unshaded;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"

// The live map is broken along the same lines as the reflections. Only a
// bounded patch of the Nether is sampled. No camera movement is required.
uniform sampler2D pane : hint_screen_texture, filter_linear, repeat_disable;
const vec3 rimLight=vec3(.62,.67,.72);
const vec3 iron=vec3(.19,.235,.30);
const vec3 rust=vec3(.68,.075,.033);
const vec3 blood=vec3(.26,.014,.006);

float fissure(float x,float seed) {
    // Piecewise linear cut with long flats changing direction at the joins.
    float p=x*.024;
    float a=14.;
    float d=0.;
    for(int i=0;i<4;i++){
        float f=floor(p);
        d+=a*(mix(h2(vec2(f,seed)),h2(vec2(f+1.,seed)),fract(p))-.5);
        a*=.46;
        p=p*2.7+24.;
    }
    return d;
}

vec3 split(vec2 q,float index) {
    // A main break with two unequal, crooked hairline offshoots.
    float seed=5.45*index+89.;
    vec2 h=hash2(vec2(index,69.));
    float angle=index*.7854-.38+(h.x-.5)*.49;
    vec2 p=rot(-angle)*q;
    float longCut=mod(index,4.)<.1?1.:0.;
    float start=mix(.40+.22*h.y,.255,longCut);
    float run=si(start,start+.26);
    float reach=(169.+87.*h.x+58.*longCut)*run;
    float x=p.x;
    float y=p.y-fissure(x,seed)*ramp(0.,24.,x);
    float distance0=abs(y);
    float weight=ramp(-1.,8.,x)*ramp(reach,reach*.55,x);
    float reveal=si(start,start+.065)*si(3.21,2.52);
    float lip=(1.+.64*longCut)*weight*(1.+si(.75,.926)*2.5+bell(2.36,2.41,2.78)*1.6);
    float edge=abs(y)-lip;
    float shine=heat(edge,1.52)*(.18+.65*step(0.,y));
    float black=ramp(lip+1.,lip-.6,distance0);
    float fork=abs(y-(x-42.)*(h.y<.5?-.67:.54)+fissure(x,seed+21.)*.58);
    float chip=abs(y+(x-113.)*(.46+h.x*.37)+fissure(x,seed+1.)*.61);
    float branches=heat(fork,1.18)*ramp(41.,51.,x)*ramp(143.,83.,x)
                  +heat(chip,.85)*ramp(115.,119.,x)*ramp(224.,136.,x);
    float tip=gaus(x-reach*.79,33.)*gaus(y,13.);
    float spark0=bell(start,start+.14,start+.36);
    return reveal*vec3(weight*black,
        weight*(.32+.63*spark0)*(shine+.67*branches)+.34*tip*spark0,
        weight*(heat(edge,7.)+branches*.43)*(.35+spark0));
}

// Signed separation from a Voronoi boundary and a stable tilt for each plate.
vec3 plates(vec2 p) {
    vec2 base=floor(p);
    vec2 uv=fract(p);
    float first=10.,second=10.;
    vec2 id=vec2(0.);
    for(int y=-1;y<=1;y++) for(int x=-1;x<=1;x++){
        vec2 g=vec2(float(x),float(y));
        vec2 h=hash2(base+g);
        vec2 v=g-uv+.08+.84*h;
        float d=dot(v,v);
        if(d<first){second=first;first=d;id=h;}
        else if(d<second)second=d;
    }
    return vec3(sqrt(second)-sqrt(first),id-.5);
}

void fragment() {
    vec2 pixel=UV*extent-at;
    float unit=clamp(loc.x*aux/312.,.54,1.14);
    vec2 q=pixel/unit;
    float r=length(q);
    float keep=ramp(398.,288.,r);
    float emerge=si(.0,.41);
    float end=si(3.61,2.81);
    float snap=bell(.835,.952,1.17);
    float crush=bell(2.359,2.42,2.635);
    float torn=si(.24,.91)*si(3.25,2.29);
    float strain=si(.08,.72)*si(2.98,2.26);
    vec2 u=rot(.46)*q;
    // The cleft starts as a single steep black cut. Splits travel beyond
    // the faces in both directions as the glass comes under pressure.
    float gouge=u.x+.13*u.y-fissure(u.y,32.);
    float height=286.*si(.08,.51);
    float stripe=ramp(height,height*.25,abs(u.y))*si(.087,.25)*si(2.97,2.5);
    float width=1.3+si(.42,.91)*(5.+21.*ramp(215.,30.,abs(u.y)));
    float cut=abs(gouge)-width;
    vec3 cracks=vec3(0.);
    for(int a=0;a<8;a++)cracks=max(cracks,split(q,float(a)));
    cracks.x=max(cracks.x,ramp(1.4,-.54,cut)*stripe);
    cracks.y+=heat(cut,1.28)*stripe*(.46+.33*sign(gouge));
    cracks.z+=heat(cut,6.)*stripe;
    vec2 w=vec2((u.x+u.y*.41)/87.,u.y/54.);
    vec3 face=plates(w+vec2(.34,.81));
    float d=face.x;
    float strength=si(.16,.794)*si(3.24,2.39);
    float spread=1.-ramp(54.,222.+64.*face.y,r);
    float shell=spread*strength;
    float broken=bell(.57,.905,1.41)+crush*.71;
    float ridge=heat(d,.032)*shell;
    vec2 deflect=face.yz*shell*(17.+snap*49.+crush*38.);
    deflect+=vec2(.87,-.49)*stripe*sign(gouge)*gaus(cut,38.)*strain*8.;
    vec3 backdrop=texture(pane,SCREEN_UV+deflect*SCREEN_PIXEL_SIZE*unit).rgb;
    // Planes of red castle and iron architecture show through in pieces
    // before being torn apart. The reflection never identifies the encounter.
    vec2 sample_uv=.5+q/vec2(465.,326.)+face.yz*(.048+.12*snap)+vec2(.028*t,-.036*t);
    vec3 picture=texture(sprite1,clamp(sample_uv,vec2(.006),vec2(.994))).rgb;
    vec2 airPos=rot(-.26)*q;
    float soot=fbm(airPos*vec2(.011,.005)+vec2(.18,-.34)*t);
    float fold=fbm(vec2(.006*airPos.x+.55*soot,.023*airPos.y+.75*soot+.54*t));
    float hollow=gaus(r,207.)*(.32+soot);
    float dusk=emerge*(.18+.68*gaus(r,255.));
    vec3 c=backdrop*(1.-dusk);
    c+=iron*gaus(r,178.)*(.09+.38*fold)*emerge;
    float coat=(.17+.77*bell(.22,.772,1.21))*shell;
    vec3 polished=picture*(.88+.66*face.y)+vec3(.016,.017,.024);
    c=mix(c,polished,sat(coat));
    c+=ridge*rimLight*(.12+.25*face.z+.28*broken);
    c*=1.-.86*cracks.x;
    float coals=pow(sat(.12+fold*.75+.41*soot),3.);
    float flare0=bell(.47,.98,1.71)+.64*bell(1.81,2.36,2.96);
    float smoke=gaus(length(airPos*vec2(.76,1.12)),183.);
    c+=blood*coals*smoke*(torn+1.37*flare0);
    c+=rimLight*cracks.y*(.83+.33*snap)+rust*cracks.z*(.44*strain+crush+snap);
    c+=rust*gaus(gouge,31.)*stripe*(.52*strain+snap+.50*crush);
    // Brief loss of light, then a kick through the broken panes. No halo.
    c*=1.-.73*bell(2.20,2.353,2.41);
    c+=hollow*(iron*(.7+face.y)*snap+rust*(.34+coals*.94)*crush);
    c+=rust*ridge*(.28+coals)*(crush+snap);
    COLOR=vec4(clamp(c,vec3(0.),vec3(1.)),keep*end*si(0.,.11));
}
