// The four rosters use the study's drawing units and a twelve-second local clock.
shader_type canvas_item;
render_mode unshaded;
uniform int actor_id;
uniform float seconds;
uniform vec2 design_size;
varying vec4 tint;
varying float shading;
varying float trail;

float w(float n,float lag){return sin(TAU*n*(seconds-lag)/12.);}
float g(float center,float spread){float a=(mod(seconds-center+6.,12.)-6.)/spread;return exp(-.5*a*a);}
float r(float a,float b,float v){float k=clamp((v-a)/(b-a),0.,1.);return k*k*(3.-2.*k);}
float band(float a,float b,float c,float d,float x){return r(a,b,x)*r(d,c,x);}
float disk(vec2 p,float x,float y,float a,float b){vec2 k=(p-vec2(x,y))/vec2(a,b);return exp(-dot(k,k));}
vec2 rot(vec2 p,float d){float q=radians(d);return vec2(cos(q)*p.x-sin(q)*p.y,sin(q)*p.x+cos(q)*p.y);}
void pivot(inout vec2 p,float k,float x,float y,float d){
    vec2 h=vec2(x,y);
    p=mix(p,h+rot(p-h,d),k);
}
void lock_to(inout vec2 p,vec2 origin,float k,vec2 pivotPoint,float d,vec2 shift){
    p=mix(p,pivotPoint+rot(origin-pivotPoint,d)+shift,k);
}
void push(inout vec2 p,float k,float x,float y){p+=k*vec2(x,y);}

// Crystalline plates settle in a travelling wave from the forehead to the tail.
vec3 shardling(vec2 v,float z){
    float x=v.x,y=v.y,t=seconds*TAU/12.;
    vec2 p=v;
    float breath=w(5.,.16)+.16*w(10.,.06), drift=w(3.,.94);
    float prick=g(2.1,.38)+.76*g(7.23,.51)+.38*g(9.3,.28);
    float drop=g(3.16,.52)+.82*g(8.68,.74);
    float torso=r(483.,338.,y);
    float head=r(392.,263.,x)*r(434.,357.,y);
    float fin=r(262.,81.,y);
    float tail=r(539.,729.,x)*r(482.,394.,y);
    pivot(p,head,302.,355.,2.4*breath+4.7*prick-3.1*drop);
    push(p,head,-6.2*drop,2.8*drift);
    pivot(p,torso,412.,411.,1.35*drift);
    push(p,torso,-5.7*drift+3.4*prick,-7.7*breath-8.3*prick+7.5*drop);
    push(p,fin,5.*sin(4.*t-x*.013)+7.*prick,-4.2*sin(5.*t-x*.016));
    push(p,tail,3.*drift-5.3*prick,9.*w(5.,.62)+11.2*drop);
    push(p,band(245.,339.,422.,477.,x)*r(479.,410.,y)*r(330.,414.,y),2.6*breath,1.2*drift);
    return vec3(p,.043*head*prick+.05*fin*sin(5.*t-x*.023));
}

// The fore-scythes fold at different times. Both sensory filaments trail the head.
vec3 mantis(vec2 v,float z){
    float x=v.x,y=v.y,t=seconds*TAU/12.;
    vec2 p=v;
    float b=w(4.,.3),s=w(2.,.8), test=g(2.9,.61)+.8*g(8.58,.59);
    float twitch=g(4.41,.2)-.42*g(4.73,.19)+.78*g(10.21,.19);
    float torso=r(491.,265.,y);
    float scalp=r(239.,128.,y)*r(369.,255.,x);
    float blade=r(221.,290.,y);
    float nearScythe=z==1. ? r(266.,225.,x)*r(381.,315.,y)*blade : 0.;
    float farScythe=z==2. ? r(191.,126.,x)*r(234.,307.,y) : 0.;
    float antenna=r(242.,450.,x)*r(162.,81.,y);
    float abdomen=r(441.,651.,x)*r(466.,377.,y);
    pivot(p,farScythe,127.,162.,3.8*w(3.,.61)-5.8*test-2.7*twitch);
    pivot(p,nearScythe,208.,198.,3.7*w(3.,1.17)+4.8*test+2.9*twitch);
    push(p,nearScythe,-4.*s,-6.2*test);
    pivot(p,scalp,242.,135.,3.*b-5.*test+4.1*twitch);
    push(p,scalp,3.*s-6.*test,4.2*test-1.6*b);
    push(p,antenna,5.*sin(4.*t-.008*x),10.*sin(5.*t-.011*x)+11.*test-6.*twitch);
    pivot(p,abdomen,473.,311.,-3.*w(3.,.11)+2.5*test-1.7*s);
    push(p,torso,8.*s+3.*b-6.2*test,5.1*b+3.9*test);
    pivot(p,torso,356.,307.,1.5*b+1.1*s);
    return vec3(p,.056*b*nearScythe-.064*b*farScythe+.043*abdomen*s);
}

// The suspended web takes load between the raised knee and the mandibles.
vec3 weaver(vec2 v,float z){
    vec2 p=v;float x=v.x,y=v.y;
    float b=w(5.,.61), s=w(3.,.46),pull=g(1.97,.45)+g(7.74,.47);
    float pluck=g(2.49,.12)-.59*g(2.75,.14)+g(8.31,.13)-.6*g(8.54,.15);
    float web=band(100.,154.,229.,279.,x)*band(226.,268.,354.,386.,y);
    float front=band(21.,83.,133.,221.,x)*band(98.,174.,257.,353.,y);
    float sac=r(324.,476.,x)*r(730.,648.,x)*r(348.,225.,y);
    float face=band(185.,262.,340.,398.,x)*r(358.,286.,y);
    float joint=band(303.,387.,438.,497.,x)*r(376.,254.,y);
    push(p,r(352.,233.,y),4.6*s-2.6*pull,-5.6*b+3.2*pull);
    push(p,sac,3.7*b,-5.*w(4.,1.)-3.5*pull);
    push(p,front,-5.8*pull-3.6*b,-6.*pull+3.3*s);
    push(p,joint,4.2*w(5.,.98)+3.6*pull,-4.*s);
    pivot(p,face,310.,264.,2.4*s-4.1*pull+1.9*pluck);
    push(p,web,3.*w(6.,.5)-3.4*pull,-7.7*pull+4.*pluck+2.2*w(7.,.74));
    push(p,band(284.,346.,430.,477.,x)*band(267.,292.,326.,352.,y),-1.9*b,2.4*pull);
    return vec3(p,.062*sac*b+.057*face*pull);
}

