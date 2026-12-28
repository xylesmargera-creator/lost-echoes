// The Ashen Foundry study uses 836-unit drawings and a 1254-unit Wyvern.
// Mesh UV bands keep the linked pieces independent of the body.
shader_type canvas_item;
render_mode unshaded;
uniform int actor_id;
uniform float seconds;
uniform vec2 design_size;
varying vec4 tint;
varying float shading;
varying float effect;
varying vec2 emitter;
varying vec2 side_flame;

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

vec3 pose_cinder(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    vec2 moved=pos;
    float body=ramp(651.,535.,y);
    float face=box(174.,240.,439.,554.,x)*box(313.,423.,555.,627.,y);
    float fire=ramp(427.,62.,y);
    float tuft=ramp(407.,239.,y)*ramp(187.,257.,x);
    float back=ramp(490.,621.,x)*ramp(511.,329.,y);
    float claw=box(491.,550.,674.,720.,x)*box(405.,493.,576.,661.,y);
    float rim=box(493.,570.,618.,664.,x)*box(488.,565.,624.,658.,y);
    float stream=x*.0083+y*.015;
    float tongue=x*.02+y*.027;
    float far_arm=(z==1. ? 1. : 0.)*ramp(558.,596.,y);
    far_arm=max(far_arm,ramp(237.,172.,x)*box(444.,489.,615.,637.,y));
    float u=t*2.*3.14159265359/12.;
    float b=wave(t,6.,.22)+.21*wave(t,12.,.13);
    float drift=wave(t,3.,.78);
    float f=beat(t,2.13,.37)+.83*beat(t,7.88,.51);
    float crouch=beat(t,1.66,.25)+.85*beat(t,7.28,.32)+.61*beat(t,10.44,.38);
    pivot_at(moved,face,330.,527.,-2.35*drift-3.1*crouch+3.7*f);
    shift_by(moved,face,-4.2*b-11.*crouch,-3.*b);
    pivot_at(moved,far_arm,220.,524.,8.5*wave(t,5.,.9)+13.*f-10.*crouch);
    shift_by(moved,far_arm,4.2*b,-6.*wave(t,6.,.4)-8.*f);
    pivot_at(moved,claw,502.,472.,-5.7*wave(t,4.,.77)-6.2*f);
    shift_by(moved,claw,4.6*b+7.*f,-8.2*b-10.*f);
    shift_by(moved,rim,4.8*wave(t,7.,.6),5.6*wave(t,5.,.67));
    pivot_at(moved,body,372.,624.,2.6*drift-1.6*wave(t,5.,.62));
    shift_by(moved,body,-6.8*drift-8.*crouch,-12.*b-17.*f+18.*crouch);
    // Two trains of rising heat move along the tips with different travel times.
    shift_by(moved,tuft,8.5*sin(stream+7.*u)+4.*sin(tongue+13.*u),-6.4*sin(stream+8.*u)+7.*crouch);
    shift_by(moved,fire,24.*sin(5.*u+stream)+11.*sin(9.*u+tongue)+14.*drift,11.*sin(tongue+8.*u)+8.7*wave(t,10.,.37)-8.*f+16.*crouch);
    shift_by(moved,back,13.*sin(8.*u+stream)+7.3*wave(t,6.,.14),15.*wave(t,7.,.73)-6.*f);
    float tone=.062*b*body+.088*fire*sin(9.*u+tongue);
    return vec3(moved,tone);
}

