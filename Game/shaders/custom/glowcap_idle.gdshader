// Mesh poses in the drawing units of the approved Glowcap Caverns study.
// A shared shader moves the original textures. Only the local clock changes per tick.
shader_type canvas_item;
render_mode unshaded;
uniform int actor_id;
uniform float seconds;
uniform vec2 design_size;
varying vec4 tint;
varying float shading;
varying float motes;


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

// Each stem bends about its root. The diffuse weights keep the base attached.
float stem(float x,float y,float px,float py,float w,float h) {
    return ramp(w*1.1,w*.51,abs(x-px))*ramp(py+4.,py-h*.58,y);
}
float crest_weight(float x,float y,float px,float py,float w,float h) {
    return ramp(w*1.14,w*.54,abs(x-px))*ramp(py+4.,py-h*.47,y);
}

vec3 pose_puffcap(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    float body=ramp(556.,398.,y);
    float crown=ramp(430.,311.,y);
    float face=box(325.,405.,508.,578.,x)*box(288.,350.,453.,496.,y);
    float brim=ramp(64.,294.,abs(x-508.))*ramp(465.,371.,y);
    float gills=ramp(450.,309.,y)*ramp(259.,351.,y);
    float w_far=box(285.,342.,385.,421.,x)*ramp(385.,467.,y)*ramp(546.,507.,y);
    float w_near=box(539.,599.,683.,721.,x)*box(362.,441.,505.,547.,y);
    float belly=box(367.,413.,549.,613.,x)*box(398.,449.,491.,550.,y);
    float skull=ramp(409.,197.,y);
    float rolloff=(x-489.)*.0048;
    float b=wave(t,4.,.26)+.2*wave(t,8.,.35);
    float peek=beat(t,2.4,.48)+.62*beat(t,9.28,.6);
    float inhale=beat(t,5.08,.54);
    float squish=beat(t,5.83,.19);
    float rebound=beat(t,6.21,.21)-.47*beat(t,6.55,.18)+.21*beat(t,6.88,.18);
    float breath=b+1.35*inhale-1.6*squish+.85*rebound;
    pivot_at(pos,w_far,390.,435.,6.8*wave(t,4.,.52)+11.*peek+7.*rebound);
    pivot_at(pos,w_near,594.,429.,-8.6*wave(t,4.,.71)-9.*peek-12.*inhale+7.*squish);
    shift_by(pos,w_far,-3.3*b-4.*peek,-7.*wave(t,4.,.43)+5.*squish);
    shift_by(pos,w_near,3.8*b+3.*peek,-7.*wave(t,4.,.62)-4.*inhale);
    shift_by(pos,belly,(x-493.)*.071*breath,3.1*breath);
    pivot_at(pos,face,464.,414.,2.4*peek-1.1*b);
    shift_by(pos,face,-5.7*peek,2.7*squish);
    // The fleshy center lifts before the rim. The outer edge travels on a delayed wave.
    shift_by(pos,skull,(x-516.)*(.018*b+.028*squish+.021*inhale),-8.1*breath);
    pivot_at(pos,crown,492.,337.,1.76*wave(t,2.,.81)+2.95*peek-1.55*rebound);
    shift_by(pos,brim,0.,9.*sin(t*2.*3.14159265359/3.-.91-rolloff)+9.4*squish-10.4*rebound);
    shift_by(pos,body,7.8*wave(t,2.,.46)-9.*peek,-8.9*breath);
    return vec3(pos,.036*breath*crown+.14*(inhale+.48*rebound)*gills);
}