vec3 pilgrim(vec2 v,float z){
    float x=v.x,y=v.y,t=seconds*TAU/12.;vec2 p=v;
    float b=w(3.,.31)+.17*w(6.,.21),s=w(2.,.94);
    float lean=g(3.03,.82)+.72*g(8.68,.96);
    float gust=g(4.2,.87)+.64*g(9.6,.68);
    float body=r(615.,344.,y);
    float hood=r(352.,247.,x)*r(301.,192.,y);
    float silk=r(416.,569.,x)*r(603.,499.,y);
    float fray=band(315.,395.,428.,476.,x)*band(379.,463.,582.,642.,y);
    float wrist=band(285.,325.,380.,429.,x)*band(221.,268.,310.,360.,y);
    float stick=max(r(183.,125.,x)*r(315.,214.,y),r(62.,18.,abs(x-126.-.332*(y-296.)))*r(677.,658.,y));
    stick=max(stick,r(97.,34.,length(v-vec2(128.,299.))));
    stick=max(stick,r(61.,14.,length(v-vec2(246.,659.))));
    stick=max(stick,r(190.,123.,x)*r(300.,195.,y));
    pivot(p,body,337.,421.,-1.47*s-1.82*lean);
    push(p,body,-4.4*lean+3.*s,-8.6*b+9.4*lean);
    pivot(p,hood,259.,227.,1.81*b-4.1*lean);
    push(p,wrist,2.1*b,-4.32*w(3.,.62));
    push(p,silk,9.*sin(t*3.-.022*x-.011*y)+12.*gust,15.2*sin(4.*t-.011*x-.018*y)-13.*gust);
    push(p,fray,7.8*sin(t*4.-.019*y)+8.4*gust,3.1*s);
    push(p,band(179.,210.,252.,282.,x)*band(320.,372.,414.,464.,y),6.*w(5.,.3),4.*s);
    lock_to(p,v,stick,vec2(246.,659.),.88*s-.64*b-1.38*lean,vec2(0.));
    return vec3(p,.066*silk*s-.053*hood*lean);
}

// The arm clusters and hanging keel are levitating pieces, with no connective skin.
vec3 colossus(vec2 v,float z){
    float x=v.x,y=v.y;vec2 p=v;
    float b=w(3.,.41),s=w(2.,.23), rise=g(3.27,.85)+.87*g(9.01,.68);
    float answer=g(4.13,.77)+.71*g(9.84,.79);
    float head=r(154.,94.,y)*band(272.,333.,422.,471.,x);
    float left=z==1. ? r(307.,388.,y) : 0.;
    float right=z==2. ? r(292.,373.,y) : 0.;
    float keel=z==3. ? r(449.,507.,y) : 0.;
    float shoulder=r(306.,208.,y)*r(75.,218.,abs(x-368.));
    pivot(p,left,201.,313.,5.5*w(3.,.81)-4.5*rise);
    pivot(p,right,641.,314.,-5.75*w(3.,1.28)+5.41*answer);
    push(p,left,8.*s,18.*w(3.,1.91)-20.*rise+9.*answer);
    push(p,right,-7.*s,18.*w(3.,2.31)-26.*answer);
    push(p,keel,8.*w(3.,.68),9.*w(4.,.34)+8.*rise);
    push(p,shoulder,(x-368.)*(.018*b+.017*rise),-5.*b-5.8*rise);
    pivot(p,head,379.,108.,3.57*s-4.13*rise);
    pivot(p,1.,372.,278.,1.78*s-.97*rise);
    push(p,1.,8.5*w(2.,1.18),-21.*b-12.6*rise);
    return vec3(p,.077*shoulder*b+.065*(right-left)*s+.052*keel*w(4.,.8));
}

vec3 grimoire(vec2 v,float z){
    float x=v.x,y=v.y,t=seconds*TAU/12.;
    vec2 p=v;
    float b=w(3.,.44),s=w(2.,.68);
    float turn=g(2.62,.57)+g(8.67,.66);
    float flutter=g(2.97,.14)-.51*g(3.21,.17)+.91*g(8.98,.17)-.53*g(9.26,.15);
    float d=x-443.+.191*(y-414.);
    float spread=r(12.,245.,abs(d));
    float l=r(0.,-184.,d),q=r(0.,127.,d);
    float top=r(286.,124.,y);
    float fold=band(119.,176.,252.,304.,x)*band(330.,386.,452.,469.,y);
    // The hinges follow the angled cyan gutter of the book.
    push(p,l,9.*b+22.*turn,-11.*b-25.*turn+6.*s);
    push(p,q,-6.*w(3.,.89)-13.*turn,9.*w(3.,1.3)-23.*turn);
    push(p,top*spread,5.1*sin(6.*t-.019*x),5.2*sin(7.*t-.021*x)-7.*flutter);
    push(p,fold,3.*s+5.*flutter,6.*w(5.,.78)-5.8*turn);
    // Curl the leading page corner and let it fall back against the book.
    float catchEdge=g(2.84,.39)+.95*g(8.81,.42);
    float release=g(3.43,.17)+.93*g(9.52,.19);
    float corner=band(190.,229.,276.,316.,x)*r(301.,157.,y);
    float tipFold=corner*(1.-r(330.,438.,x+y));
    push(p,corner,15.*catchEdge-3.5*release,12.*catchEdge-5.*release);
    push(p,tipFold,7.8*catchEdge,7.8*catchEdge);
    pivot(p,1.,427.,406.,3.8*s+1.93*turn);
    push(p,1.,12.*w(2.,.12),-24.*b-8.*turn);
    return vec3(p,.077*(l-q)*b-.061*spread*turn+.044*top*flutter);
}

vec3 scribe(vec2 v,float z){
    vec2 p=v;float x=v.x,y=v.y,t=seconds*TAU/12.;
    float breath=w(4.,.57),s=w(2.,.29);
    float beckon=g(2.13,.61)+.73*g(8.21,.69);
    float nod=g(4.7,.74)+.86*g(10.43,.68);
    float body=r(647.,404.,y);
    float head=r(253.,177.,y);
    float hood=r(200.,43.,y)*r(275.,404.,x);
    float claw=r(238.,139.,x)*band(261.,321.,403.,440.,y);
    float sleeve=z==1. ? r(345.,424.,y) : 0.;
    float rightHand=band(418.,458.,534.,600.,x)*band(298.,349.,395.,446.,y);
    float curl=z==2. ? r(426.,481.,y)*r(546.,616.,x) : 0.;
    float sash=band(366.,412.,455.,491.,x)*band(364.,518.,561.,608.,y);
    pivot(p,claw,194.,336.,4.7*w(4.,.94)+9.*beckon);
    push(p,claw,-7.*beckon+3.1*s,-14.*beckon+4.4*w(4.,1.06));
    pivot(p,sleeve,213.,327.,6.*w(4.,1.18)+5.9*beckon);
    float bend=beckon-.33*g(2.99,.23)-.26*g(9.19,.25);
    float flap=band(125.,184.,221.,279.,x)*band(291.,330.,414.,455.,y);
    float crease=x+.26*(y-339.)-220.;
    push(p,flap,clamp(-crease*.226,-3.,11.)*bend,-7.8*bend);
    pivot(p,sleeve,206.,326.,6.3*bend);
    pivot(p,rightHand,521.,355.,5.2*w(3.,.56)+6.4*nod);
    push(p,rightHand,-6.*nod,6.1*breath-4.*nod);
    push(p,curl,11.8*w(4.,1.19)+5.9*nod,11.*w(4.,.72)-5.8*beckon);
    push(p,sash,8.2*sin(3.*t-.012*y)+6.*nod,2.1*s);
    pivot(p,hood,348.,142.,2.15*s+1.82*w(5.,.18));
    pivot(p,head,350.,195.,2.53*breath-4.1*nod+2.6*beckon);
    push(p,head,-5.7*nod,4.1*nod);
    pivot(p,body,369.,391.,1.83*s-.94*beckon);
    push(p,body,3.8*s-6.1*beckon,-7.3*breath+4.13*nod);
    return vec3(p,.064*head*s-.082*curl*breath+.053*sleeve*beckon);
}