vec3 pose_drudge(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    vec2 moved=pos;
    float torso=ramp(641.,402.,y);
    float shoulder=ramp(405.,530.,x)*ramp(557.,320.,y);
    float brow=box(182.,241.,358.,424.,x)*box(159.,216.,347.,412.,y);
    float chin=box(243.,269.,341.,391.,x)*box(298.,351.,387.,412.,y);
    float near_joint=ramp(535.,620.,x)*box(293.,390.,525.,650.,y);
    float thigh=ramp(441.,355.,x)*box(445.,541.,591.,660.,y);
    float spine=ramp(308.,132.,y);
    float contact=1.-ramp(549.,681.,y)*ramp(514.,608.,x);
    float fist=ramp(409.,581.,y)*(z==1. ? 1. : 0.);
    contact=max(contact,fist);
    float body=torso*contact;
    float b=wave(t,3.,.43)+.19*wave(t,6.,.36);
    float lean=wave(t,2.,.75);
    float lift=beat(t,3.8,.89)+.84*beat(t,9.52,.68);
    float sink=beat(t,2.38,.8)+beat(t,8.48,.61);
    pivot_at(moved,brow,360.,337.,2.18*b+3.9*lift-1.9*sink);
    shift_by(moved,brow,-4.6*b-9.*lift,4.9*sink-4.1*lift);
    shift_by(moved,chin,1.75*lift,3.8*lift+1.6*b);
    pivot_at(moved,body,470.,515.,1.35*lean+1.65*lift-1.65*sink);
    shift_by(moved,body,6.6*lean-7.5*sink,-9.6*b-7.5*lift+6.6*sink);
    shift_by(moved,spine,1.4*lean,-2.2*b-3.*lift);
    shift_by(moved,thigh,-4.8*b-3.*sink,1.7*lean);
    shift_by(moved,shoulder,3.9*b+4.*lift,-4.5*wave(t,3.,.89)-3.4*lift);
    shift_by(moved,near_joint,5.3*wave(t,3.,.65)+5.5*sink,3.5*b);
    // The supporting fist stays down. The free forearm follows the shoulder late.
    pivot_at(moved,fist,241.,436.,2.35*wave(t,3.,1.06)+1.85*lean+1.7*lift);
    shift_by(moved,fist,-5.8*lift,3.8*wave(t,3.,1.2)-15.*lift-6.1*b);
    float tone=.061*b*shoulder+.062*brow*lift-.048*fist*lean;
    return vec3(moved,tone);
}

vec3 pose_ant(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    vec2 moved=pos;
    float front=ramp(378.,286.,x)*ramp(560.,432.,y);
    float back=ramp(471.,637.,x)*ramp(461.,333.,y);
    float whole=ramp(608.,436.,y);
    float near_joint=box(295.,357.,412.,480.,x)*box(445.,501.,540.,610.,y);
    float far_arm=box(477.,521.,552.,608.,x)*box(473.,534.,558.,613.,y);
    float high_feeler=(z==1. ? 1. : 0.)*ramp(210.,155.,x);
    float low_feeler=(z==2. ? 1. : 0.)*ramp(189.,146.,x)*max(ramp(333.,300.,y),ramp(153.,101.,x));
    float highTip=high_feeler*ramp(158.,82.,x);
    float lowTip=low_feeler*ramp(160.,94.,x);
    float blade1=(z==3. ? 1. : 0.)*ramp(486.,516.,y);
    float blade2=(z==4. ? 1. : 0.)*ramp(486.,516.,y);
    front=max(front,max(blade1,blade2));
    float tip=(z==5. ? 1. : 0.)*ramp(724.,787.,x)*ramp(319.,422.,y);
    back=max(back,tip);
    whole=max(whole,max(front,tip));
    float b=wave(t,5.,.43);
    float sw=wave(t,3.,1.31);
    float sniff=beat(t,2.38,.55)+.82*beat(t,7.63,.43)+.58*beat(t,10.32,.29);
    float tap=beat(t,3.8,.14)+.73*beat(t,4.23,.134)+.86*beat(t,9.33,.16);
    float f=beat(t,1.89,.14)+beat(t,7.38,.13)-.63*beat(t,7.73,.11);
    // Each distal segment trails the sweep of its own basal hinge.
    pivot_at(moved,highTip,137.,210.,4.93*wave(t,7.,.35)+3.6*wave(t,11.,.39)+8.4*f);
    pivot_at(moved,lowTip,137.,282.,-5.06*wave(t,8.,.64)-4.5*wave(t,5.,.27)+6.5*tap);
    pivot_at(moved,high_feeler,238.,342.,3.8+3.45*wave(t,5.,.21)+1.62*wave(t,7.,.68)+6.65*sniff+3.1*f);
    pivot_at(moved,low_feeler,197.,344.,-3.+3.45*wave(t,4.,.85)+3.07*wave(t,6.,.47)-4.55*sniff);
    float spread=3.0+1.8*wave(t,4.,1.3)+3.6*sniff-4.55*tap;
    pivot_at(moved,blade1,146.,449.,spread);
    pivot_at(moved,blade2,221.,456.,-spread*.98);
    pivot_at(moved,front,309.,404.,2.02*b-3.85*sniff+1.53*tap);
    shift_by(moved,front,-5.7*sniff+2.7*sw,4.4*sniff+1.95*b);
    pivot_at(moved,back,525.,364.,-2.36*wave(t,4.,.43)-2.87*sniff+1.32*sw);
    shift_by(moved,back,2.36*b,-3.85*wave(t,5.,.83));
    shift_by(moved,near_joint,-3.97*b-4.4*sniff,1.83*b);
    shift_by(moved,far_arm,3.3*b+4.4*sniff,-3.1*b);
    shift_by(moved,whole,4.4*sw-3.78*sniff,-6.8*b+3.1*tap);
    float tone=.067*back*sw+.043*front*sniff;
    return vec3(moved,tone);
}