vec3 pose_veilcap(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    float crown=ramp(408.,243.,y);
    float crest=ramp(353.,158.,y);
    float rim=ramp(87.,377.,abs(x-482.))*ramp(446.,345.,y);
    float brow=box(271.,371.,461.,557.,x)*box(218.,289.,381.,449.,y);
    float lappet=box(166.,242.,683.,805.,x)*box(171.,247.,299.,364.,y);
    float hem=box(303.,374.,629.,734.,x)*box(347.,403.,499.,574.,y);
    float lobeL=ramp(434.,357.,x)*ramp(368.,480.,y);
    float stream=ramp(373.,668.,y);
    float rimDelay=(x-411.)*.005;
    float w_far=(z==1. ? 1. : 0.)*ramp(501.,591.,y);
    float left=(z==2. ? 1. : 0.)*ramp(550.,651.,y);
    float mid=(z==3. ? 1. : 0.)*ramp(550.,696.,y);
    float p=t*2.*3.14159265359/12.;
    float b=wave(t,3.,.72);
    float drift=wave(t,2.,.28);
    float w_fold=beat(t,7.67,.95);
    float gaze=beat(t,3.21,.67)+.69*beat(t,10.06,.61);
    // A soft contraction lifts the bell. The lappets and curled tips follow in succession.
    shift_by(pos,crest,4.*drift,-8.*wave(t,3.,.34)-8.*w_fold);
    shift_by(pos,crown,(x-486.)*(-.026*b+.024*w_fold),-5.*b);
    pivot_at(pos,crown,471.,283.,1.77*wave(t,2.,.7)+2.46*gaze);
    shift_by(pos,rim,4.*wave(t,3.,.78),16.7*sin(3.*p-1.26-rimDelay)+8.*w_fold);
    shift_by(pos,brow,-6.7*gaze,-4.*gaze+2.*b);
    shift_by(pos,lappet,5.6*wave(t,3.,.59),6.6*sin(3.*p-1.47-rimDelay));
    shift_by(pos,hem,8.5*sin(3.*p-rimDelay),8.*wave(t,3.,1.21));
    shift_by(pos,lobeL,-11.*wave(t,3.,.36),7.3*wave(t,4.,1.07));
    shift_by(pos,stream,23.*wave(t,2.,1.25)+11.*wave(t,3.,1.49),11.2*wave(t,3.,.64));
    pivot_at(pos,w_far,767.,498.,12.4*wave(t,3.,1.23)+5.4*w_fold);
    shift_by(pos,w_far,12.*wave(t,2.,1.74),12.*wave(t,3.,1.26));
    pivot_at(pos,left,449.,581.,-12.*wave(t,3.,1.47)+6.7*w_fold);
    pivot_at(pos,mid,623.,551.,9.8*wave(t,3.,1.86)-8.8*w_fold);
    shift_by(pos,mid,-11.*wave(t,2.,1.94),11.*wave(t,3.,1.81));
    pivot_at(pos,1.,462.,368.,1.74*wave(t,2.,.78)-1.4*w_fold);
    shift_by(pos,1.,13.*drift-7.*gaze,-25.5*b-10.*w_fold-3.1*wave(t,6.,.82));
    return vec3(pos,.022*b+.074*lappet*(w_fold+.7*wave(t,3.,.71)));
}