// The nib leads the downstroke. The tip of the feather catches up after the turn.
// Use the same pause for the moving nib and every sample of its ink trail.
float pen_time(float stamp){
    float u=mod(stamp,6.);
    float hold=r(3.07,3.61,u)*r(4.64,4.04,u);
    return stamp+(3.67-u)*hold;
}
vec3 quill(vec2 v,float z){
    vec2 p=v;float x=v.x,y=v.y,t=seconds*TAU/12.;
    float u=pen_time(seconds);
    float f=TAU/12.;
    float a=(mod(u-2.86+6.,12.)-6.)/1.04,c=(mod(u-8.87+6.,12.)-6.)/1.04;
    float stroke=exp(-.5*a*a)+exp(-.5*c*c);
    float s=sin(2.*f*(u-.65)),b=sin(4.*f*(u-.43));
    float tip=r(540.,93.,y),tuft=r(447.,667.,x)*r(223.,85.,y);
    float base=r(363.,265.,x)*band(365.,443.,493.,563.,y);
    push(p,tuft,6.8*sin(7.*t-.015*x),13.*sin(5.*t-.015*x)+12.*s);
    push(p,tip,8.1*sin(5.*t+.011*y)+17.*stroke,5.46*w(5.,.92)-6.*b);
    push(p,base,6.84*w(6.,.14),4.3*b);
    pivot(p,1.,228.,526.,4.7*s+stroke*(7.1*sin(6.*f*(u-.19))-4.5));
    push(p,1.,14.*s+stroke*(43.*sin(6.*f*(u-.4))+28.*sin(4.*f*(u-.28))),-19.*b+stroke*(28.+21.*sin(12.*f*(u-.6))));
    return vec3(p,.073*tip*s+.056*tuft*b);
}

vec3 archon(vec2 v,float z){
    vec2 p=v;float x=v.x,y=v.y,t=seconds*TAU/12.;
    float b=w(3.,.55),s=w(2.,.45),invoke=g(2.72,.89)+.84*g(8.86,1.1);
    float read=1.12*r(3.58,4.9,seconds)*r(7.84,6.52,seconds)+.8*g(11.12,.59);
    float hood=band(148.,185.,276.,352.,x)*r(168.,89.,y);
    float fingers=r(105.,56.,x)*r(205.,123.,y);
    float palm=r(149.,85.,x)*r(244.,161.,y);
    float sleeve=r(169.,91.,x)*band(201.,272.,379.,424.,y);
    float book=band(185.,234.,461.,480.,x)*band(140.,193.,288.,358.,y);
    float leaf=r(364.,439.,x)*r(251.,187.,y);
    float hem=r(355.,681.,y);
    float edge=band(239.,291.,341.,398.,x)*band(308.,421.,503.,600.,y);
    float stole=band(119.,170.,213.,246.,x)*band(262.,303.,381.,478.,y);
    pivot(p,fingers,76.,151.,-4.9*w(5.,.76)-6.3*invoke+5.1*read);
    pivot(p,palm,118.,212.,4.*w(3.,.71)+7.1*invoke);
    push(p,palm,-6.*invoke,-11.*invoke+2.7*read);
    push(p,sleeve,8.75*sin(t*3.-y*.018)+6.*invoke,-4.*b-6.2*invoke);
    push(p,leaf,2.84*w(6.,1.31),2.27*sin(8.*t+x*.03)-4.3*read);
    pivot(p,book,352.,265.,-2.62*w(3.,.73)+3.6*read);
    push(p,book,-3.15*read,-5.7*w(3.,1.16)-9.*read+3.*invoke);
    pivot(p,hood,236.,104.,3.5*s*(1.-.79*read)-9.8*read+2.3*invoke);
    push(p,hood,-4.*read,9.*read-3.1*invoke);
    push(p,stole,3.1*sin(3.*t-y*.018),3.7*b);
    push(p,edge,11.*sin(3.*t-y*.012)+7.88*invoke,4.*s);
    push(p,hem,17.4*sin(2.*t-.012*y)+7.6*sin(4.*t-.01*y),7.37*w(3.,1.33));
    pivot(p,1.,242.,361.,1.87*s);
    push(p,1.,6.44*w(2.,.8),-17.5*b-10.3*invoke);
    return vec3(p,.057*book*read+.073*hood*s+.067*hem*sin(3.*t-.014*y));
}

// Preserve the span from each hand to the muzzle as the arms settle.
vec3 rifle(vec2 v,float z){
    float x=v.x,y=v.y;
    vec2 p=v;
    float b=w(4.,.57)+.14*w(8.,.73),s=w(2.,.62);
    float acquire=g(2.24,.49)+.71*g(7.81,.49);
    float hold=g(2.81,.97)+.83*g(8.42,.97);
    float scan=g(5.43,.56)+.83*g(10.98,.49);
    float body=r(567.,316.,y);
    float helm=r(154.,93.,y)*r(208.,262.,x);
    float pauldron=r(311.,381.,x)*band(113.,169.,215.,253.,y);
    float gun=r(434.,357.,x)*r(106.,54.,abs(y-311.+.214*x));
    float clip=band(179.,211.,247.,275.,x)*band(275.,311.,346.,388.,y);
    pivot(p,body,289.,370.,1.08*s-1.42*hold);
    push(p,body,5.1*s-6.82*hold,-5.22*b-2.65*acquire);
    pivot(p,helm,303.,116.,-3.63*b+6.47*hold-4.11*scan);
    push(p,helm,-4.73*hold+6.1*scan,3.8*scan-2.8*acquire);
    push(p,pauldron,2.4*b,-3.1*b-4.93*hold);
    lock_to(p,v,max(gun,clip),vec2(355.,249.),1.85*w(4.,.82)+3.64*hold+.87*acquire-1.92*scan,
    vec2(5.63*s-9.17*hold,-5.76*b-4.*acquire));
    return vec3(p,.046*helm*scan-.041*pauldron*s+.031*gun*b);
}

vec3 breach(vec2 v,float z){
    float x=v.x,y=v.y,t=seconds*TAU/12.;
    vec2 p=v;
    float b=w(3.,.95)+.11*w(6.,.76),s=w(2.,.16);
    float brace=g(4.09,.75)+.81*g(10.33,.69);
    float look=g(1.43,.62)+.92*g(7.41,.63);
    float body=r(585.,342.,y),helm=r(157.,93.,y)*r(236.,279.,x);
    float pads=r(335.,419.,x)*band(77.,119.,189.,259.,y);
    float gun=r(445.,366.,x)*r(109.,62.,abs(y-286.+.147*x));
    float near=r(189.,139.,x)*band(341.,621.,657.,692.,y);
    float far=r(401.,465.,x)*band(331.,628.,657.,692.,y);
    float lining=band(237.,271.,309.,331.,x)*r(383.,610.,y);
    push(p,near,14.*sin(3.*t-.013*y)+6.*sin(5.*t-.006*y)-6.*brace,4.7*b);
    push(p,far,15.8*sin(3.*t-.014*y)+7.29*s+7.13*brace,-6.5*w(4.,.63));
    push(p,lining,6.45*sin(3.*t-.015*y),6.1*b);
    pivot(p,body,306.,373.,1.05*s-1.16*brace);
    push(p,body,3.7*s-8.6*brace,-7.66*b+4.1*brace);
    pivot(p,helm,337.,111.,3.4*w(3.,1.11)-6.4*brace+4.9*look);
    push(p,helm,3.*s-6.4*look,4.1*brace-3.82*look);
    push(p,pads,3.3*b,-3.84*b-3.75*brace);
    lock_to(p,v,gun,vec2(378.,230.),1.27*w(3.,1.05)+2.38*brace-1.21*look,
    vec2(4.92*s-14.56*brace+4.1*look,-6.01*b-4.03*brace));
    return vec3(p,.061*helm*look+.038*pads*b+.064*(near-far)*s);
}

