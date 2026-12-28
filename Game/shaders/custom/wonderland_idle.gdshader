// Mesh poses in the drawing units of the approved Wonderland study.
// A shared shader moves the original textures. Only the local clock changes per tick.
shader_type canvas_item;
render_mode unshaded;
uniform int actor_id;
uniform float seconds;
uniform vec2 design_size;
varying vec4 tint;
varying float shading;
varying float steam_layer;
varying vec2 nozzle;
varying vec2 port_l;
varying vec2 port_r;


float wave(float t, float count, float lag) {
    return sin(TAU*count*(t-lag)/12.0);
}
float beat(float t, float center, float width) {
    float dt=(mod(t-center+6.0,12.0)-6.0)/width;
    return exp(-0.5*dt*dt);
}
float ramp(float a, float b, float x) {
    float u=clamp((x-a)/(b-a),0.0,1.0);
    return u*u*(3.0-2.0*u);
}
float box(float a,float b,float c,float d,float x) {
    return ramp(a,b,x)*ramp(d,c,x);
}
void shift_by(inout vec2 p,float weight,float dx,float dy) {
    p+=weight*vec2(dx,dy);
}
vec2 rotate_at(vec2 p,float px,float py,float degrees_in) {
    vec2 d=p-vec2(px,py);
    float a=radians(degrees_in);
    float s=sin(a), c=cos(a);
    return vec2(px,py)+vec2(c*d.x-s*d.y,s*d.x+c*d.y);
}
void pivot_at(inout vec2 p,float weight,float px,float py,float degrees_in) {
    p=mix(p,rotate_at(p,px,py,degrees_in),weight);
}
void solid(inout vec2 p,vec2 rest,float weight,float px,float py,float angle,float dx,float dy) {
    p=mix(p,rotate_at(rest,px,py,angle)+vec2(dx,dy),weight);
}

float lock_weight(float x,float y,float px,float py,float w,float h) {
    return ramp(1.05*w,.39*w,abs(x-px))*box(py,py+h*.55,py+h,py+h+41.,y);
}

vec3 pose_guard(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    float chest=ramp(725.,422.,y);
    float page=ramp(425.,247.,y)*ramp(308.,376.,x);
    float corner=ramp(173.,32.,y)*ramp(411.,619.,x);
    float curl=ramp(410.,298.,x)*box(361.,420.,469.,492.,y);
    float hem=box(313.,350.,527.,555.,x)*box(403.,486.,537.,604.,y);
    float arm=box(543.,573.,636.,669.,x)*box(204.,263.,359.,397.,y);
    float bow=ramp(522.,649.,y)*ramp(625.,665.,x);
    float tip=ramp(652.,744.,x)*ramp(510.,563.,y);
    float cap=ramp(404.,187.,y)*ramp(311.,422.,x);
    float shaft=ramp(56.,14.,abs(y-337.5-(x-263.)*.456))*box(166.,217.,659.,753.,x);
    shaft=max(shaft,ramp(76.,29.,length(vec2(x-263.,y-346.))));
    shaft=max(shaft,ramp(76.,29.,length(vec2(x-568.,y-482.))));
    float toe=ramp(688.,542.,y)*ramp(431.,537.,y);
    shaft=max(shaft,(z==1. ? 1. : 0.)*ramp(294.,248.,x));
    shaft=max(shaft,(z==2. ? 1. : 0.)*ramp(579.,616.,x)*ramp(439.,488.,y));
    float b=wave(t,4.,.34)+.18*wave(t,8.,.28);
    float sway=wave(t,2.,1.3);
    float salute=beat(t,3.54,.59)+.76*beat(t,9.52,.68);
    float wary=beat(t,5.91,.73)+.64*beat(t,10.82,.46);
    float w_snap=beat(t,7.48,.21)-.46*beat(t,7.86,.22);
    shift_by(pos,toe,-3.3*b,2.*b);
    pivot_at(pos,chest,433.,560.,1.49*sway-1.42*wary);
    shift_by(pos,chest,3.*sway-7.*wary,-8.7*b+5.*wary-4.5*salute);
    shift_by(pos,arm,3.6*b,3.4*wave(t,4.,.83)+7.*salute);
    pivot_at(pos,page,455.,305.,1.66*wave(t,2.,.61)+2.8*wary-1.6*salute);
    shift_by(pos,cap,1.9*b+6.*w_snap,2.*wave(t,4.,.15));
    pivot_at(pos,corner,509.,109.,6.*wave(t,3.,.7)-7.*salute+6.5*w_snap);
    shift_by(pos,corner,9.*wave(t,2.,1.17)-11.*w_snap,-4.*b+9.*w_snap);
    pivot_at(pos,curl,361.,437.,6.3*wave(t,4.,.6)-6.5*salute);
    shift_by(pos,hem,5.7*wave(t,3.,.8),5.*wave(t,4.,.69));
    float angle=1.38*wave(t,3.,.59)+3.18*salute-1.63*wary+.82*w_snap;
    solid(pos,vec2(x,y),shaft,407.,402.,angle,5.2*sway-6.*wary,-5.*b-6.*salute+2.6*wary);
    pivot_at(pos,bow,666.,533.,6.*wave(t,4.,.8)+5.7*wave(t,3.,1.1)-5.6*salute);
    shift_by(pos,tip,4.7*wave(t,4.,1.1),10.*wave(t,3.,1.38));
    return vec3(pos,page*(.035*sway+.044*wary)+.061*corner*wave(t,3.,.66));
}