vec3 pose_snail(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    float skin=ramp(645.,477.,y);
    float head=ramp(451.,236.,x)*ramp(608.,471.,y);
    float eyeL=ramp(161.,124.,x)*ramp(426.,370.,y);
    float eyeR=box(127.,170.,237.,291.,x)*ramp(441.,361.,y);
    float cheek=box(93.,169.,298.,407.,x)*box(404.,471.,554.,635.,y);
    float mantle=ramp(297.,462.,x)*ramp(645.,515.,y);
    float mound=ramp(347.,452.,x)*ramp(578.,415.,y);
    float ripple=box(315.,471.,915.,1041.,x)*box(494.,560.,584.,644.,y);
    float lag=x*.0096;
    float b=wave(t,2.,.7)+.15*wave(t,4.,.62);
    float stretch=beat(t,4.76,.94);
    float retract=beat(t,6.74,.56);
    float scan=beat(t,9.09,.77);
    pivot_at(pos,eyeL,148.,418.,7.8*wave(t,3.,.24)+9.6*stretch-9.*retract);
    pivot_at(pos,eyeR,220.,417.,7.1*wave(t,3.,.91)-8.1*stretch+9.4*scan);
    shift_by(pos,eyeL,-3.6*b,4.*wave(t,4.,.48)+7.*retract);
    shift_by(pos,eyeR,2.*wave(t,5.,.31),6.7*wave(t,3.,.59)+8.4*retract);
    shift_by(pos,cheek,-5.3*wave(t,3.,.86),5.4*wave(t,3.,.14));
    pivot_at(pos,head,313.,492.,2.4*wave(t,2.,.44)+4.8*stretch-2.8*retract);
    shift_by(pos,head,-9.6*b-17.*stretch+9.3*retract,-9.3*b+4.*scan);
    float bend;
    bend=4.10*wave(t,3.,0.00)+3.6*beat(t,5.80,.52)-2.5*retract;
    pivot_at(pos,stem(x,y,442.,300.,65.,58.),442.,300.,bend);
    bend=4.87*wave(t,3.,0.34)+3.6*beat(t,6.08,.52)-2.5*retract;
    pivot_at(pos,stem(x,y,531.,251.,104.,144.),531.,251.,bend);
    bend=5.64*wave(t,3.,0.68)+3.6*beat(t,6.36,.52)-2.5*retract;
    pivot_at(pos,stem(x,y,646.,177.,71.,81.),646.,177.,bend);
    bend=4.10*wave(t,3.,1.02)+3.6*beat(t,6.64,.52)-2.5*retract;
    pivot_at(pos,stem(x,y,751.,160.,103.,127.),751.,160.,bend);
    bend=4.87*wave(t,3.,1.36)+3.6*beat(t,6.92,.52)-2.5*retract;
    pivot_at(pos,stem(x,y,835.,219.,77.,69.)*ramp(40.,126.,y),835.,219.,bend);
    bend=5.64*wave(t,3.,1.70)+3.6*beat(t,7.20,.52)-2.5*retract;
    pivot_at(pos,stem(x,y,937.,314.,58.,47.)*ramp(157.,243.,y),937.,314.,bend);
    shift_by(pos,ripple,5.7*sin(2.*3.14159265359*t/6.-lag),4.3*cos(2.*3.14159265359*t/6.-lag));
    pivot_at(pos,mound,726.,512.,1.46*wave(t,2.,1.1)-1.18*stretch);
    shift_by(pos,mantle,4.2*wave(t,2.,.84)-4.*stretch,-7.3*wave(t,2.,.89));
    shift_by(pos,skin,2.*wave(t,3.,.87),-3.9*b);
    return vec3(pos,mound*(.042*b+.063*stretch));
}