vec3 pose_golem(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    vec2 moved=pos;
    float chest=ramp(579.,369.,y)*ramp(599.,549.,x);
    float visor=box(79.,142.,221.,294.,x)*ramp(337.,268.,y);
    float arm=ramp(322.,449.,x)*ramp(570.,384.,y)*ramp(598.,547.,x);
    float piston=box(164.,201.,294.,363.,x)*box(359.,411.,450.,517.,y);
    float fist=ramp(190.,122.,x)*ramp(360.,505.,y)*ramp(622.,582.,y);
    float knuckle=ramp(128.,87.,x)*box(489.,546.,590.,616.,y);
    float knee=box(121.,175.,227.,290.,x)*box(493.,538.,585.,625.,y);
    float grip=(z==1. ? 1. : 0.)*ramp(420.,471.,y);
    // Interpolate endpoints along the two hanging falls, preserving a fixed weight.
    float near_fall=(x-464.)*.33+(y-525.)*.65;
    float far_fall=(x-554.)*.38+(y-534.)*.6;
    float f=ramp(510.,559.,x+.59*(560.-y));
    float slack=clamp((1.-f)*near_fall/125.+f*far_fall/77.,0.,1.);
    slack=max(slack,ramp(545.,597.,x));
    float sag=grip*sin(slack*3.14159265359);
    grip*=1.-slack;
    float ball=ramp(563.,618.,x)*ramp(469.,514.,y);
    float b=wave(t,3.,.18)+.145*wave(t,6.,.22);
    float p=wave(t,2.,.6);
    float pull=beat(t,3.2,.72)+.79*beat(t,8.52,.68);
    float ease=beat(t,4.39,.4)+.79*beat(t,9.51,.35);
    float clang=beat(t,4.71,.19)-.5*beat(t,5.08,.24)+.7*beat(t,9.84,.17)-.37*beat(t,10.14,.2);
    pivot_at(moved,chest,283.,449.,1.61*p+1.58*pull);
    shift_by(moved,chest,6.6*p+3.8*pull,-10.7*b+5.25*ease);
    shift_by(moved,piston,2.3*p,-3.87*b);
    shift_by(moved,knee,-4.47*b,1.3*p);
    pivot_at(moved,visor,191.,295.,2.88*wave(t,3.,.82)-4.5*pull+1.92*ease);
    shift_by(moved,visor,-4.54*pull,-4.86*b-3.51*pull);
    shift_by(moved,arm,-3.82*pull+2.34*p,-6.*pull+2.1*ease);
    pivot_at(moved,fist,133.,393.,2.88*wave(t,3.,.65)+3.41*pull-1.6*ease);
    shift_by(moved,fist,-3.63*pull+4.8*ease,-7.5*b-6.*pull);
    shift_by(moved,knuckle,1.7*ease,-2.2*pull);
    solid(moved,pos,grip,500.,473.,1.7*wave(t,3.,.74)-2.28*pull,4.1*p-4.8*pull,-6.18*b-13.6*pull+4.82*ease);
    shift_by(moved,sag,4.12*wave(t,4.,.47)+5.95*pull-4.6*clang,3.6*wave(t,3.,.84)-4.14*pull+3.8*clang);
    float tone=.058*arm*pull+.072*ball*wave(t,2.,1.42)+.074*visor*b;
    return vec3(moved,tone);
}