vec3 pose_hare(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    float body=ramp(703.,459.,y);
    float nose=box(84.,150.,219.,264.,x)*box(259.,301.,346.,363.,y);
    float paw=ramp(318.,267.,x)*box(344.,412.,501.,557.,y);
    float fur=box(256.,308.,388.,451.,x)*box(269.,337.,408.,471.,y);
    float head=ramp(394.,294.,x)*ramp(409.,322.,y);
    float tails=ramp(430.,654.,x)*box(396.,473.,686.,781.,y);
    float w_over=ramp(637.,424.,y)*ramp(363.,499.,x);
    float bunny=box(392.,443.,486.,523.,x)*box(532.,568.,596.,639.,y);
    float stride=box(157.,221.,291.,340.,x)*box(491.,588.,649.,696.,y);
    float ease=ramp(306.,455.,x);
    float ear1=(z==1. ? 1. : 0.)*ramp(319.,534.,x);
    float ear2=(z==2. ? 1. : 0.)*ramp(319.,549.,x);
    float tips=(z==1. ? 1. : 0.)*ramp(477.,619.,x);
    float crown=max(head,(z==1. || z==2. ? 1. : 0.)*ramp(307.,363.,x));
    float sleeve=w_over*(z!=1. ? 1. : 0.)*(z!=2. ? 1. : 0.);
    tails*=(z!=3. ? 1. : 0.);
    tails*=1.-ramp(548.,660.,y)*ramp(644.,601.,x);
    float w_clock=(z==3. ? 1. : 0.)*ramp(330.,379.,y+clamp((x-490.)*.64,0.,66.));
    float p=t*2.*3.14159265359/12.;
    float b=wave(t,5.,.11)+.2*wave(t,10.,.21);
    float dart=beat(t,2.52,.47)+.86*beat(t,7.09,.57)+.47*beat(t,10.13,.37);
    float w_check=beat(t,4.71,.69)+.72*beat(t,9.19,.52);
    float glance=ramp(4.09,4.32,t)*ramp(5.18,5.02,t)+.88*ramp(8.76,8.96,t)*ramp(9.68,9.5,t);
    float snap=beat(t,5.29,.109)+.77*beat(t,9.76,.115);
    float twitch=beat(t,1.26,.14)-.36*beat(t,1.49,.12)+.8*beat(t,5.66,.19)+.75*beat(t,8.35,.17);
    float tick=wave(t,22.,.031);
    // Neck, nose and ears lead the little shifts of weight.
    pivot_at(pos,stride,256.,634.,-2.9*b+4.*dart);
    shift_by(pos,nose,1.6*tick,1.1*wave(t,17.,.03)-1.9*twitch);
    pivot_at(pos,paw,198.,451.,4.5*wave(t,5.,.46)+6.*w_check-7.5*dart);
    shift_by(pos,paw,-5.*dart,5.*wave(t,5.,.58));
    shift_by(pos,fur,4.*wave(t,5.,.64),3.7*wave(t,4.,.45));
    pivot_at(pos,crown,268.,277.,1.6*wave(t,3.,.42)-3.4*w_check+2.4*dart);
    pivot_at(pos,crown,280.,342.,-5.7*glance+2.*snap);
    shift_by(pos,crown,10.7*glance-2.9*snap,8.4*glance-1.6*snap);
    shift_by(pos,crown,-8.*dart+4.*w_check,-4.*b+4.*w_check);
    pivot_at(pos,ear1,308.,209.,-2.25*wave(t,4.,.62)-4.5*twitch-2.7*dart);
    pivot_at(pos,ear2,309.,222.,-1.6*wave(t,4.,.81)-1.3*twitch-1.45*dart);
    shift_by(pos,tips,0.,8.*wave(t,5.,.73)-8.1*twitch);
    pivot_at(pos,tails,432.,517.,4.6*wave(t,4.,.76)+5.*dart-4.*w_check);
    shift_by(pos,tails,6.*wave(t,4.,.36),9.*wave(t,5.,.69));
    shift_by(pos,bunny,4.*b,-5.7*wave(t,6.,.47));
    shift_by(pos,body,-10.*dart+5.*w_check+4.4*wave(t,3.,.29),-8.3*b+9.*dart-5.*w_check);
    // Pocket watch swings from the same moving ring as the chain.
    shift_by(pos,sleeve,3.*b+4.*w_check,-7.*wave(t,4.,.42)-16.*w_check);
    float swing=-6.1+7.3*sin(7.*p+.26*sin(2.*p))+1.9*wave(t,4.,.58)-5.6*w_check;
    solid(pos,vec2(x,y),w_clock,515.,290.,swing,-10.*dart+9.*w_check+4.4*wave(t,3.,.29)+3.*b,-8.3*b+9.*dart-21.*w_check-7.*wave(t,4.,.42));
    return vec3(pos,.036*b*body+.059*wave(t,4.,.68)*tails);
}