vec3 pose_hopper(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    float body=ramp(603.,381.,y);
    float face=ramp(465.,237.,x)*ramp(529.,400.,y);
    float throat=box(149.,242.,371.,483.,x)*box(380.,431.,518.,572.,y);
    float fin=box(142.,239.,317.,367.,x)*ramp(357.,282.,y);
    float muzzle=ramp(201.,124.,x)*box(299.,351.,398.,439.,y);
    float tuft=box(295.,357.,413.,455.,x)*box(269.,317.,341.,391.,y);
    float thigh=ramp(188.,83.,length(vec2(x-733.,y-422.)))*ramp(594.,518.,y);
    float hock=ramp(142.,62.,length(vec2(x-901.,y-509.)))*ramp(600.,514.,y);
    float elbow=ramp(116.,51.,length(vec2(x-491.,y-499.)))*ramp(594.,513.,y);
    float dorsal=box(315.,421.,808.,917.,x)*ramp(434.,229.,y);
    float b=wave(t,4.,.34)+.21*wave(t,8.,.27);
    // Hold the crouch through the planted toes, then stagger the cap recoil.
    float coil=1.12*ramp(2.72,3.42,t)*ramp(4.47,4.01,t)+.87*ramp(7.47,8.15,t)*ramp(9.42,8.82,t);
    b=mix(b,.41,.83*min(coil,1.));
    float relax=beat(t,4.58,.24)+.67*beat(t,9.55,.32);
    float stare=beat(t,5.63,.69)+.39*beat(t,10.36,.74);
    float gulp=beat(t,1.27,.39)+.72*beat(t,2.1,.29)+.85*beat(t,7.23,.43)+.86*beat(t,10.56,.31);
    float flick=beat(t,2.72,.126)-.44*beat(t,2.96,.14)+.92*beat(t,7.67,.17)+.7*beat(t,11.38,.13);
    pivot_at(pos,fin,204.,336.,3.5*wave(t,4.,.65)-9.*flick+4.*coil);
    pivot_at(pos,tuft,331.,313.,5.*wave(t,5.,.65)-7.*flick);
    shift_by(pos,muzzle,1.9*wave(t,8.,.54),3.1*wave(t,7.,.21));
    shift_by(pos,throat,-9.6*gulp+2.3*b,15.1*gulp+3.1*b);
    pivot_at(pos,face,352.,428.,2.56*wave(t,4.,.55)+3.6*stare+2.7*relax-3.9*coil);
    shift_by(pos,face,-9.*stare+3.1*coil,-3.6*b-3.8*stare);
    pivot_at(pos,thigh,722.,429.,2.3*b-6.1*coil+4.4*relax);
    shift_by(pos,hock,4.*b+8.*coil,5.1*coil-4.1*relax);
    shift_by(pos,elbow,5.4*b+8.*coil-5.*relax,4.4*coil);
    float bend;
    bend=3.1*wave(t,4.,0.44)+5.*(beat(t,4.66,.18)+.71*beat(t,9.65,.16))-3.8*coil;
    pivot_at(pos,crest_weight(x,y,438.,285.,150.,158.)*ramp(63.,132.,y),438.,285.,bend);
    bend=3.1*wave(t,4.,0.63)+5.*(beat(t,4.714,.18)+.71*beat(t,9.704,.16))-3.8*coil;
    pivot_at(pos,crest_weight(x,y,545.,230.,141.,178.),545.,230.,bend);
    bend=3.1*wave(t,4.,0.82)+5.*(beat(t,4.768,.18)+.71*beat(t,9.758,.16))-3.8*coil;
    pivot_at(pos,crest_weight(x,y,665.,204.,82.,88.),665.,204.,bend);
    bend=3.1*wave(t,4.,1.01)+5.*(beat(t,4.822,.18)+.71*beat(t,9.812,.16))-3.8*coil;
    pivot_at(pos,crest_weight(x,y,765.,290.,117.,127.)*ramp(90.,194.,y),765.,290.,bend);
    bend=3.1*wave(t,4.,1.20)+5.*(beat(t,4.876,.18)+.71*beat(t,9.866,.16))-3.8*coil;
    pivot_at(pos,crest_weight(x,y,847.,363.,62.,54.)*ramp(90.,194.,y)*ramp(217.,318.,y),847.,363.,bend);
    shift_by(pos,dorsal,-4.9*wave(t,4.,.65),-5.*wave(t,4.,.64)+7.3*coil);
    shift_by(pos,body,-7.3*wave(t,2.,1.16)+11.*coil-9.4*relax,-9.*b+19.5*coil-8.6*relax);
    return vec3(pos,.036*b*body+.074*coil*dorsal);
}