vec3 pose_wyvern(vec2 pos,float t,float z) {
    float x=pos.x;
    float y=pos.y;
    vec2 moved=pos;
    float head=ramp(379.,203.,x)*ramp(487.,354.,y);
    float neck=ramp(430.,230.,x)*ramp(555.,377.,y);
    float upper=box(291.,427.,793.,956.,x)*ramp(494.,262.,y);
    float fan=ramp(485.,753.,x)*ramp(458.,335.,y);
    float far_arm=ramp(315.,120.,y+.28*(x-700.))*ramp(394.,569.,x);
    float near_joint=ramp(656.,1042.,x)*box(147.,208.,321.,428.,y);
    float membrane=box(366.,556.,901.,1090.,x)*ramp(484.,241.,y);
    float legs=ramp(678.,507.,y);
    float thigh=box(584.,664.,778.,840.,x)*box(439.,509.,560.,635.,y);
    float front=box(310.,383.,423.,512.,x)*box(372.,468.,513.,619.,y);
    float strut=ramp(414.,327.,x)*box(455.,508.,528.,629.,y);
    float jaw=ramp(383.,399.,y+.34*(x-70.))*ramp(162.,99.,x)*ramp(488.,437.,y);
    float tail=(z==2. ? 1. : 0.)*ramp(847.,955.,x)*max(ramp(445.,489.,y),ramp(931.,1008.,x));
    float tip=tail*ramp(938.,1087.,x);
    float hook=tip*ramp(615.,496.,y);
    float body=max(legs,tail);
    float u=t*2.*3.14159265359/12.;
    float b=wave(t,3.,.52)+.14*wave(t,6.,.22);
    float p=wave(t,2.,.61);
    float look=beat(t,3.8,.85)+.68*beat(t,9.12,.8);
    float fold=beat(t,1.97,.69)+beat(t,7.53,.81);
    float huff=beat(t,4.52,.46)+.76*beat(t,10.03,.51);
    float flick=beat(t,5.51,.59)-.3*beat(t,6.51,.45)+.71*beat(t,10.83,.57);
    // Wing joints pivot above planted wrist talons. The lower strut follows late.
    pivot_at(moved,far_arm,525.,292.,-1.62*wave(t,3.,.88)-2.35*look+.55*fold);
    pivot_at(moved,near_joint,622.,422.,1.9*wave(t,3.,1.08)-1.81*look+1.72*huff);
    pivot_at(moved,fan,453.,501.,-1.25*b-1.6*look+1.55*fold);
    pivot_at(moved,upper,398.,614.,-1.18*p-1.6*look+1.66*fold);
    shift_by(moved,front,4.2*b+5.9*look,-3.3*b);
    shift_by(moved,strut,4.63*p-3.74*b,-2.61*b);
    shift_by(moved,thigh,-4.88*b+3.99*p,1.75*b);
    pivot_at(moved,jaw,162.,362.,-2.2-2.21*wave(t,3.,.98)-6.3*huff);
    pivot_at(moved,head,238.,363.,2.4*wave(t,3.,.25)+5.11*look-4.9*huff);
    pivot_at(moved,neck,323.,484.,1.66*p+2.42*look-2.65*fold);
    shift_by(moved,neck,-4.42*p-7.*huff,-3.66*b-8.28*look+6.6*fold);
    // A curvature wave passes out along the interlocked tail plates.
    pivot_at(moved,hook,1190.,546.,-4.*wave(t,4.,1.39)-5.6*flick);
    pivot_at(moved,tip,1027.,628.,-5.27*wave(t,3.,1.04)-6.3*flick+2.37*p);
    pivot_at(moved,tail,831.,513.,-4.49*wave(t,3.,.54)+2.67*p-4.63*flick);
    shift_by(moved,body,4.52*p-4.41*fold,-10.8*b+3.7*fold-6.57*look);
    // Pivot the spars at the three painted pins. Blend only across the membrane.
    float line=y+.38*(x-816.);
    float far_bar=ramp(170.,86.,line);
    float low_bar=ramp(283.,376.,line);
    float spring=beat(t,2.77,.39)+.87*beat(t,8.47,.43);
    float open_bar=2.65*fold-2.18*look+1.26*wave(t,3.,.78);
    vec2 upper_rod=rotate_at(pos,617.,176.,ramp(602.,679.,x)*(4.3*fold-2.2*spring-1.17*b));
    vec2 front_rod=rotate_at(pos,823.,257.,ramp(808.,884.,x)*(5.13*fold-2.8*spring-1.39*b));
    vec2 lower_rod=rotate_at(pos,921.,343.,ramp(901.,982.,x)*(3.66*fold-1.82*spring-1.2*b));
    vec2 bars=mix(mix(front_rod,upper_rod,far_bar),lower_rod,low_bar);
    bars=rotate_at(bars,448.,532.,open_bar)+vec2(3.9*p-3.1*fold,-7.3*b+4.4*fold-5.4*look);
    float skin=ramp(309.,480.,x)*ramp(547.,341.,y)*ramp(553.,414.,line);
    moved=mix(moved,bars,skin);
    float tone=membrane*(.083*sin(3.*u-.006*x)+.05*look)+.065*head*look+.074*hook*p;
    return vec3(moved,tone);
}