vec3 pose_pot(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    float body=ramp(780.,686.,y);
    float lid=(z==1. ? 1. : 0.);
    float b=wave(t,4.,.28);
    float rock=beat(t,2.38,.63)+beat(t,7.44,.85)+.53*beat(t,10.48,.55);
    float steam=beat(t,3.54,.48)+beat(t,8.48,.52);
    // A heavy porcelain lid rattles, lifts in the steam, then seats in two rebounds.
    float lift=beat(t,3.46,.21)+.53*beat(t,3.94,.119)+.24*beat(t,4.27,.082);
    lift+=1.17*beat(t,8.34,.24)+.58*beat(t,8.88,.124)+.22*beat(t,9.21,.087);
    float tension=beat(t,2.9,.37)+beat(t,7.73,.41);
    float rattle=tension*wave(t,49.,.31);
    pivot_at(pos,lid,557.,248.,1.65*lift+.22*rattle);
    shift_by(pos,lid,4.2*lift+2.6*rattle,-16.5*lift-1.4*abs(rattle));
    pivot_at(pos,body,524.,719.,1.77*b-2.48*rock+1.54*steam);
    shift_by(pos,body,3.*b,-4.5*wave(t,4.,.39)+6.*rock-5.8*steam);
    return vec3(pos,.028*body*b+.045*lift*lid);
}