vec3 pose_moth(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    // Wing coordinates run along and across the oblique hinges on the thorax.
    float chord=(x-454.)*.382-(y-356.)*.924;
    float fore=ramp(390.,521.,x)*ramp(-66.,82.,chord);
    float w_far=ramp(389.,96.,x)*ramp(418.,271.,y);
    float antL=box(178.,252.,282.,353.,x)*box(100.,214.,244.,361.,y);
    float antR=box(304.,405.,469.,517.,x)*ramp(332.,191.,y);
    float head=ramp(468.,339.,x)*box(273.,348.,443.,486.,y);
    float lantern=ramp(485.,643.,x)*ramp(382.,579.,y);
    float hind=ramp(527.,847.,x)*ramp(356.,448.,y);
    float w_split=ramp(522.,596.,y);
    hind=hind*(1.-w_split)+(z==1. ? 1. : 0.)*w_split;
    lantern*=1.-hind;
    float probe=(z==2. ? 1. : 0.)*ramp(417.,455.,y);
    float a=t*2.*3.14159265359/12.;
    float b=wave(t,3.,.28);
    float hover=wave(t,2.,.75);
    float w_glow=beat(t,5.82,.77)+.71*beat(t,10.35,.64);
    float look=beat(t,3.18,.5)+.74*beat(t,8.63,.55);
    // Changing the angle around the long axis foreshortens the wing in projection.
    float phase=13.*a+.43*sin(3.*a)+.24*sin(5.*a);
    float stroke=sin(phase)+.17*sin(phase*2.-.42);
    float delayed=sin(phase-.83)+.11*sin(phase*2.-1.61);
    float amp=1.-.53*beat(t,5.87,.81)-.25*beat(t,10.19,.67);
    float glide=ramp(4.88,5.54,t)*ramp(6.89,6.16,t)+ramp(9.69,10.12,t)*ramp(11.13,10.55,t);
    amp=mix(amp,.038,glide);
    float turn=(29.+amp*21.*stroke+2.8*b)*3.14159265359/180.;
    float across=chord*(cos(turn)/cos(29.*3.14159265359/180.)-1.);
    float depth=chord*(sin(turn)-sin(29.*3.14159265359/180.));
    shift_by(pos,fore,.382*across-.132*depth,-.924*across+.064*depth);
    pivot_at(pos,fore,454.,356.,1.7*amp*delayed+.86*hover);
    shift_by(pos,w_far,(324.-x)*(.071*amp*stroke-.027),(348.-y)*(.218*amp*stroke+.038));
    pivot_at(pos,w_far,319.,351.,-2.36*delayed*amp);
    shift_by(pos,hind,-25.*delayed*amp,38.*delayed*amp+6.*wave(t,4.,.32));
    pivot_at(pos,antL,314.,346.,4.4*wave(t,4.,.49)-4.5*look+1.4*delayed);
    pivot_at(pos,antR,317.,340.,-4.3*wave(t,4.,.72)+5.2*look-1.6*delayed);
    pivot_at(pos,probe,294.,412.,11.*wave(t,4.,.68)-13.*look);
    pivot_at(pos,head,400.,386.,2.41*b-5.3*look);
    shift_by(pos,head,-5.7*look,-3.2*b);
    pivot_at(pos,z==3. ? ramp(505.,581.,y) : 0.,324.,492.,6.6*wave(t,4.,0.51)+2.4*sin(phase-1.32)+6.8*look);
    pivot_at(pos,z==4. ? ramp(505.,581.,y) : 0.,380.,510.,6.6*wave(t,4.,0.69)+2.4*sin(phase-1.65)+6.8*look);
    pivot_at(pos,z==5. ? ramp(532.,617.,y) : 0.,454.,537.,6.6*wave(t,4.,0.87)+2.4*sin(phase-1.98)+6.8*look);
    pivot_at(pos,lantern,506.,437.,4.28*wave(t,3.,.86)-2.11*w_glow+1.1*delayed);
    shift_by(pos,lantern,7.2*w_glow,4.8*wave(t,4.,1.54)+10.*w_glow);
    pivot_at(pos,1.,418.,393.,1.52*wave(t,2.,.89)-2.2*look+.39*delayed);
    shift_by(pos,1.,12.*hover-9.*look+2.6*delayed,-23.*b+6.6*cos(phase-.29)+6.5*look);
    return vec3(pos,(.066*stroke+.042*b)*fore-.054*stroke*w_far+.108*w_glow*lantern);
}