vec3 articulate_drudge(vec2 v,float z,vec3 initial){
    float x=v.x,y=v.y;
    float b=wave(seconds,3.,.43)+.19*wave(seconds,6.,.36),lean=wave(seconds,2.,.75);
    float lift=beat(seconds,3.8,.89)+.84*beat(seconds,9.52,.68), load=beat(seconds,2.38,.80)+beat(seconds,8.48,.61);
    float brace=beat(seconds,2.63,.43)+.78*beat(seconds,8.64,.36);
    // Hip, shoulder and head rise in succession. The forearm pivots around a planted wrist.
    vec2 p=initial.xy;
    float roll=1.48*lean-1.6*load+1.28*lift;
    vec2 chest=rotate_at(v,454.,491.,roll)+vec2(9.6*lean-12.5*load, -11.8*b-12.2*lift+10.1*load);
    float plate=ramp(490.,349.,y)*ramp(215.,329.,x)*ramp(653.,516.,x);
    float neck=ramp(435.,326.,x)*ramp(420.,350.,y);
    chest=rotate_at(chest,381.,352.,neck*(2.5*b+4.4*lift-3.1*load))+neck*vec2(-7.*lift,3.*load);
    p=mix(p,chest,plate);
    vec2 bone=rotate_at(v,678.,643.,2.1*lean-3.85*load+2.7*lift+.47*b+1.17*brace);
    float arm=ramp(538.,637.,x)*ramp(304.,415.,y);
    p=mix(p,bone,arm*ramp(701.,646.,y));
    p=mix(p,v,ramp(613.,697.,y)*ramp(494.,574.,x));
    if(z==1.){
        vec2 fist=rotate_at(v,222.,407.,3.*wave(seconds,3.,.91)+1.55*lean+2.8*lift-1.25*brace);
        fist+=vec2(6.*lean-7.*lift-6.*load,-9.*wave(seconds,3.,.71)-25.*lift+4.*load);
        p=mix(p,fist,ramp(402.,494.,y));
    }
    return vec3(p,initial.z);
}