vec3 pose_topiary(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    float chest=ramp(618.,360.,y);
    float rib=box(103.,185.,407.,608.,x)*box(214.,265.,430.,515.,y);
    float sternum=box(82.,182.,285.,371.,x)*box(195.,298.,402.,517.,y);
    float back=box(319.,487.,669.,768.,x)*ramp(545.,324.,y);
    float thigh=box(450.,546.,645.,738.,x)*box(290.,383.,449.,589.,y);
    float ear1=box(111.,157.,184.,215.,x)*ramp(132.,75.,y);
    float ear2=box(181.,226.,308.,361.,x)*ramp(148.,78.,y);
    float head=ramp(418.,248.,x)*ramp(330.,177.,y);
    float cheek=box(176.,216.,310.,364.,x)*box(123.,162.,210.,265.,y);
    float grin=box(124.,175.,207.,242.,x)*box(171.,186.,215.,246.,y);
    float heel=box(346.,467.,518.,574.,x)*box(412.,473.,537.,604.,y);
    float trunk=ramp(631.,797.,x)*ramp(484.,354.,y);
    float rosette=ramp(318.,144.,y)*ramp(613.,762.,x);
    float tufts=box(174.,227.,653.,773.,x)*ramp(409.,322.,y);
    float wind=(x*.009+y*.012);
    // The whole upper curl passes behind the space above the back.
    trunk=max(trunk,(z==1. ? 1. : 0.)*ramp(336.,240.,y));
    float tip=(z==1. ? 1. : 0.)*box(812.,862.,921.,984.,x)*box(102.,143.,221.,263.,y);
    float p=2.*3.14159265359*t/12.;
    float b=wave(t,3.,.43)+.19*wave(t,6.,.42);
    float look=beat(t,2.94,.72)+.79*beat(t,8.63,.66);
    float smile=beat(t,4.38,.91)+.81*beat(t,9.7,.73);
    float flick=beat(t,1.37,.153)-.53*beat(t,1.61,.12)+.75*beat(t,6.51,.19)+.82*beat(t,10.86,.13);
    pivot_at(pos,ear1,184.,107.,-8.*flick+2.7*wave(t,5.,.24));
    pivot_at(pos,ear2,267.,128.,10.*flick+4.*wave(t,4.,.19));
    shift_by(pos,cheek,3.4*wave(t,4.,.38),3.7*wave(t,4.,.71));
    shift_by(pos,grin,5.6*smile,-4.2*smile);
    pivot_at(pos,head,259.,228.,2.2*wave(t,2.,.8)+5.7*look-1.7*smile);
    shift_by(pos,head,-12.*look+3.*b,-4.*b-3.1*look);
    shift_by(pos,rib,5.6*b,(y-337.)*.048*b);
    shift_by(pos,sternum,-6.2*b,4.*wave(t,3.,.67));
    shift_by(pos,heel,4.6*wave(t,2.,.7),2.6*b);
    pivot_at(pos,thigh,568.,374.,-2.36*b+4.*look);
    shift_by(pos,back,4.*wave(t,2.,.86),-5.2*wave(t,3.,.98)+4.2*look);
    shift_by(pos,tufts,2.9*sin(4.*p-wind),2.3*cos(4.*p-wind));
    shift_by(pos,chest,-6.2*wave(t,2.,.44)-4.*look,-8.7*b+4.1*smile);
    pivot_at(pos,tip,913.,188.,11.*wave(t,3.,1.14)+8.*smile);
    pivot_at(pos,rosette,839.,168.,-9.*wave(t,3.,1.37)+7.6*look);
    pivot_at(pos,trunk,730.,363.,8.6*wave(t,2.,.67)+3.3*wave(t,3.,.78)-3.4*smile);
    shift_by(pos,rosette,14.*wave(t,2.,1.1),8.8*wave(t,3.,1.41));
    return vec3(pos,.032*b*rib+.048*wave(t,2.,1.27)*trunk+.024*tufts*cos(wind-4.*p));
}