vec3 drone(vec2 v,float z){
    float x=v.x,y=v.y;
    vec2 p=v;
    float b=w(4.,.35),s=w(2.,.2),bank=g(2.68,.78)-g(8.89,.78);
    float seek=g(4.53,.61)+.97*g(10.69,.67);
    float left=r(265.,193.,x)*band(228.,287.,374.,418.,y);
    float right=band(342.,402.,626.,693.,x)*band(211.,291.,374.,417.,y);
    float bell=band(276.,324.,475.,501.,x)*r(377.,435.,y);
    pivot(p,left,229.,328.,4.1*w(4.,.68)-4.5*seek);
    pivot(p,right,612.,318.,3.55*w(4.,.9)-4.93*seek);
    push(p,left,-7.3*seek-2.36*b,2.6*b);
    push(p,right,-9.41*seek+3.1*b,-4.34*b);
    push(p,bell,5.78*s,3.7*w(8.,.57)-4.3*b);
    pivot(p,1.,393.,300.,3.26*w(2.,1.09)+1.19*b+2.6*bank);
    push(p,1.,29.+19.3*s-9.45*seek,-24.3*b+4.44*w(8.,.12)-9.8*bank);
    return vec3(p,.064*right*s-.041*left*b+.093*bell*b+.035*bank);
}

vec3 enforcer(vec2 v,float z){
    vec2 p=v;float x=v.x,y=v.y;
    float b=w(4.,1.27)+.14*w(8.,.29),s=w(2.,.97);
    float lean=g(3.64,.98)+.94*g(9.93,.84);
    float ready=g(3.17,.54)+.82*g(9.44,.58);
    float glance=g(1.34,.5)+g(6.88,.61);
    // Recover at the pistol wrist only. Keep the knife arm on its own timing.
    float ease=g(3.28,.15)-.48*g(3.54,.136)+.22*g(3.79,.16)+.85*g(9.55,.16)-.36*g(9.84,.14)+.13*g(10.07,.15);
    float aim=3.7*w(4.,1.41)+5.5*ready-2.5*glance;
    float steady=r(2.81,3.41,seconds)*r(4.78,4.12,seconds)+r(9.09,9.66,seconds)*r(10.88,10.43,seconds);
    float weight=r(464.,294.,y);
    float head=band(231.,279.,403.,464.,x)*r(198.,126.,y);
    float hood=r(207.,133.,y)*band(385.,434.,490.,535.,x);
    float gun=r(306.,215.,x)*r(300.,241.,y);
    float knife=r(530.,609.,x)*r(392.,319.,y);
    pivot(p,weight,396.,321.,1.17*s-2.6*lean);
    push(p,weight,-10.*lean+6.8*s,-7.5*b+8.81*lean);
    pivot(p,head,358.,146.,3.71*w(4.,1.04)+5.46*lean-5.58*glance);
    push(p,head,-4.*ready+4.*glance,3.23*glance);
    push(p,hood,5.54*s,3.*w(6.,.91)-3.41*lean);
    lock_to(p,v,gun,vec2(216.,225.),mix(aim,-1.7,steady)+3.7*ease,
    vec2(6.3*s-17.*lean-5.*ready,-8.7*b-4.9*ready+8.45*lean));
    lock_to(p,v,knife,vec2(614.,235.),5.78*w(4.,1.14)-9.42*lean+4.74*glance,
    vec2(4.5*s+5.73*ready,-10.51*w(4.,1.33)+11.6*lean));
    return vec3(p,.051*hood*s+.058*head*glance-.057*knife*b);
}

// The root is a floating eye. Each curl has its own travel time and return.
vec3 watcher(vec2 v,float z){
    float x=v.x,y=v.y,t=seconds*TAU/12.;
    float drift=w(2.,.73),b=w(3.,.21);
    float focus=g(3.21,.66)+.91*g(9.84,.77);
    vec2 p=v;
    float shine=0.;
    if(z==1.){
        float a=r(504.,549.,x),k=r(171.,96.,y)*r(449.,492.,x);
        float curl=r(122.,70.,y)*r(449.,492.,x);
        pivot(p,k,535.,173.,10.4*w(4.,.98)+6.52*focus);
        push(p,k,13.*sin(3.*t+.016*y),9.47*sin(3.*t+.015*x));
        push(p,curl,7.36*sin(4.*t+.025*x),9.43*w(5.,.37));
        push(p,a*r(222.,181.,y),5.41*b,-4.75*focus);
        shine=.11*k*b;
    }
    if(z==2.){
        float k=r(505.,669.,x);
        float tip=r(681.,749.,x)*r(138.,241.,y);
        float wave=sin(3.*t-.0135*x);
        push(p,k,14.4*sin(3.*t-.011*x+.013*y)-9.8*focus,33.*wave+8.8*sin(5.*t-.013*x));
        pivot(p,tip,703.,175.,12.41*w(4.,1.31)-7.7*focus);
        push(p,tip,-5.7*b,7.75*drift);
        shine=.12*k*wave;
    }
    if(z==3.){
        float k=r(579.,649.,y),tip=r(209.,62.,x);
        float curve=sin(3.*t+.014*x-.004*y);
        push(p,k,12.57*curve,20.4*sin(3.*t+.012*x)+7.53*sin(5.*t+.015*x));
        pivot(p,k*tip,98.,644.,13.3*w(3.,1.22)+7.9*focus);
        push(p,k*tip,8.35*sin(4.*t+.018*y),4.15*drift);
        shine=.114*curve*k;
    }
    if(z==4.){
        float k=r(453.,580.,x);
        float tip=r(533.,612.,x);
        float wave=sin(4.*t-.016*x);
        pivot(p,k*tip,546.,531.,14.3*w(4.,.28)+9.4*focus);
        push(p,k,14.4*sin(3.*t-.018*x),21.1*wave-8.12*focus);
        shine=.114*k*wave;
    }
    if(z==0.){
        float k=r(505.,700.,x)*r(297.,401.,y);
        float tip=r(402.,535.,y)*r(478.,636.,x);
        float wave=sin(3.*t-.013*x+2.67);
        push(p,k,15.25*sin(3.*t-.018*x+.01*y),31.24*wave+7.13*sin(5.*t-.017*x));
        pivot(p,tip,707.,431.,10.7*w(3.,.47)+7.35*focus);
        push(p,tip,-8.7*drift,5.17*b);
        shine=.095*wave*k;
    }
    // A small opening of the armored brow accompanies each gaze change.
    float shell=band(237.,315.,426.,505.,x)*r(314.,164.,y);
    push(p,shell,3.8*drift,6.12*b-7.5*focus);
    pivot(p,1.,296.,387.,3.65*drift+1.4*w(3.,.61)-2.38*focus);
    push(p,1.,15.4*w(2.,.13)-16.73*focus,-24.95*b+5.67*w(6.,.83)-8.8*focus);
    return vec3(p,shine+.058*shell*b);
}