vec3 articulate_snail(vec2 v,float z,vec3 initial){
    float x=v.x,y=v.y;
    float stretch=beat(seconds,4.76,.94),retract=beat(seconds,6.74,.56);
    float rock=2.3*wave(seconds,2.,1.38)-2.85*beat(seconds,5.33,.88)+2.19*beat(seconds,7.31,.76);
    vec2 shell=v;
    // Keep the little mushrooms rooted to the shell while their caps sway in sequence.
    for(int k=0;k<6;k++){
        vec4 a=k==0 ? vec4(442.,300.,65.,58.) : k==1 ? vec4(531.,251.,104.,144.) :
            k==2 ? vec4(646.,177.,71.,81.) : k==3 ? vec4(751.,160.,103.,127.) :
            k==4 ? vec4(835.,219.,77.,69.) : vec4(937.,314.,58.,47.);
        float n=float(k);
        float bend=(4.1+.77*mod(n,3.))*wave(seconds,3.,n*.34)+3.6*beat(seconds,5.80+n*.28,.52)-2.5*retract;
        float cap=stem(x,y,a.x,a.y,a.z,a.w);
        if(k==4)cap*=ramp(40.,126.,y);
        if(k==5)cap*=ramp(157.,243.,y);
        shell=rotate_at(shell,a.x,a.y,cap*bend);
    }
    shell=rotate_at(shell,726.,559.,rock)+vec2(4.2*wave(seconds,2.,.84)-7.*stretch+3.*retract,-6.85*wave(seconds,2.,.89)-2.4*wave(seconds,2.,.7));
    float lower=443.+.316*clamp(x-410.,0.,373.);
    float weight=ramp(326.,419.,x)*ramp(648.,lower,y);
    vec2 p=mix(initial.xy,shell,weight);
    p+=vec2(-4.9,1.9)*sin(seconds*TAU/6.-x*.01)*ramp(230.,421.,x)*ramp(512.,601.,y)*ramp(645.,600.,y)*(1.-weight);
    return vec3(p,initial.z);
}

void vertex() {
    tint=COLOR;
    // UV.x bands select the independently hinged pieces. A second row is used
    // for the puff of spores behind the cap, keeping the hit box unchanged.
    motes=step(1.5,UV.y);
    UV.y-=2.*motes;
    float zone=floor((UV.x+.5)*.5);
    UV.x-=zone*2.;
    vec3 pose;
    if(motes>.5) pose=vec3(VERTEX,0.);
    else if(actor_id==0) pose=pose_puffcap(VERTEX,seconds,zone);
    else if(actor_id==1) pose=pose_veilcap(VERTEX,seconds,zone);
    else if(actor_id==2) pose=articulate_snail(VERTEX,zone,pose_snail(VERTEX,seconds,zone));
    else if(actor_id==3) pose=pose_hopper(VERTEX,seconds,zone);
    else pose=pose_moth(VERTEX,seconds,zone);
    VERTEX=pose.xy;
    shading=pose.z;
}

float pulse(float t,float w) {
    float x=(mod(seconds-t+6.,12.)-6.)/w;
    return exp(-.5*x*x);
}
float glow(vec2 p,vec2 span){
    vec2 k=p/span;
    return exp(-dot(k,k));
}