vec3 pose_duchess(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    float body=ramp(846.,377.,y);
    float stays=box(233.,309.,401.,455.,x)*box(193.,245.,323.,405.,y);
    float head=box(252.,321.,436.,507.,x)*ramp(304.,194.,y);
    float hair=box(415.,477.,538.,572.,x)*box(147.,209.,309.,347.,y);
    float hat=ramp(326.,144.,y);
    float curl=ramp(454.,637.,x)*ramp(133.,87.,y);
    float brim=box(489.,605.,747.,770.,x)*ramp(298.,186.,y);
    float train=ramp(566.,671.,x)*box(202.,249.,354.,380.,y);
    float sleeve=ramp(307.,186.,x)*ramp(432.,345.,y);
    float wrist=ramp(243.,182.,x)*box(255.,284.,306.,330.,y);
    float handMask=box(449.,500.,583.,630.,x)*box(349.,426.,504.,594.,y);
    float pleat=box(372.,529.,708.,833.,y)*ramp(107.,314.,abs(x-412.));
    float hem=box(655.,829.,880.,930.,y)*ramp(51.,327.,abs(x-429.));
    float inner=box(162.,209.,245.,291.,x)*box(621.,676.,725.,778.,y);
    float key=box(180.,219.,245.,282.,x)*box(681.,707.,734.,772.,y);
    float fingers=box(575.,610.,627.,650.,x)*box(744.,799.,827.,862.,y);
    float lag=x*.009+y*.003;
    float lanyard=(z==1. ? 1. : 0.)*ramp(320.,493.,y)*ramp(143.,102.,x);
    float ring=(z==1. ? 1. : 0.)*ramp(301.,343.,y);
    float keys=(z==1. ? 1. : 0.)*ramp(347.,389.,y)*ramp(489.,449.,y)*ramp(102.,131.,x);
    float p=t*2.*3.14159265359/12.;
    float b=wave(t,3.,.44)+.15*wave(t,6.,.45);
    float tease=beat(t,3.55,.97)+.88*beat(t,9.74,.81);
    float w_listen=beat(t,6.37,.91)+.61*beat(t,11.06,.53);
    float hand=beat(t,2.44,.63)+beat(t,7.99,.86);
    float swing=wave(t,5.,.82)+.48*wave(t,3.,.72);
    pivot_at(pos,keys,145.,354.,3.6*wave(t,6.,1.05)-2.*tease);
    pivot_at(pos,lanyard,127.,357.,6.4*wave(t,4.,.93)+7.1*tease);
    shift_by(pos,lanyard,10.4*sin(4.*p-y*.021),4.3*wave(t,4.,1.33));
    pivot_at(pos,ring,142.,321.,7.8*swing-6.1*beat(t,3.04,.55)+3.6*tease);
    pivot_at(pos,wrist,145.,320.,4.7*tease-2.6*b);
    shift_by(pos,max(sleeve,ring),-6.*b-9.*tease,-15.*tease-4.1*wave(t,3.,.71));
    shift_by(pos,handMask,4.4*wave(t,3.,.7),-5.3*hand);
    pivot_at(pos,inner,225.,658.,3.8*swing+6.1*hand);
    pivot_at(pos,key,235.,681.,8.1*wave(t,6.,.86)+3.5*w_listen);
    shift_by(pos,inner,0.,-6.8*hand);
    shift_by(pos,fingers,-6.*hand,4.6*wave(t,4.,.84));
    shift_by(pos,pleat,6.1*sin(2.*p-lag),4.6*wave(t,3.,.87));
    shift_by(pos,hem,6.8*sin(2.*p-lag),3.7*sin(3.*p-lag));
    pivot_at(pos,lock_weight(x,y,201.,190.,32.,63.),201.,190.,4.20*wave(t,5.,0.61)+2.7*wave(t,2.,.48));
    pivot_at(pos,lock_weight(x,y,491.,133.,30.,61.),491.,133.,4.64*wave(t,5.,0.73)+2.7*wave(t,2.,.48));
    pivot_at(pos,lock_weight(x,y,554.,196.,29.,79.),554.,196.,5.08*wave(t,5.,0.85)+2.7*wave(t,2.,.48));
    pivot_at(pos,lock_weight(x,y,657.,242.,34.,72.),657.,242.,4.20*wave(t,5.,0.97)+2.7*wave(t,2.,.48));
    pivot_at(pos,lock_weight(x,y,380.,403.,30.,51.),380.,403.,4.64*wave(t,5.,1.09)+2.7*wave(t,2.,.48));
    pivot_at(pos,lock_weight(x,y,631.,681.,41.,62.),631.,681.,5.08*wave(t,5.,1.21)+2.7*wave(t,2.,.48));
    shift_by(pos,stays,(x-352.)*.028*b,-2.5*b);
    pivot_at(pos,hair,463.,188.,4.3*wave(t,3.,.87)-3.4*w_listen);
    pivot_at(pos,curl,563.,61.,5.1*wave(t,3.,1.13)+6.8*w_listen);
    shift_by(pos,curl,7.8*wave(t,2.,.81),-3.1*tease);
    shift_by(pos,brim,4.*wave(t,3.,.85),5.2*wave(t,3.,.77));
    pivot_at(pos,train,632.,219.,6.9*wave(t,4.,1.21)-6.4*tease);
    pivot_at(pos,hat,386.,156.,1.67*wave(t,2.,.59)+2.53*w_listen);
    pivot_at(pos,head,400.,206.,1.27*b-2.6*tease);
    shift_by(pos,head,-5.7*w_listen,-2.3*b);
    pivot_at(pos,body,371.,383.,1.6*wave(t,2.,.27)+1.4*tease-1.6*w_listen);
    shift_by(pos,body,6.3*wave(t,2.,.68)-5.9*w_listen,-8.7*b+3.1*tease);
    return vec3(pos,.036*wave(t,3.,.28)*hat+.028*pleat*wave(t,2.,.59)+.027*stays*b);
}

void vertex() {
    tint=COLOR;
    // UV columns identify separate limbs. Two extra rows put the steam
    // and the inside of the pot behind the moving porcelain.
    float row=floor((UV.y+.5)*.5);
    float zone=floor((UV.x+.5)*.5);
    UV-=2.*vec2(zone,row);
    steam_layer=row;
    nozzle=vec2(0.);
    port_l=vec2(0.);
    port_r=vec2(0.);
    vec3 pose;
    if (row==1.) {
        pose=vec3(VERTEX,0.);
        nozzle=pose_pot(vec2(100.,311.),seconds,0.).xy;
        port_l=pose_pot(vec2(379.,253.),seconds,0.).xy;
        port_r=pose_pot(vec2(743.,242.),seconds,0.).xy;
    } else if (actor_id==0) pose=pose_guard(VERTEX,seconds,zone);
    else if (actor_id==1) pose=pose_hare(VERTEX,seconds,zone);
    else if (actor_id==2) pose=pose_pot(VERTEX,seconds,zone);
    else if (actor_id==3) pose=pose_topiary(VERTEX,seconds,zone);
    else pose=pose_duchess(VERTEX,seconds,zone);
    VERTEX=pose.xy;
    shading=row==2. ? 2.+zone : pose.z;
}

