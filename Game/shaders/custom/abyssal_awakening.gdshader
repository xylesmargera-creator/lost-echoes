shader_type canvas_item;
render_mode unshaded;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"

uniform sampler2D nether : hint_screen_texture, filter_linear, repeat_disable;
uniform float effect_scale = .50;

// t is measured from the instant the nova fires. All lengths are in
// 1280x720 map pixels, including the final size of the real island.
const vec3 lilac = vec3(.73,.37,1.);
const vec3 pearl = vec3(1.,.86,1.);
const vec3 ink = vec3(.055,.007,.13);
const vec3 plum = vec3(.34,.026,.64);
const vec3 blue = vec3(.16,.095,.85);

float fracture(float x) {
    // Piecewise linear displacement makes sharp changes of direction.
    float v = 0.;
    float amp = 19.;
    for(int j=0;j<5;j++) {
        float a=floor(x);
        v += amp*(mix(h2(vec2(a,13.)),h2(vec2(a+1.,13.)),fract(x))-.5);
        amp *= .53;
        x = x*2.35 + 17.;
    }
    return v;
}

// Separate depth planes of particles: first spiralling dust, then shards
// flung out of the tear. The angular cells travel with the flow.
vec3 fragments(vec2 p,float z,float seed,float k) {
    float r=length(p);
    float angle=atan(p.y,p.x+.0001);
    float reach=si(-1.04,-.05);
    float time=max(t,0.);
    float a=angle + seed + (.0035*r + reach*1.72)*si(.03,-.21) - time*.08;
    float id=floor((a+pi)*k/tau);
    float value0=mod(id,k);
    vec2 h=hash2(vec2(value0,seed));
    float angleTo=(id+.1+.8*h.x)*tau/k - pi;
    float pos=(46.+h.y*395.)*(1.-reach*.98);
    float burst=1.-exp(-time*(2.5+h.x*1.1));
    float length0=2.+(1.-h.x)*8.;
    if (t>=0.) {
        pos=28.+burst*(170.+h.y*497.)*z + time*23.;
        length0+=25.*exp(-time*5.);
    }
    vec2 q=vec2(r-pos, (a-angleTo)*r);
    float size=z*(.72+1.3*h.x);
    vec2 local=rot(.36*h.y+time*(.3+h.x)*5.)*q;
    float fly=si(.035,.36);
    float wide=mix(1.15,size*1.65,fly);
    vec2 uv=abs(mix(q,local,fly))/vec2(length0,wide);
    float shard=ramp(1.19,.62,uv.x+uv.y);
    float luster=gaus(length(q),3.6*z)*.43;
    float gleam=pow(.5+.5*cos(17.*t+seed*3.+h.y*26.),5.);
    vec3 shine=mix(violet,pearl,.18+h.y*.53+gleam*.27);
    float fade=si(-1.,-.66)*si(1.61,.39)*ramp(22.,91.,r)*(.78+.36*gleam);
    return fade*(shine*shard+lilac*luster+pearl*gleam*spark(q,10.)*.74);
}

vec3 storm(vec2 p,float r,vec2 axis) {
    float inrush=si(-1.05,-.10);
    float outburst=si(-.04,.5);
    float turn=.0038*r + .87*inrush - .49*outburst;
    vec2 q=rot(turn)*p;
    float dust=fbm(q*.009+vec2(-.37,.19)*t);
    vec2 warp=rot(dust*1.32)*q;
    float lace=fbm(warp*vec2(.008,.025)+vec2(.5,.4)*t);
    float mask=si(-1.05,-.51)*si(1.54,.34)*gaus(r,395.);
    vec3 cloud=(ink+plum*pow(lace,3.)*1.8+blue*pow(dust,4.))*mask;
    // Ribbons of nebula are stretched into the opening and released.
    float spin=atan(q.y,q.x+.001);
    float radius=344.-291.*inrush+423.*(1.-exp(-max(0.,t)*3.2));
    float stress=si(-1.05,-.36)*si(1.05,.14);
    for(int j=0;j<3;j++){
        float i=float(j);
        float arc=spin+2.0944*i+t*1.44;
        float fil=radius*(.92+i*.12)+59.*sin(arc)+24.*(dust-.5);
        float g=r-fil;
        float strength=pow(sat(.48+.52*cos(arc-.18)),3.)*stress;
        cloud+=strength*((plum*gaus(g,43.)+violet*heat(g,11.))*(.12+lace)+lilac*pulse(g,1.8)*.72);
    }
    float ray=dustNoise(axis*103.+1.8);
    float streams=pow(sat(ray),5.)+.26*pow(dustNoise(axis*27.),2.);
    cloud+=(lilac+blue)*streams*si(-.055,.03)*si(.82,.09)*gaus(r,491.)*1.17;
    return cloud;
}