vec3 puffLid(vec3 c,vec2 p,bool nearEye,float close){
    float side=nearEye?1.:-1.;
    vec2 d=nearEye?p-vec2(472.,406.):p-vec2(412.2,417.);
    vec2 v=d/(nearEye?vec2(21.2,28.8):vec2(7.6,17.3));
    float brow=nearEye?-10.2-.60*d.x:-12.+1.06*d.x;
    float bottom=nearEye?29.:18.;
    float edge=mix(brow-4.,bottom+2.6,close);
    float cover=smoothstep(-1.6,.47,d.y-brow)*(1.-smoothstep(.965,1.082,length(v)));
    float line=smoothstep(-1.6,.65,edge-d.y)*cover;
    vec3 fill=mix(vec3(.48,.43,.65),vec3(.936,.86,.827),smoothstep(-2.,29.,d.y-brow));
    fill=mix(fill,vec3(.065,.052,.131),1.-smoothstep(1.1,2.25,abs(d.y-edge+2.+close*((nearEye?18.:10.)+.36*d.x*side+.009*d.x*d.x))));
    return mix(c,fill,line*smoothstep(.0,.11,close));
}
vec3 finLid(vec3 c,vec2 p,float close){
    vec2 d=p-vec2(190.,355.6);
    vec2 eye=vec2(d.x+.44*d.y,d.y+.58*d.x);
    vec2 v=eye/vec2(20.3,17.1);
    float r=length(v);
    float edge=mix(-20.,22.,close)-.012*eye.x*eye.x;
    float cover=(1.-smoothstep(.88,1.14,r))*smoothstep(-1.4,1.1,edge-eye.y);
    vec3 fold=mix(vec3(.066,.06,.17),vec3(.268,.232,.536),smoothstep(-14.,3.,eye.y));
    fold*=.28+.72*smoothstep(.4,2.7,abs(eye.y-edge+15.2*close));
    return mix(c,fold,cover*smoothstep(0.,.16,close));
}
float halo(vec2 p,vec2 span){
    vec2 k=p/span;
    return exp(-dot(k,k));
}
vec3 spores(vec2 p,vec2 originPt,float side){
    vec2 d=p-originPt;
    vec3 outLight=vec3(0.);
    if(abs(d.x)>282.||d.y< -62.||d.y>247.||seconds<5.74||seconds>8.85)return outLight;
    for(int i=0;i<18;i++){
        float f=float(i)+22.*side;
        vec3 n=fract(vec3(f)*vec3(.618,.449,.754));
        float age=clamp((seconds-5.77-.54*n.z)/2.39,0.,1.);
        float air=1.-pow(1.-age,2.4);
        // Position at release, before the cap rebounds. Detached spores keep drifting.
        vec2 launch=side<0.?vec2(287.4,691.):vec2(728.,755.);
        launch+=vec2(4.*n.z,-29.*smoothstep(.14,.92,n.z));
        vec2 q=p-launch-vec2(side*(21.+144.*n.x)*air+side*(n.z-.5)*104.+36.*age*sin(7.*age+f),
                 10.+air*(49.+n.y*128.)-61.*age*age+age*12.*sin(f+9.*age));
        float r=dot(q,q)/(2.3+n.x*12.);
        float k=smoothstep(0.,.11,age)*(1.-smoothstep(.41,1.,age));
        outLight+=k*(vec3(.416,.77,.94)*exp(-r)+vec3(.025,.16,.34)*exp(-r*.049));
    }
    outLight+=vec3(.023,.12,.19)*halo(d-vec2(side*69.,72.),vec2(102.,77.))*pulse(6.54,.35);
    return outLight;
}
void fragment() {
    vec2 p=UV*design_size;
    if(motes>.5) {
        if(seconds<5.74 || seconds>8.85) discard;
        vec2 q=vec2(-24.3,319.4)+.997*p;
        bool leftSide=p.x<520.;
        vec2 root=leftSide ? vec2(287.4,691.) : vec2(728.,755.);
        vec3 lightColor=spores(q,root,leftSide ? -1. : 1.);
        float a=clamp(max(lightColor.b,lightColor.g),0.,1.);
        COLOR=tint*vec4(min(lightColor/max(a,.001),vec3(1.)),a);
    } else {
        vec4 raw=texture(TEXTURE,UV);
        if(raw.a<.03) discard;
        vec3 c=raw.rgb*(1.+shading);
        float t=seconds*6.28318530718/12.;
        float cyan=smoothstep(.073,.4,c.g-c.r)*smoothstep(.52,.9,c.b);
        if(actor_id==0){
            float blink=max(max(pulse(1.57,.065),1.27*pulse(5.84,.137)),max(pulse(9.17,.063),pulse(9.47,.051)));
            c=puffLid(c,p,true,min(1.,blink));
            c=puffLid(c,p,false,min(1.,blink));
            float excite=pulse(5.5,.51)+.64*pulse(6.23,.25);
            float gills=glow(p-vec2(401.,341.),vec2(114.,42.))+glow(p-vec2(584.,381.),vec2(108.,42.));
            c+=vec3(.12,.22,.29)*(gills*(.24+.22*sin(t*4.-.37)+.69*excite)+cyan*(1.-smoothstep(357.,388.,p.y))*(.87*excite+.44*sin(4.*t-p.x*.005)));
        }else if(actor_id==1){
            float expand=pulse(7.67,.67);
            float vein=.53+.47*sin(3.*t-abs(p.x-450.)*.012-max(p.y-331.,0.)*.021);
            float face=glow(p-vec2(431.,340.),vec2(15.,21.))+.77*glow(p-vec2(397.,354.),vec2(11.,13.));
            c+=vec3(.37,.15,.46)*face*(.09+.86*pulse(3.21,.36)+.69*pulse(10.06,.39));
            c+=vec3(.13,.185,.16)*cyan*(1.46*vein-.62+.46*expand);
            c+=vec3(.105,.052,.11)*vein*smoothstep(393.,708.,p.y);
        }else if(actor_id==2){
            vec2 d=p-vec2(849.,417.);
            float spiral=sin(atan(d.y,d.x+.0001)+length(d)*.042-3.*t);
            float flow=sin(3.*t-p.x*.011);
            float wave=mix(flow,spiral,glow(d,vec2(163.)));
            c+=vec3(.112,.219,.31)*cyan*(.67*wave+.75*pulse(4.76,.81));
            float eyes=glow(p-vec2(98.,354.),vec2(9.,7.))+glow(p-vec2(196.,340.),vec2(9.,7.));
            c+=vec3(.056,.37,.31)*eyes*(pulse(4.31,.53)+pulse(9.09,.61));
        }else if(actor_id==3){
            c=finLid(c,p,max(pulse(2.73,.063),max(pulse(7.71,.077),pulse(11.45,.055))));
            float coil=pulse(3.62,.45)+.71*pulse(8.43,.58);
            float gulp=pulse(1.27,.39)+.72*pulse(2.1,.29)+.85*pulse(7.23,.43)+.86*pulse(10.56,.31);
            float back=smoothstep(268.,438.,p.x)*(1.-smoothstep(335.,524.,p.y));
            c+=vec3(.145,.235,.215)*cyan*back*(.47*sin(4.*t-p.x*.008)+.99*coil);
            c+=vec3(.051,.102,.127)*glow(p-vec2(290.,484.),vec2(114.,72.))*gulp;
        }else{
            float lure=pulse(5.82,.77)+.71*pulse(10.35,.64);
            float eye=glow(p-vec2(331.,380.),vec2(21.,20.));
            c+=vec3(.326,.134,.39)*eye*(.17+.77*pulse(3.18,.43)+.82*pulse(8.63,.43));
            float lantern=glow(p-vec2(639.,531.),vec2(101.,108.));
            float firefly=smoothstep(.014,.19,c.g-c.b)*smoothstep(.28,.65,c.r);
            float bands=.50+.5*cos((p.x+p.y)*.038-4.*t);
            float ripple=.5+.5*cos(3.*t+.012*p.y-.003*p.x);
            float wave=mix(ripple,bands,smoothstep(.045,.6,lantern));
            c*=1.+firefly*(-.238+.26*wave+.24*lure);
            c+=vec3(.185,.237,.061)*(firefly*(wave*.24+lure*.47)+lantern*(.53*lure+.29*bands));
            c+=vec3(.099,.094,.069)*cyan*(.42*sin(3.*t+p.y*.012)+.5*lure);
        }
        COLOR=tint*vec4(c,raw.a>.97?1.:raw.a);
    }
}