float pulse(float t,float w) {
    float x=(mod(seconds-t+6.,12.)-6.)/w;
    return exp(-.5*x*x);
}
float glow(vec2 p,vec2 span){
    vec2 k=p/span;
    return exp(-dot(k,k));
}

// Fur, porcelain and paper have different lid colors and lash angles.
vec3 lid(vec3 c,vec2 p,vec2 center,vec2 radius,float tilt,float k,vec3 skin,vec3 ink){
    if(k<.01)return c;
    vec2 d=p-center;
    vec2 v=vec2(d.x,d.y-tilt*d.x)/radius;
    float arc=1.-v.x*v.x;
    float q=.86*arc+.23;
    float mask=(1.-smoothstep(.88,1.08,abs(v.x)))*(1.-smoothstep(q-.19,q+.12,abs(v.y)));
    float edge=mix(-q-.2,.85*q+.29,k);
    float line=smoothstep(-1.3,1.2,(edge-v.y)*radius.y);
    float border=abs((edge-.61*k-v.y)*radius.y);
    vec3 fill=skin*(.879+.121*smoothstep(-.85,.35,v.y));
    fill=mix(ink,fill,smoothstep(.72,2.1,border));
    return mix(c,fill,line*mask*smoothstep(.01,.21,k));
}
float secondHand(vec2 p){
    float tick=seconds*5.;
    float phase=floor(tick)+smoothstep(.75,1.,fract(tick));
    float a=phase*6.28318530718/60.-.29;
    vec2 q=p-vec2(615.3,436.6);
    q=vec2(q.x*1.16-q.y*.19,q.y*.97);
    vec2 dir=vec2(sin(a),-cos(a));
    float d=length(q-dir*clamp(dot(q,dir),-9.,41.));
    return max(1.-smoothstep(.51,1.52,d),1.-smoothstep(2.2,3.8,length(q)));
}
float flash(vec2 d,float k){
    vec2 r=mat2(vec2(.954,-.3),vec2(.3,.954))*d;
    return k*(.85*glow(d,vec2(4.))+.38*glow(r,vec2(16.,1.44))+.50*glow(r,vec2(1.33,13.)));
}
// Steam rises in two turning ribbons with a pale rim and translucent core.
float curl(vec2 p,float t,float k,float height,float strength){
    float y=-p.y/height;
    if(y<0. || y>1.)return 0.;
    float phase=8.*y-4.*t+1.84*k;
    float sw=sin(phase)+.28*sin(phase*1.78+3.12*t-1.6);
    float x=p.x+(14.+12.*k)*y-(3.+30.*y)*sw-11.*k-7.*y*sin(3.*t+2.*k);
    float w=(6.7+6.*strength+12.*y)*(.86+.21*cos(phase));
    float edge=abs(x)/w;
    float f=smoothstep(.0,.13,y)*(1.-smoothstep(.59,1.,y))*(.73+.24*sin(6.7*y-5.*t+k*2.7));
    return f*(.76*exp(-edge*edge)+.22*(1.-smoothstep(.77,1.08,edge))+.27*exp(-1.6*pow(abs(edge-.9)*3.,2.)));
}
void fragment() {
    vec2 p=UV*design_size;
    float t=seconds*6.28318530718/12.;
    if (steam_layer>.5 && steam_layer<1.5) {
        // Convert offsets to the review scale. Each emitter follows its own joint.
        float heat=pulse(3.54,.48)+pulse(8.48,.52);
        vec2 s=(p-nozzle)*.831;
        float vapor=curl(s,t,-.81,159.+94.*heat,heat)+curl(s,t,.73,188.+61.*heat,heat);
        float vent=curl((p-port_l)*.831+vec2(15.,0.),t,-1.2,116.,.71)
                  +curl((p-port_r)*.831-vec2(15.,0.),t,1.38,88.,.73);
        float a=clamp(vapor*(.68+.21*heat),0.,.91);
        float b=clamp(.81*(pulse(3.66,.35)+pulse(8.61,.39))*vent,0.,.76);
        COLOR=tint*vec4(mix(vec3(1.,.978,.958),vec3(.99,.93,.909),b),a+b-a*b);
    } else if (steam_layer>1.5) {
        // The narrow opening below the lid is shaded in its own strip.
        float y=clamp(shading-2.,0.,1.);
        float hollow=smoothstep(374.,439.,p.x)*(1.-smoothstep(687.,745.,p.x));
        vec3 inside=mix(vec3(.115,.083,.162),vec3(.46,.196,.137),hollow*y);
        inside+=vec3(.32,.23,.112)*pow(1.-y,4.)*hollow;
        inside+=vec3(.603,.414,.212)*smoothstep(.78,.97,y);
        float side=min(p.x-372.,748.-p.x);
        COLOR=tint*vec4(inside,smoothstep(.0,3.8,side-5.*sin(3.141593*y)));
    } else {
        vec4 raw=texture(TEXTURE,UV);
        if(raw.a<.03) discard;
        vec3 c=raw.rgb*(1.+shading);
        vec3 purple=vec3(.132,.073,.213);
        vec3 paper=vec3(.934,.856,.877);
        float gold=smoothstep(.05,.268,c.r-c.b)*smoothstep(.24,.79,c.r);

        if(actor_id==0){
            float alert=pulse(5.91,.73)+.64*pulse(10.82,.46);
            float blink=max(pulse(1.84,.058),pulse(7.46,.079));
            vec3 wl_mask=vec3(.292,.192,.471);
            c=lid(c,p,vec2(496.,242.),vec2(17.,8.),-.48,blink,wl_mask,purple);
            c=lid(c,p,vec2(431.,252.),vec2(16.,7.3),.39,blink,wl_mask,purple);
            c+=vec3(.23,.148,.362)*alert*(glow(p-vec2(492.,242.),vec2(20.,9.))+glow(p-vec2(431.,252.),vec2(19.,9.)));
            float edge=1.-smoothstep(238.,324.,p.x);
            c+=vec3(.257,.234,.222)*edge*glow(vec2(p.x-.49*p.y-36.+156.*sin(t*2.-2.49),0.),vec2(19.,1.))*(pulse(3.43,.48)+pulse(9.43,.46));
            c+=flash(p-vec2(158.,290.),pulse(3.53,.141)+pulse(9.54,.12))*vec3(.94,.787,.612);
        }else if(actor_id==1){
            float blink=max(max(pulse(1.3,.055),pulse(4.02,.079)),max(pulse(7.69,.062),pulse(10.36,.083)));
            float glance=ramp(4.09,4.32,seconds)*ramp(5.18,5.02,seconds)+.88*ramp(8.76,8.96,seconds)*ramp(9.68,9.5,seconds);
            vec2 eye=p-vec2(254.,291.);
            float slit=ramp(22.,11.,abs(eye.x))*ramp(11.5,5.,abs(eye.y+.63*eye.x));
            c=mix(c,texture(TEXTURE,(p-vec2(4.85,-1.69)*slit*glance)/design_size).rgb*(1.+shading),slit*glance);
            c=lid(c,p,vec2(252.4,291.),vec2(19.,10.),-.73,blink,paper,purple);
            c=lid(c,p,vec2(199.,307.6),vec2(7.4,6.6),.86,blink,vec3(.82,.702,.759),purple);
            c=mix(c,vec3(.58,.226,.083),secondHand(p));
            float wl_check=pulse(4.71,.69)+pulse(9.19,.52);
            vec2 d=p-vec2(611.,441.);
            float rim=1.-smoothstep(.93,1.08,length(d/vec2(58.,68.)));
            float gleam=glow(vec2(d.x+.47*d.y-78.*sin(4.*t+.9),0.),vec2(13.,1.));
            c+=vec3(.25,.213,.18)*rim*gleam*(.4+.68*wl_check);
            c+=vec3(1.,.817,.456)*flash(p-vec2(577.,362.),pulse(4.68,.14)+pulse(9.12,.16));
        }else if(actor_id==2){
            float blink=max(max(pulse(1.91,.09),pulse(3.47,.12)),max(pulse(8.35,.14),pulse(10.9,.079)));
            vec3 china=vec3(.994,.935,.925);
            c=lid(c,p,vec2(416.,415.),vec2(49.,19.),-.322,blink,china,vec3(.087,.096,.292));
            c=lid(c,p,vec2(309.,398.),vec2(18.,12.7),1.04,blink,china,vec3(.104,.095,.297));
            float boil=pulse(3.36,.53)+pulse(8.34,.62);
            c+=vec3(.323,.105,.043)*boil*glow(p-vec2(98.,306.),vec2(51.,29.));
            c+=vec3(.26,.196,.084)*gold*glow(vec2(p.x+.28*p.y-645.-505.*sin(2.*t-.78),0.),vec2(64.,1.));
            c+=vec3(.85,.711,.538)*flash(p-vec2(569.,31.),pulse(3.51,.23)+pulse(8.32,.19));
        }else if(actor_id==3){
            float slow=max(pulse(3.84,.142),pulse(9.18,.18));
            float blink=max(slow,pulse(1.32,.089));
            float smile=pulse(4.38,.91)+.81*pulse(9.7,.73);
            float eye=glow(p-vec2(175.,162.),vec2(27.,15.));
            c+=eye*vec3(.175,.226,.373)*smile;
            c=lid(c,p,vec2(176.,162.4),vec2(24.,12.5),-.45,blink,vec3(.844,.797,.96),purple);
            float grin=glow(p-vec2(166.,208.),vec2(48.,17.));
            c+=vec3(.17,.18,.27)*smile*grin;
            float pollen=glow(p-vec2(314.,260.),vec2(19.))+glow(p-vec2(637.,313.),vec2(19.))+
                glow(p-vec2(720.,176.),vec2(19.))+glow(p-vec2(816.,76.),vec2(19.));
            c+=vec3(.28,.183,.092)*pollen*(.5+.5*cos(t*3.-p.x*.016));
        }else{
            float blink=max(pulse(2.49,.091),max(pulse(6.45,.117),pulse(10.25,.076)));
            c=lid(c,p,vec2(374.,165.),vec2(10.7,5.3),-.29,blink,vec3(.887,.684,.717),vec3(.214,.073,.165));
            float invitation=pulse(2.44,.63)+pulse(7.99,.86);
            float glint=glow(vec2(p.x+.22*p.y-504.-363.*sin(t*2.+.43),0.),vec2(48.,1.));
            c+=vec3(.38,.275,.14)*gold*glint;
            c+=vec3(.93,.795,.52)*(flash(p-vec2(144.,355.),pulse(3.23,.19)+pulse(9.31,.17))+
                 flash(p-vec2(237.,703.),pulse(2.44,.18)+pulse(7.99,.19)));
            // A warm light passes behind the staircase doors when the key hand rises.
            float corridor=glow(p-vec2(296.,493.-16.*sin(3.*t)),vec2(22.,32.));
            float stair=glow(p-vec2(599.+13.*sin(4.*t),577.-24.*cos(4.*t)),vec2(19.,27.));
            float lock=glow(p-vec2(454.,793.),vec2(21.,27.));
            // Hinge the small lilac door on the left edge and reveal the painted staircase.
            float ajar=ramp(3.12,3.83,seconds)*ramp(5.16,4.57,seconds)+.84*ramp(8.79,9.33,seconds)*ramp(10.49,10.02,seconds);
            if(ajar>.001 && p.x>265. && p.x<345. && p.y>761. && p.y<904.){
                float hinge=281.7-.077*(p.y-815.);
                float u=(p.x-hinge)/52.;
                float top=769.+24.*(1.-sqrt(max(0.,1.-pow(abs(2.*u-1.),2.))));
                float bottom=901.-21.*u+8.*u*u;
                float arch=box(-.02,.025,.99,1.02,u)*box(top-1.,top+1.,bottom-2.,bottom,p.y);
                float span=1.-.33*ajar;
                float f=clamp(u/span,0.,1.);
                vec2 mapped=vec2(hinge+52.*f,p.y-4.*f*ajar);
                vec3 panel=texture(TEXTURE,mapped/design_size).rgb*(1.+shading)*vec3(1.-.14*ajar,1.-.19*ajar,1.-.065*ajar);
                vec2 view=vec2(583.+31.*u,551.+.83*(p.y-768.));
                vec3 hall=texture(TEXTURE,view/design_size).rgb*vec3(.73,.71,.86);
                hall+=vec3(.31,.18,.061)*glow(p-vec2(324.,830.),vec2(16.,33.))*ajar;
                float gap=smoothstep(span-.018,span+.018,u);
                vec3 inside=mix(panel,hall,gap);
                inside+=vec3(.29,.18,.063)*ajar*ramp(.036,.004,abs(u-span));
                c=mix(c,inside,arch*ramp(0.,.12,ajar));
            }
            float path=glow(p-vec2(615.,822.),vec2(11.,61.));
            c+=vec3(.35,.294,.13)*(stair*(.37+.63*invitation)+lock*pulse(6.37,.57));
            c+=vec3(.206,.172,.434)*(corridor*invitation+path*(.57+.4*sin(3.*t+.2)));
        }
        COLOR=tint*vec4(c,raw.a>.97?1.:raw.a);
    }
}