vec3 articulate_ant(vec2 v,float z,vec3 initial){
    float x=v.x,y=v.y;
    float sw=wave(seconds,3.,1.31);
    float sniff=beat(seconds,2.38,.55)+.82*beat(seconds,7.63,.43)+.58*beat(seconds,10.32,.29);
    float tick=beat(seconds,3.8,.14)+.73*beat(seconds,4.23,.134)+.86*beat(seconds,9.33,.16);
    float settle=beat(seconds,3.12,.32)+.82*beat(seconds,8.36,.3)+.58*beat(seconds,10.85,.29);
    // Rotate about the waist. Each successive band follows the previous joint.
    vec2 p=v;
    float ring=ramp(621.,679.,x-.20*(y-330.));
    float cap=ramp(703.,761.,x+.24*(y-371.));
    float pin=ramp(734.,804.,x+.2*(y-400.));
    p=rotate_at(p,746.,408.,pin*(2.45*wave(seconds,6.,1.41)+2.32*tick));
    p=rotate_at(p,689.,353.,cap*(2.06*wave(seconds,4.,1.02)+2.8*settle));
    p=rotate_at(p,621.,342.,ring*(1.71*wave(seconds,4.,.68)-1.9*sniff));
    p=rotate_at(p,496.,367.,-2.32*wave(seconds,4.,.36)-3.4*sniff+1.23*sw+1.6*settle);
    p+=vec2(4.4*sw-3.78*sniff+1.7*wave(seconds,5.,.43),-6.8*wave(seconds,5.,.43)+3.1*tick);
    float armor=ramp(430.,531.,x)*ramp(491.,405.,y);
    if(z==5.)armor=max(armor,ramp(712.,774.,x));
    return vec3(mix(initial.xy,p,armor),initial.z);
}

void vertex() {
    tint=COLOR;
    effect=0.;
    emitter=vec2(0.);
    side_flame=vec2(0.);
    float zone=floor((UV.x+.5)*.5);
    vec3 pose=vec3(VERTEX,0.);
    if (UV.y>1.5) {
        // Only the four vertices behind the body need the extra attachment points.
        effect=1.;
        UV.y-=2.;
        if (actor_id==0) {
            emitter=pose_cinder(vec2(559.,62.),seconds,0.).xy;
            side_flame=pose_cinder(vec2(646.,329.),seconds,0.).xy;
        } else {
            emitter=pose_wyvern(vec2(44.,364.),seconds,0.).xy;
        }
    } else {
        UV.x-=2.*zone;
        if (actor_id==0) pose=pose_cinder(VERTEX,seconds,zone);
        else if (actor_id==1) pose=articulate_drudge(VERTEX,zone,pose_drudge(VERTEX,seconds,zone));
        else if (actor_id==2) pose=articulate_ant(VERTEX,zone,pose_ant(VERTEX,seconds,zone));
        else if (actor_id==3) pose=pose_golem(VERTEX,seconds,zone);
        else pose=pose_wyvern(VERTEX,seconds,zone);
    }
    VERTEX=pose.xy;
    shading=pose.z;
}