// The original painted sprite appears through the two fronts of a serrated tear.
// The iris opens a fraction later, then the pupil constricts in the glare.
vec4 gaze(vec2 p,float scale) {
    vec2 uv=p/vec2(scale,scale*2./3.)+.5;
    vec4 art=texture(sprite0,uv);
    if(any(greaterThan(abs(uv-.5),vec2(.5))))return vec4(0.);
    float x=uv.x-.5;
    float y=uv.y-.495;
    float iris=length(vec2(x,y*.667));
    float pupilMask=ramp(.077,.037,iris);
    float squeeze=si(.25,.42)*si(.89,.46);
    vec2 narrow=uv+vec2(x*.49*squeeze*pupilMask,0.);
    art.rgb=mix(art.rgb,texture(sprite0,narrow).rgb,pupilMask);
    float height=.116*sqrt(sat(1.-pow(abs(x)/.155,2.)));
    float lid=abs(y-.018*si(.34,.14));
    float lidEdge=height*si(.13,.35);
    float skin=ramp(.151,.128,abs(x))*ramp(height+.004,height-.009,lid);
    float covered=ramp(lidEdge-.006,lidEdge+.002,lid)*skin;
    art.rgb=mix(art.rgb,ink+plum*.52*heat(lid-lidEdge,.009),covered*si(.38,.31));
    float halo=gaus(iris-.064,.018)*si(.16,.33)*si(.82,.38);
    art.rgb+=halo*vec3(.44,.19,.57);
    float edge=abs(y+.094*x+fracture(x*9.)*.002)-si(-.018,.244)*.565;
    art.a=ramp(edge-.014,edge+.014,0.)*(art.a<.03?0.:(art.a>.97?1.:art.a));
    art.rgb+=pearl*heat(edge,.012)*si(.235,.096);
    return art;
}

vec3 split_light(vec2 p,float r) {
    // A diagonal seam strikes out both ways. Shorter forks die away first.
    vec2 q=rot(.14)*p;
    float x=abs(q.x);
    float race=si(-.84,-.15);
    float reach=15.+race*318.+268.*si(-.02,.29);
    float cut=fracture(q.x*.026)+.038*q.x;
    float arc=pow(sat(1.-pow(x/reach,2.)),.75);
    float split=si(-.024,.28)*si(.89,.38);
    float dist=abs(q.y-cut)-arc*(5.+151.*split);
    float mask=si(-.89,-.61)*si(.82,.18)*ramp(reach,reach*.72,x);
    float filament=heat(dist,4.2)+pulse(dist,1.1);
    vec3 sparkLight=plum*heat(dist,24.)+lilac*filament*1.6;
    float fork=abs(dist - (x-94.)*.52 - fracture(q.x*.035+7.) - 6.*sin(x*.06));
    sparkLight+=ramp(88.,115.,x)*ramp(312.,143.,x)*(.9*lilac*heat(fork,2.)+violet*heat(fork,13.));
    float spike=si(-.64,-.36)*si(.18,-.045);
    sparkLight+=pearl*flare(q,132.)*spike;
    return sparkLight*mask;
}

void fragment() {
    vec2 pixel=UV*extent-at;
    float unit=clamp(min(extent.y/720.,extent.x/1110.),.65,1.55);
    // Keep the opening and shockwave around the island. The painted eye
    // uses unscaled pixels so that it still matches the final map sprite.
    float reach=effect_scale*mix(.72,1.,si(-.22,.23));
    vec2 p=pixel/(unit*reach);
    float r=length(p);
    float falloff=ramp(645.,435.,r);
    vec2 axis=p/max(.05,r);
    float charge=si(-1.05,-.17);
    float impact=si(-.022,.028)*si(.178,.038);
    float expansion=1.-exp(-3.65*max(t,0.));
    float ring=r-524.*expansion;
    float rift=si(-1.05,-.62)*si(1.63,.69);
    float pull=charge*si(.051,-.041)*gaus(r,295.);
    float shock=si(.0,.072)*si(1.05,.26);
    vec2 shift=axis*(18.*pull + 15.*shock*gaus(ring,32.));
    vec2 base_uv=SCREEN_UV+shift*(unit*reach*falloff)/extent;
    vec3 bg=texture(nether,base_uv).rgb;
    float darkness=rift*(.26+.26*falloff);
    vec3 c=bg*(1.-darkness);
    vec3 field=storm(p,r,axis);
    float angle=atan(p.y,p.x+.0001);
    float crest=ring+(6.*sin(angle*11.+t*7.)+12.*sin(angle*3.))*expansion;
    float broken=dustNoise(axis*11.-t);
    field+=shock*(.33+.67*broken)*(blue*gaus(crest,56.)+lilac*heat(crest,7.)+pearl*pulse(crest,1.8));
    field+=shock*plum*gaus(crest+59.,37.)*.77;
    field+=split_light(p,r);
    field+=fragments(p,.78,11.,113.)+fragments(p,1.16,18.,61.);
    field+=plum*gaus(r,172.)*si(-.84,-.12)*si(1.4,.51);
    c=lit(c,field*falloff);
    // Keep the eye luminous and the sclera black-violet as the light recedes.
    float settle=si(.63,1.365);
    float swell=1.30+1.00*si(-.03,.245)-.30*si(.245,.63);
    float width=mix(min(swell*loc.y*1.5,643.*unit),loc.y*1.5,settle);
    vec4 eye=gaze(pixel,width);
    c=lay(c,eye,si(-.03,.056));
    c=lit(c,impact*falloff*(pearl*gaus(r,124.)*1.65+lilac*gaus(r,407.)*.67+pearl*flare(p,568.)));
    float gleam=si(.265,.356)*si(.60,.356);
    c=lit(c,gleam*(lilac*gaus(r,94.)*.25+pearl*heat(length(p/vec2(1.,.017)),92.)*.67));
    COLOR=vec4(clamp(c,vec3(0.),vec3(1.)),si(-1.05,-.965)*si(1.575,1.375));
}