// Finite servo moves leave real pauses between the mechanical stops.
float moveTo(float a,float b,float t){
    float u=clamp((t-a)/(b-a),0.,1.);
    return u*u*u*(10.+u*(6.*u-15.));
}
float cycle(float a,float b,float c,float d){
    return moveTo(a,b,seconds)-moveTo(c,d,seconds);
}

vec3 sentinel(vec2 v,float z){
    float x=v.x,y=v.y;
    float look=cycle(.86,1.52,3.54,4.14);
    float reset=cycle(6.76,7.31,9.54,10.22);
    float brace=cycle(1.63,2.52,4.56,5.51);
    float settle=cycle(7.38,8.15,10.42,11.31);
    // Hip, belt, book and legs are bolted in place. The upper chassis indexes at the waist.
    float torso=r(328.,286.,y)*max(r(252.,309.,x),r(282.,225.,y));
    torso*=1.-r(369.,410.,x)*r(270.,304.,y);
    float left=z==1. ? r(230.,250.,y)*max(r(230.,164.,x),r(288.,320.,y)) : 0.;
    left*=1.-r(206.,252.,x)*r(294.,264.,y);
    float right=z==2. ? max(r(261.,297.,y),r(626.,641.,x)*r(232.,242.,y)) : 0.;
    float head=r(175.,142.,y)*band(268.,307.,379.,424.,x);
    vec2 p=v;
    // The visor leads, then the couplings take the weight.
    pivot(p,head,348.,130.,4.85*look-4.1*reset+.21*w(2.,.48));
    push(p,head,-2.83*look+3.26*reset,1.46*reset);
    pivot(p,left,206.,301.,4.65*brace+.72*settle+.27*w(2.,.62));
    pivot(p,right,584.,282.,-.88*brace-4.56*settle-.22*w(2.,1.2));
    float mount=max(torso,max(left,right));
    if(z==1.)mount=max(mount,r(290.,306.,y));
    if(z==2.)mount=max(mount,r(262.,283.,y));
    pivot(p,mount,351.,306.,-.71*brace+.49*settle);
    push(p,mount,-2.13*brace+1.94*settle,-4.16*brace+1.05*settle-.58*w(3.,.72));
    return vec3(p,.014*head*look+.022*(left*brace+right*settle));
}

vec3 machine(vec2 v,float z){
    vec2 p=v;float x=v.x,y=v.y;
    // Three separate mechanisms. The hull, four legs and all feet stay motionless.
    float survey=cycle(.69,1.6,4.27,5.22);
    float acquire=cycle(6.33,7.16,9.61,10.57);
    float elevate=cycle(1.77,2.86,4.85,5.94);
    float lower=cycle(7.47,8.38,10.14,11.15);
    float settle=g(2.94,.075)-.4*g(3.12,.1)-g(8.43,.07)+.35*g(8.61,.12);
    float rack=r(154.,125.,y)*r(399.,420.,x);
    float stem=1.-r(281.,332.,x);
    float gun=stem*r(284.,267.,y);
    // Rotary mount and short hydraulic feed. No barrel scaling, no recoil.
    float feed=cycle(1.36,1.94,5.19,5.82)+.72*cycle(7.12,7.65,10.49,11.06);
    pivot(p,rack,552.,144.,2.87*survey-1.92*acquire);
    push(p,rack,-7.84*survey+5.23*acquire,-1.85*survey);
    pivot(p,gun,309.,217.,3.72*elevate-2.54*lower-.18*settle+.11*w(2.,1.43));
    push(p,gun,-5.7*feed,0.);
    return vec3(p,.037*survey*rack-.026*gun*lower);
}

vec3 hulk(vec2 v,float z){
    float x=v.x,y=v.y,t=seconds*TAU/12.;
    vec2 p=v;
    // A broad four-point stance. Shoulders draw air against the planted knuckles.
    float inhale=cycle(.35,2.32,2.69,5.12)+.87*cycle(5.58,7.37,7.92,10.85);
    float weight=cycle(2.49,4.14,4.41,6.21)-.69*cycle(7.92,9.21,9.41,10.99);
    float torso=r(468.,257.,y);
    float chest=band(215.,353.,508.,662.,x)*band(245.,304.,313.,412.,y);
    float shoulder=r(382.,604.,x)*r(346.,188.,y);
    float elbowL=r(237.,161.,x)*band(274.,361.,397.,496.,y);
    float elbowR=r(568.,697.,x)*band(246.,332.,390.,491.,y);
    float head=r(487.,386.,x)*r(311.,244.,y);
    float beard=band(188.,244.,338.,376.,x)*band(260.,326.,352.,395.,y);
    float drift=sin(2.*t-.014*y);
    push(p,beard,3.08*drift+2.42*weight,1.48*w(3.,1.62)-1.96*inhale);
    push(p,chest,1.82*inhale,-3.15*inhale);
    push(p,elbowL,-4.8*inhale-1.58*weight,-1.16*inhale);
    push(p,elbowR,5.1*inhale+2.4*weight,-2.73*inhale);
    push(p,shoulder,2.53*inhale,-3.95*inhale-1.9*weight);
    pivot(p,head,351.,227.,-2.32*weight+1.14*inhale);
    push(p,head,-4.31*weight,2.09*weight);
    pivot(p,torso,437.,325.,-.92*weight);
    push(p,torso,-5.4*weight,-8.13*inhale+3.44*weight-.69*w(3.,.43));
    return vec3(p,.021*shoulder*inhale+.029*chest*inhale);
}

vec2 rotate_at(vec2 p,float x,float y,float angle){
    vec2 center=vec2(x,y);
    return center+rot(p-center,angle);
}

vec3 articulate_mantis(vec2 v,float z,vec3 initial){
    float x=v.x,y=v.y;
    float b=w(4.,.30),s=w(2.,.8);
    float test=g(2.9,.61)+.8*g(8.58,.59);
    float flick=g(4.41,.2)-.42*g(4.73,.19)+.78*g(10.21,.19);
    float close=g(3.84,.32)+.86*g(9.49,.34);
    vec2 p=mantis(v,0.).xy;
    vec2 follow=vec2(8.*s+3.*b-6.2*test,5.1*b+3.9*test);
    // Rotate the forearm about its elbow and counter-rotate the edge around the carpal joint.
    float fold=4.25*w(3.,.84)+6.1*test-2.7*close+2.7*flick;
    // The hinges share one swing. At rest the far forearm disappears behind the near edge.
    float swing=.64*fold;
    float back=z==2. ? r(177.,128.,x-.43*max(y-217.,0.)) : r(177.,128.,x+.85*max(y-217.,0.));
    float nearEdge=r(159.,182.,x)*r(252.,215.,x-.43*max(y-217.,0.));
    float angle=4.5*w(3.,.56)-6.8*test+2.5*close-2.9*flick;
    vec2 edge=rotate_at(v,129.,155.,(angle-swing)*back);
    edge=rotate_at(edge,207.,189.,(-.37*fold+.72*flick)*nearEdge);
    edge=rotate_at(edge,273.,284.,swing);
    edge=rotate_at(edge+follow,356.,307.,1.5*b+1.1*s);
    // Blend in the upper arm near the shoulder only, outside the blade silhouette.
    float arm=r(294.,228.,x-.49*max(0.,y-212.));
    arm*=r(308.,275.,x);
    float root=r(96.,146.,y-.51*(x-140.));
    root=max(root,r(172.,251.,y));
    // The shared tip at the leg stays in contact.
    float hold=r(412.,380.,y);
    p=mix(p,edge,arm*root*hold);
    return vec3(p,initial.z);
}