float glow(vec2 p,float a,float b){
    vec2 k=p/vec2(a,b);
    return exp(-dot(k,k));
}
float hot(vec3 c){
    return smoothstep(.49,.95,c.r)*smoothstep(.15,.55,c.r-c.b);
}
vec3 molten(vec3 c,float value){
    float mask=hot(c);
    // Keep actual black seams, hard gold centers and orange half tones.
    vec3 fill=vec3(.39,.66,.23)*vec3(1.-c.r*.72,1.-c.g*.39,.18+c.g);
    return c+mask*value*fill;
}
vec3 lid(vec3 c,vec2 p,vec2 center,vec2 scale,float slant,float k){
    vec2 q=p-center;
    q.y+=q.x*slant;
    q/=scale;
    float arc=1.04-q.x*q.x;
    float edge=mix(-1.3,1.08,k)*arc;
    float mask=(1.-smoothstep(.89,1.06,abs(q.x)))*(1.-smoothstep(arc-.08,arc+.09,abs(q.y)));
    float cover=smoothstep(-.05,.05,edge-q.y)*mask*smoothstep(.03,.25,k);
    vec3 amber=mix(vec3(.395,.059,.022),vec3(.99,.53,.112),smoothstep(-.06,.67,edge-q.y));
    float edgeInk=(1.-smoothstep(.043,.195,abs(q.y-min(edge,.63*arc)-.024)))*mask*smoothstep(.04,.31,k);
    return mix(mix(c,amber,cover),vec3(.19,.035,.017),edgeInk);
}

// A few rising, fading coals close to the moving flame or snout.
// All cycles share the twelve-second clock of the resting mesh.
float sparks(vec2 delta,float t) {
    float sum=0.;
    for (int i=0;i<5;i++) {
        float k=float(i);
        float age=fract((4.+mod(k,3.))*t/TAU+k*.417);
        vec2 center=vec2(28.*sin(4.*age+k*13.)-18.*age,16.-121.*age);
        sum+=glow(delta-center,2.4,4.2)*sin(3.14159265*age);
    }
    return sum;
}