vec3 articulate_shardling(vec2 v,float z,vec3 initial){
    float x=v.x,y=v.y;
    float b=w(5.,.16)+.16*w(10.,.06),s=w(3.,.94);
    float prick=g(2.10,.38)+.76*g(7.23,.51)+.38*g(9.3,.28);
    float drop=g(3.16,.52)+.82*g(8.68,.74);
    float settle=g(2.64,.28)+.82*g(7.94,.39);
    float crown=2.1*b+5.25*prick-3.2*drop;
    vec2 face=rotate_at(v,300.,352.,crown)+vec2(-6.2*drop,2.8*s);
    // The three rows pivot at the roots and respond in order to the eye lifting.
    face=rotate_at(face,203.,292.,(2.12*w(4.,.32)+3.6*prick-1.97*settle)*r(331.,263.,y));
    vec2 ridge=rotate_at(v,387.,263.,1.92*w(4.,.62)+3.6*g(2.31,.45)+2.5*g(7.43,.5)-1.5*drop);
    vec2 rear=rotate_at(v,530.,320.,2.44*w(4.,.98)-2.15*drop+2.8*settle);
    vec2 q=mix(face,ridge,r(258.,388.,x+.115*(y-204.)));
    q=mix(q,rear,r(454.,549.,x));
    q=rotate_at(q,412.,411.,1.35*s)+vec2(-5.7*s+3.4*prick,-7.7*b-8.3*prick+7.5*drop);
    float mask=r(454.,350.,y)*r(692.,525.,x);
    return vec3(mix(initial.xy,q,mask),initial.z);
}

vec3 articulate_weaver(vec2 v,float z,vec3 initial){
    float x=v.x,y=v.y;
    float b=w(5.,.61),s=w(3.,.46);
    float pull=g(1.97,.45)+g(7.74,.47);
    float flick=g(2.49,.12)-.59*g(2.75,.14)+g(8.31,.13)-.6*g(8.54,.15);
    float recoil=g(2.81,.32)+g(8.61,.32);
    // The abdomen rocks on the waist, taking the legs with it as far as the knees.
    float roll=1.98*w(4.,1.05)+2.86*pull-2.24*recoil+.7*flick;
    vec2 shell=rotate_at(v,391.,243.,roll)+vec2(5.2*s-6.4*pull+2.55*b,-6.9*b-3.5*pull+2.23*recoil);
    float mount=r(307.,391.,x)*r(738.,637.,x);
    float toe=clamp((x-445.)/309.,0.,1.);
    float edge=304.-47.*toe;
    vec2 p=mix(initial.xy,shell,mount*r(388.-27.*toe,edge,y));
    // The forward wrist takes up slack first. The web follows with a smaller, faster return.
    float grip=r(25.,104.,x)*r(250.,135.,x)*r(342.,235.,y);
    p+=vec2(-4.3*pull+1.55*flick,-5.7*pull+2.1*recoil)*grip;
    float silk=r(105.,153.,x)*r(271.,222.,x)*r(241.,305.,y)*r(376.,345.,y);
    p+=silk*vec2(1.6*flick,4.6*flick-2.*pull);
    return vec3(p,initial.z);
}

void vertex(){
    tint=COLOR;
    float zone=floor((UV.x+.5)*.5);
    vec3 pose=vec3(VERTEX,0.);
    trail=0.;
    if(UV.y>1.5){
        trail=1.;
        UV.y-=2.;
    }else{
        UV.x-=2.*zone;
        if(actor_id==0) pose=articulate_shardling(VERTEX,zone,shardling(VERTEX,zone));
        else if(actor_id==1) pose=articulate_mantis(VERTEX,zone,mantis(VERTEX,zone));
        else if(actor_id==2) pose=articulate_weaver(VERTEX,zone,weaver(VERTEX,zone));
        else if(actor_id==3) pose=pilgrim(VERTEX,zone);
        else if(actor_id==4) pose=colossus(VERTEX,zone);
        else if(actor_id==5) pose=grimoire(VERTEX,zone);
        else if(actor_id==6) pose=scribe(VERTEX,zone);
        else if(actor_id==7) pose=sentinel(VERTEX,zone);
        else if(actor_id==8) pose=quill(VERTEX,zone);
        else if(actor_id==9) pose=archon(VERTEX,zone);
        else if(actor_id==10) pose=rifle(VERTEX,zone);
        else if(actor_id==11) pose=breach(VERTEX,zone);
        else if(actor_id==12) pose=drone(VERTEX,zone);
        else if(actor_id==13) pose=enforcer(VERTEX,zone);
        else if(actor_id==14) pose=machine(VERTEX,zone);
        else if(actor_id==15) pose=watcher(VERTEX,zone);
        else if(actor_id==16) pose=hulk(VERTEX,zone);
    }
    VERTEX=pose.xy;
    shading=pose.z;
}

vec3 paint(sampler2D art,vec2 p){return texture(art,p/design_size).rgb;}
vec3 glass(vec3 c,vec2 p,float a){
    float light=r(.26,.83,c.b)*r(.55,.14,abs(c.r-c.b));
    float phase=sin(a+TAU*seconds/6.);
    float f=exp(-pow(abs((p.x+.41*p.y-502.-697.*phase)/43.),2.));
    float h=exp(-pow(abs((p.x+.41*p.y-589.-697.*phase)/8.),2.));
    float q=.5+.5*cos(p.x*.026+.022*p.y+TAU*seconds/4.);
    return c+light*(mix(vec3(.139,.21,.23),vec3(.243,.134,.239),q)*f+vec3(.158,.157,.129)*h);
}
vec3 barrel(sampler2D art,vec3 original,vec2 p,vec2 center,vec2 radii,float angle){
    vec2 d=(p-center)/radii;
    if(dot(d,d)>1.)return original;
    return mix(original,paint(art,center+rot(d,angle)*radii),r(1.,.86,length(d)));
}
const vec3 violet=vec3(.62,.152,1.);
vec3 eye(sampler2D art,vec3 c,vec2 p,vec2 at,vec2 radii,float lag,float slit){
    vec2 d=(p-at)/radii;
    if(dot(d,d)>1.)return c;
    float t=(seconds-lag)*TAU/12.;
    float track=g(2.94+lag,.74)+.86*g(9.65+lag,.91);
    float away=g(5.83+lag,.43)+.86*g(11.57+lag,.32);
    float focus=g(3.43+lag,.27)+g(10.03+lag,.21);
    float pinch=g(1.48+lag,.126)+g(7.23+lag,.144);
    vec2 gaze=vec2(-.183*track+.144*away+.064*sin(2.*t),-.082*away+.081*track+.041*sin(3.*t));
    gaze*=mix(1.,.75,slit);
    vec2 h=d-gaze;
    float u=length(d);
    vec2 q=d-gaze*r(.98,.44,u);
    float inside=r(.9,.26,length(h));
    q.x+=inside*h.x*(.72*slit*pinch+.41*focus-.116*sin(3.*t));
    q.y+=inside*h.y*(.14*pinch+.09*focus);
    vec3 iris=paint(art,at+q*radii);
    float light=dot(h,h);
    float ring=r(.06,.41,iris.r);
    iris+=violet*exp(-light*3.1)*ring*(.094+.19*track+.09*sin(4.*t));
    iris*=1.-pinch*inside*.38;
    return mix(c,iris,r(1.,.88,u));
}