void fragment() {
    vec2 p=UV*design_size;
    float t=seconds*TAU/12.;
    if (effect>.5) {
        float warmth;
        float flecks;
        if (actor_id==0) {
            vec2 d=(p-emitter)*.665903;
            vec2 side=(p-side_flame)*.665903;
            float flare=beat(seconds,2.13,.37)+.83*beat(seconds,7.88,.51);
            warmth=(.14+.15*flare+.024*sin(7.*t))*
                (glow(d-vec2(-9.,92.),114.,152.)+glow(side,70.,108.));
            flecks=sparks(d,t)*.84;
        } else {
            vec2 d=(p-emitter)*1.203096;
            float vent=beat(seconds,4.56,.39)+.75*beat(seconds,10.08,.46);
            warmth=.35*glow(d-vec2(-21.,16.),74.,47.)*vent;
            flecks=sparks(d+vec2(40.,-16.),t)*vent;
        }
        COLOR=tint*vec4(1.,.276+.36*flecks,.034+.11*flecks,min(.95,warmth+flecks));
    } else {
        vec4 raw=texture(TEXTURE,UV);
        if(raw.a<.03)discard;
        vec3 c=raw.rgb;
        float heat=0.;
        if(actor_id==0){
            float flare=beat(seconds,2.13,.37)+.83*beat(seconds,7.88,.51);
            float wick=(1.-smoothstep(340.,449.,p.y))+.67*glow(p-vec2(591.,550),54.,68.);
            float sweep=sin(.037*p.y+.031*p.x+13.*t+1.23*sin(.036*p.x+7.*t));
            float lick=sin(.047*p.y+11.*t+.022*p.x+1.1*cos(.016*p.y+8.*t));
            vec2 shift=wick*vec2(sweep*4.8+1.75*lick,5.25*lick-3.*sweep);
            vec4 inner=texture(TEXTURE,UV+shift/design_size);
            c=mix(c,inner.rgb,smoothstep(.24,.8,inner.a)*smoothstep(.17,.55,c.r)*.86);
            c+=vec3(.1,.127,.065)*wick*(.57*sweep+.38*lick+flare)*smoothstep(.49,.82,c.r);
            c=molten(c,.115*sin(6.*t-.02*p.y)+.261*flare);
            float blink=beat(seconds,4.53,.075)+beat(seconds,9.78,.075)+.68*beat(seconds,10.08,.063);
            c=lid(c,p,vec2(372.,492),50.*vec2(1.,.51),.52,blink);
            c=lid(c,p,vec2(253.,503),vec2(16.5,19.5),-.88,blink);
            heat=flare*.8+.28*sweep;
        }else{
            float breath=sin(t*3.-1.);
            float soot=smoothstep(.11,.42,c.r)*(1.-hot(c))*(1.-smoothstep(.04,.2,c.r-c.b));
            vec2 eye,dim;
            float flash=0.;
            if(actor_id==1){
                float draw=beat(seconds,3.83,.78)+.88*beat(seconds,9.53,.78);
                heat=.19*sin(3.*t+p.y*.012-.004*p.x)+.31*draw+.095*sin(6.*t+p.x*.018+.023*p.y);
                eye=vec2(309.,311);
                dim=vec2(27.,18);
                flash=.82*draw;
                c+=soot*vec3(.089,.053,.026)*draw*glow(p-vec2(472.,255),266.,205.);
            }else if(actor_id==2){
                float probe_heat=beat(seconds,2.39,.6)+beat(seconds,7.7,.43)+beat(seconds,10.34,.32);
                heat=.24*sin(5.*t+.013*p.x-.009*p.y)+.14*sin(9.*t-.017*p.x-.022*p.y)+.15*probe_heat;
                eye=vec2(229.,418);
                dim=vec2(35.,21);
                flash=.66*probe_heat;
            }else if(actor_id==3){
                float lift=beat(seconds,3.21,.86)+.81*beat(seconds,8.42,.74);
                heat=.23*sin(3.*t+p.y*.012-1.6)+.14*lift+.085*sin(6.*t-.021*p.x);
                eye=vec2(177.,286);
                dim=vec2(39.,44);
                flash=.58*lift+.15*breath;
                c+=vec3(.16,.055,.012)*glow(p-vec2(253.,438),94.,60.)*(.6+.5*breath+.55*lift);
                c+=soot*vec3(.084,.049,.026)*abs(sin(t*2.+p.x*.012-.009*p.y))*smoothstep(508.,706.,p.x);
            }else{
                float inhale=beat(seconds,3.82,.81)+.7*beat(seconds,9.13,.82);
                float vent=beat(seconds,4.52,.46)+.76*beat(seconds,10.03,.51);
                heat=.26*sin(3.*t-.009*p.x+.012*p.y)+.33*inhale+.18*vent;
                eye=vec2(103.,340);
                dim=vec2(27.,14);
                flash=.8*inhale+.27*vent;
                c+=vec3(.26,.087,.01)*glow(p-vec2(388.,570),91.,53.)*(.37+.21*breath+inhale);
                c+=vec3(.43,.125,.012)*glow(p-vec2(108.,383),49.,22.)*vent;
                float membrane=smoothstep(.051,.19,c.r-c.g)*(1.-hot(c));
                float ray=.5+.5*sin(p.x*.024+p.y*.047-3.*t);
                c+=membrane*vec3(.124,.035,.01)*ray*(.49+.77*inhale);
            }
            float focus=glow(p-eye,dim.x,dim.y);
            c=molten(c,heat+flash*focus);
            c+=vec3(.227,.09,.007)*focus*(.59+flash);
            c+=soot*vec3(.037,.024,.016)*heat;
        }
        COLOR=tint*vec4(clamp(c*(1.+shading),0.,1.),raw.a>.97 ? 1. : raw.a);
    }
}