// Re-evaluate the Quill's actual nib position in local coordinates.
vec2 nib(float u){
    u=pen_time(u);
    float f=TAU/12.;
    float a=(mod(u-2.86+6.,12.)-6.)/1.04,b=(mod(u-8.87+6.,12.)-6.)/1.04;
    float k=exp(-.5*a*a)+exp(-.5*b*b);
    float s=sin(2.*f*(u-.65)),lift=sin(4.*f*(u-.43));
    float angle=4.7*s+k*(7.1*sin(6.*f*(u-.19))-4.5);
    vec2 delta=vec2(14.*s+k*(43.*sin(6.*f*(u-.4))+28.*sin(4.*f*(u-.28))),-19.*lift+k*(28.+21.*sin(12.*f*(u-.6))));
    return vec2(228.,526.)+rot(vec2(-94.,190.),angle)+delta;
}
float flourish(vec2 p){
    vec2 a=nib(seconds);
    float weight=0.;
    for(int i=1;i<=16;i++){
        float f=float(i)/16.;
        vec2 b=nib(seconds-.57*f),d=b-a;
        vec2 q=p-a-d*clamp(dot(p-a,d)/max(dot(d,d),.00001),0.,1.);
        float d2=dot(q,q)*.352;
        weight=max(weight,(1.-f)*(.95*exp(-d2/(2.75-1.6*f))+.3*exp(-d2/41.)));
        a=b;
    }
    float dt=mod(seconds,6.);
    vec2 point=nib(seconds+3.67-dt);
    vec2 dotOffset=p-point;
    float ink=r(3.58,3.94,dt)*r(5.01,4.09,dt);
    float dot_distance=dot(dotOffset,dotOffset);
    return weight*(g(3.02,1.04)+g(9.03,1.04))+ink*(.9*exp(-dot_distance/27.)+.29*exp(-dot_distance/195.));
}

// Light stays in the existing sockets. Slow scans are cosmetic.
vec3 hulk_eye(sampler2D art,vec3 c,vec2 p,vec2 at,vec2 dim,float lag){
    vec2 d=(p-at)/dim;
    float u=length(d);
    if(u>=1.)return c;
    float engagement=g(3.75+lag,1.08)-.7*g(9.09+lag,.81);
    vec2 offset=vec2(-.106,.037)*engagement;
    vec2 eye=p-dim*offset*r(.95,.49,u);
    vec3 iris=paint(art,eye);
    iris+=vec3(.113,.029,.151)*r(.094,.48,iris.r)*r(1.,.04,u)*(.5+.47*w(2.,.73+lag));
    return mix(c,iris,r(1.,.88,u));
}

void fragment(){
    vec2 p=UV*design_size;
    float t=seconds*TAU/12.;
    if(trail>.5){
        COLOR=tint*vec4(.46,.93,1.,min(.95,flourish(p)));
    }else{
        vec4 raw=texture(TEXTURE,UV);
        if(raw.a<.004)discard;
        vec3 c=raw.rgb;
        if(actor_id==0){
            float narrow=g(4.63,.105)+g(10.17,.102);
            vec2 d=p-vec2(235.,335.);
            d.y+=d.x*.48;
            float iris=r(29.,12.,abs(d.x))*r(20.,9.,abs(d.y));
            c=mix(c,paint(TEXTURE,p+vec2(3.2,0.)*iris*(g(2.,.65)-g(7.25,.84))),iris);
            float slit=r(37.,18.,abs(d.x))*r(18.,9.,abs(d.y));
            c=mix(c,vec3(.17,.135,.275),slit*narrow*.91);
            c=glass(c,p,.41);
        }else if(actor_id==1){
            float glint=g(2.94,.37)+.74*g(8.57,.48);
            c=glass(c,p,1.8);
            c+=vec3(.222,.15,.328)*disk(p,219.,111.,12.,11.)*(.5+glint);
        }else if(actor_id==2){
            c=glass(c,p,-.89);
            float strand=band(88.,136.,251.,281.,p.x)*band(221.,254.,354.,380.,p.y);
            float flow=.5+.5*cos(.082*p.x+.073*p.y+7.*t);
            c+=vec3(.34,.41,.53)*(strand*flow+.55*disk(p,288.,265.,24.,16.)*g(2.22,.41));
        }else if(actor_id==3){
            float jewel=r(-.03,.099,c.b-c.g)*r(.26,.55,c.b)+.66*r(.12,.24,c.b-c.r);
            c=mix(c,glass(c,p,-.95),clamp(jewel,0.,1.));
            c+=vec3(.044,.018,.014)*sin(p.x*.021+p.y*.021-3.*t)*r(415.,566.,p.x);
        }else if(actor_id==4){
            c=glass(c,p,.29);
            float heart=disk(p,342.,266.,108.,119.);
            float beat=.66+.24*sin(3.*t)+.49*g(3.27,.68)+.44*g(9.03,.68);
            float ray=sin(.045*p.x+.018*p.y+3.*t);
            c+=heart*(beat*mix(vec3(.116,.018,.076),vec3(.003,.149,.224),.5+.5*ray)-vec3(.041));
            c+=vec3(.026,.216,.271)*disk(p,346.,82.,24.,11.)*beat;
        }else if(actor_id==7){
            if(p.y>510. && p.y<540. && p.x>560. && p.x<595. && raw.a<.095)discard;
            vec3 ice=vec3(.196,.784,1.);
            float cyan=r(.13,.41,c.b-c.r)*r(.31,.77,c.g+.08);
            float hum=.5+.5*w(3.,.72);
            float engagement=g(1.51,.22)+g(7.31,.24);
            float latch=g(2.51,.23)*disk(p,212.,300.,65.,58.)+g(8.15,.22)*disk(p,581.,286.,54.,49.);
            float a=332.+18.*cos(2.*t-1.6);
            float scan=disk(p,a,92.-(a-332.)*.71,7.,9.);
            c+=ice*(.086*hum*disk(p,302.,210.,41.,38.)+.22*latch+.25*scan+(.08+.18*engagement)*disk(p,327.,101.,39.,20.));
            c+=cyan*vec3(.18,.22,.11)*(.42+.33*hum+engagement*.32);
        }else if(actor_id<10){
            float cyan=r(.09,.43,c.b-c.r)*r(.36,.86,c.g+.12);
            float ink=.55+.45*cos(p.y*.026-4.*t);
            vec3 ice=vec3(.29,.82,1.);
            float rune=.14+.26*ink;
            if(actor_id==5){
                float turn=g(2.62,.57)+g(8.67,.66);
                float d=p.x-443.+.191*(p.y-414.);
                float pool=disk(p,323.,347.,66.,79.)*(.45+.44*sin(3.*t))+disk(p,510.,388.,48.,89.)*(.49-.43*sin(3.*t));
                float dogEar=g(2.84,.39)+.95*g(8.81,.42);
                float flap=band(210.,239.,276.,304.,p.x)*band(121.,154.,202.,246.,p.y);
                float crease=p.y-.82*p.x+38.-27.*dogEar;
                c*=1.-.27*flap*dogEar*r(23.,1.,abs(crease-11.));
                c+=vec3(.24,.24,.21)*flap*dogEar*r(6.,1.,abs(crease));
                float sweep=disk(vec2(abs(d)-209.*turn,0.),0.,0.,29.,1.);
                c+=ice*(turn*.114*sweep+.135*pool+.145*turn*disk(vec2(d,p.y),0.,394.,48.,181.));
                rune+=.32*turn;
            }else if(actor_id==6){
                float gaze=disk(p,301.,165.,27.,19.);
                float fold=g(2.13,.61)+.73*g(8.21,.69);
                float line=p.x+.26*(p.y-339.)-220.;
                float cuff=band(308.,333.,396.,432.,p.y);
                c+=vec3(.21,.184,.16)*fold*cuff*(r(7.,0.,abs(line))-r(24.,0.,abs(line-12.)));
                c+=ice*gaze*(.31+.3*g(2.13,.53)-.28*g(4.68,.125));
                rune+=.39*g(2.4,.51)+.38*g(8.47,.54);
            }else if(actor_id==8){
                float mark=g(2.86,1.04)+g(8.87,1.04);
                float shine=disk(p,135.,710.,23.,36.)+disk(p,187.,620.,27.,36.);
                c+=ice*(mark*.8*shine+.14*mark*disk(p,242.,504.,39.,55.));
                rune+=mark*.39;
            }else{
                float lift=g(2.72,.89)+.84*g(8.86,1.1);
                float study=g(5.41,1.18)+.8*g(11.12,.59);
                c+=ice*(.35*disk(p,216.,49.,12.,16.)*(.74+.29*sin(3.*t))+.28*lift*disk(p,67.,133.,37.,35.)+.21*study*disk(p,354.,215.,111.,33.));
                rune+=.3*lift+.23*study;
            }
            c+=cyan*rune*vec3(.42,.56,.25);
        }else if(actor_id<14){
            float x=p.x,y=p.y;
            vec3 hot=vec3(1.,.194,.067);
            float power=.28+.21*sin(4.*t);
            float glint=0.,scan=0.;
            if(actor_id==10){
                float a=280.+19.*sin(2.*t-.78);
                scan=disk(p,a,77.-.406*(a-280.),9.,5.);
                glint=.18*disk(p,280.,77.,32.,14.)+.087*disk(p,183.,281.,36.,9.)*(.5+.5*sin(5.*t));
                power+=.35*(g(2.24,.49)+.71*g(7.81,.49));
            }else if(actor_id==11){
                float a=298.+9.*sin(2.*t+.85);
                scan=disk(p,a,71.-1.21*(a-298.),6.,7.);
                glint=.27*disk(p,300.,70.,21.,24.)+.28*disk(p,171.,258.,41.,12.)*(.54+.45*sin(3.*t-1.42));
                power+=.39*(g(4.09,.75)+.81*g(10.33,.69));
            }else if(actor_id==12){
                float angle=degrees(t-.46*sin(2.*t+.19));
                c=barrel(TEXTURE,c,p,vec2(53.,337.),vec2(18.,23.),angle);
                c=barrel(TEXTURE,c,p,vec2(425.,341.),vec2(22.,27.),-angle);
                float a=304.+40.*sin(2.*t-.38);
                scan=disk(p,a,304.-max(0.,a-304.)*.41,17.,8.);
                glint=.196*disk(p,302.,300.,63.,23.)+disk(p,392.,455.,56.,22.)*(.46+.21*sin(8.*t)+.07*sin(18.*t));
                power+=.21*(1.+sin(5.*t));
            }else if(actor_id==13){
                float a=339.+2.67*sin(2.*t+.58);
                scan=disk(p,a,118.+1.45*sin(3.*t),4.6,4.7);
                glint=disk(p,339.,118.,22.,22.)*(.3+.23*sin(4.*t-1.7));
                float edge=band(679.,700.,745.,754.,x)*r(5.,1.,abs(y-292.-.282*(x-680.)));
                c+=vec3(.46,.29,.26)*disk(p,709.+52.*cos(2.*t),300.,11.,32.)*edge;
                power+=.33*(g(3.17,.54)+.82*g(9.44,.58));
            }
            float emit=r(.36,.79,c.r)*r(.26,.65,c.r-c.g);
            c+=emit*power*vec3(.31,.193,.094)+glint*hot+scan*vec3(.51,.42,.29);
        }else if(actor_id==14){
            float y=p.y;
            vec3 hot=vec3(1.,.194,.067);
            float a=380.+33.*sin(2.*t-1.32);
            float scan=disk(p,a,288.-max(0.,a-375.)*.38,14.,7.);
            float glint=.16*disk(p,378.,286.,56.,19.)+.13*disk(p,273.,219.,38.,19.)*(.65+.35*sin(3.*t));
            if(p.y<125. && p.x<554.){
                for(int i=0;i<8;i++){
                    float col=mod(float(i),4.),row=floor(float(i)/4.);
                    float u=1.48+.241*float(i);
                    float brightness=g(u,.135)+g(u+5.73,.135);
                    vec2 o=vec2(440.+28.18*col,64.-4.31*col+34.0*row);
                    glint+=brightness*(.45*disk(p,o.x,o.y,7.,9.)+.12*disk(p,o.x,o.y,18.,19.));
                }
            }
            float red_mask=r(.36,.79,c.r)*r(.26,.65,c.r-c.g);
            c+=red_mask*(.26+.2*w(3.,.42))*vec3(.31,.193,.094)+glint*hot+scan*vec3(.51,.42,.29);
        }else if(actor_id==15){
            float vein=r(.057,.24,c.b-c.g)*r(.04,.25,c.b);
            float wave=.55+.45*sin(.019*p.x+.021*p.y-4.*t);
            c=eye(TEXTURE,c,p,vec2(146.,386.),vec2(66.,90.),.12,1.);
            c=eye(TEXTURE,c,p,vec2(340.,166.),vec2(20.,27.),-.28,1.);
            c=eye(TEXTURE,c,p,vec2(405.,241.),vec2(22.,27.),.43,1.);
            float arms=r(418.,563.,p.x)+r(525.,644.,p.y);
            float track=g(3.21,.68)+g(9.84,.77);
            float spots=r(.16,.42,c.r)*r(.24,.56,c.b);
            c+=vein*arms*wave*wave*(.044+.241*spots)*violet;
            c+=vein*(.019+.061*track)*violet;
        }else if(actor_id==16){
            c=hulk_eye(TEXTURE,c,p,vec2(286.,187.),vec2(26.,22.),.05);
            c=hulk_eye(TEXTURE,c,p,vec2(345.,109.),vec2(12.,10.),-.12);
            c=hulk_eye(TEXTURE,c,p,vec2(379.,161.),vec2(14.,11.),.14);
            c=hulk_eye(TEXTURE,c,p,vec2(237.,238.),vec2(12.,11.),.04);
            c=hulk_eye(TEXTURE,c,p,vec2(364.,221.),vec2(15.,11.),.22);
            float vein=r(.057,.24,c.b-c.g)*r(.04,.25,c.b);
            c+=vec3(.62,.152,1.)*vein*(.115*disk(p,290.,319.,87.,76.)+.072*disk(p,441.,120.,165.,83.))*(.5+.47*w(2.,.85));
        }
        COLOR=tint*vec4(clamp(c*(1.+shading),0.,1.),raw.a);
    }
}
