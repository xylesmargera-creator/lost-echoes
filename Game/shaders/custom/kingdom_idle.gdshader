// Mesh poses in the drawing units of the two Black Kingdom idle studies.
// A shared shader moves the original textures. Only the local clock changes per tick.
shader_type canvas_item;
render_mode unshaded;
uniform int actor_id;
uniform float seconds;
uniform vec2 design_size;
uniform vec2 eye;
// Handler origin and scale in the dog's drawing space, plus his phase.
uniform vec4 handler;
varying vec4 tint;
varying float shading;
varying vec2 detail;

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

vec3 pose_overseer(vec2 p, float t, float zone, float tip_y) {
    float x = p.x;
    float y = p.y;
    // Right pauldron, vambrace, whip hand. The lash clears the back leg.
    float edge = 321.0
        - 10.0 * clamp((y-244.0)/91.0, 0.0, 1.0)
        - 16.0 * clamp((y-335.0)/117.0, 0.0, 1.0)
        - 13.0 * clamp((y-452.0)/23.0, 0.0, 1.0)
        - 23.0 * clamp((y-475.0)/35.0, 0.0, 1.0)
        - 17.0 * clamp((y-510.0)/52.0, 0.0, 1.0)
        - 11.0 * clamp((y-562.0)/39.0, 0.0, 1.0)
        - 7.0 * clamp((y-601.0)/42.0, 0.0, 1.0)
        - 18.0 * clamp((y-643.0)/69.0, 0.0, 1.0)
        - 11.0 * clamp((y-712.0)/97.0, 0.0, 1.0)
        + 22.0 * clamp((y-809.0)/90.0, 0.0, 1.0)
        - 11.0 * clamp((y-899.0)/57.0, 0.0, 1.0)
        + 6.0 * clamp((y-956.0)/44.0, 0.0, 1.0);
    float arm_weight=ramp(edge+4.0,edge-4.0,x)*ramp(158.0,287.0,y);
    float hand_weight=arm_weight*ramp(273.0,363.0,y);
    float wrist=ramp(360.0,447.0,y)*hand_weight;
    float whip=wrist*ramp(506.0,576.0,y);
    float neck=ramp(183.0,121.0,y);
    float lock=ramp(358.0,326.0,x)*box(30.0,57.0,99.0,116.0,y);
    float legs=ramp(874.0,394.0,y);
    float chest=ramp(404.0,213.0,y);
    float ribs=box(165.0,235.0,294.0,376.0,y)*box(275.0,311.0,480.0,517.0,x);
    float shoulder=ramp(451.0,506.0,x)*ramp(203.0,299.0,y)*ramp(465.0,397.0,y);
    float hand=ramp(526.0,596.0,x)*ramp(440.0,389.0,y);
    float fingers=hand*ramp(343.0,301.0,y);
    float cuffs=box(308.0,339.0,421.0,456.0,x)*box(389.0,434.0,535.0,580.0,y);
    float far=box(359.0,380.0,417.0,437.0,x);
    float skirt=ramp(488.0,559.0,y)*ramp(463.0+0.115*(y-485.0),510.0+0.115*(y-485.0),x);
    float skirt2=box(213.0,226.0,240.0,272.0,x)*ramp(490.0,652.0,y)*ramp(782.0,726.0,y);
    skirt*=ramp(868.0,823.0,y)*ramp(505.0+0.34*(y-683.0),541.0+0.34*(y-683.0),x);
    skirt2*=1.0-arm_weight;
    float wind=ramp(434.0,803.0,y)*0.84;
    float sash=box(465.0,485.0,512.0,548.0,x)*box(375.0,415.0,528.0,580.0,y);
    float sway=wave(t,2.0,0.86);
    float glance=beat(t,3.8,0.6);
    float grip=beat(t,7.27,0.43);
    float settle=beat(t,8.35,0.76);
    float w_air=wave(t,3.0,0.18)+0.21*wave(t,6.0,0.49);
    // Flex the free fingers, then relax the palm and elbow in sequence.
    pivot_at(p,fingers,613.0,324.0,-10.0*wave(t,4.0,0.78)-28.0*grip+6.0*glance);
    pivot_at(p,hand,591.0,355.0,5.6*wave(t,3.0,0.76)-14.0*beat(t,7.06,0.56)+6.0*settle);
    pivot_at(p,shoulder,508.0,372.0,-6.2*wave(t,3.0,0.41)-10.0*beat(t,6.93,0.74)+2.5*sway);
    pivot_at(p,neck,386.0,152.0,2.1*wave(t,3.0,0.56)+5.9*glance-3.1*grip);
    shift_by(p,lock,-2.0*wave(t,5.0,0.25),0.8*wave(t,4.0,0.54));
    shift_by(p,neck,2.8*wave(t,2.0,0.27)-3.4*glance,-1.7*wave(t,3.0,0.61));
    // Shoulder rotation carries the whole lash. The hanging portion compensates under gravity.
    float arm=2.3*wave(t,3.0,0.57)+3.0*beat(t,7.45,0.62)-1.5*glance;
    float fore=2.8*wave(t,3.0,0.91)-3.2*beat(t,8.04,0.57);
    float bend=2.45*wave(t,3.0,1.05)+2.2*beat(t,7.93,0.6);
    pivot_at(p,whip,180.0,505.0,-arm-fore-bend+2.2*wave(t,3.0,1.55)+1.2*wave(t,2.0,0.48));
    pivot_at(p,wrist,208.0,440.0,bend);
    pivot_at(p,hand_weight,245.0,325.0,fore);
    pivot_at(p,arm_weight,297.0,224.0,0.78*arm);
    shift_by(p,whip,3.8*wave(t,4.0,0.33)*ramp(520.0,973.0,y),0.0);
    shift_by(p,cuffs,(y-385.0)*0.067*((1.0-far)*wave(t,5.0,0.22)+far*wave(t,5.0,0.55)),1.4*wave(t,3.0,0.66));
    shift_by(p,sash,4.0*wave(t,5.0,0.19),-1.6*wave(t,4.0,0.25));
    shift_by(p,skirt,wind*(12.5*wave(t,4.0,1.2)+8.7*wave(t,2.0,0.67)+6.0*wave(t,7.0,1.3)),wind*(-5.0*wave(t,4.0,1.13)));
    shift_by(p,skirt2,6.0*wave(t,4.0,0.9),-3.3*wave(t,4.0,1.3));
    shift_by(p,ribs,0.027*(x-395.0)*w_air,0.0);
    // Keep the entire outstretched arm coupled to the chest, including the whip tip.
    shift_by(p,max(chest,max(arm_weight,0.91*shoulder)),3.9*sway-5.0*grip,-7.2*w_air+3.0*glance);
    shift_by(p,max(legs,arm_weight),4.4*sway+2.2*wave(t,1.0,0.76),1.7*wave(t,3.0,0.59));
    // Let the lower loop take up slack. The brass tip skims the stone in front of his boot.
    float slack=whip*ramp(651.0,985.0,y);
    shift_by(p,slack,-17.5+3.0*wave(t,4.0,0.85),(981.0-tip_y)*0.89);
    // Delay horizontal movement along the whip without changing ground contact.
    float drag=clamp((y-565.)/419.,0.,1.);
    float delay=.51*drag;
    float trail=wave(t,3.,1.05+delay)-wave(t,3.,1.05);
    float tug=beat(t,7.83+delay,.44)-beat(t,7.54,.42)-.39*beat(t,8.82+delay,.35);
    p.x+=whip*drag*(9.4*trail-15.*tug);
    p.x+=slack*ramp(938.,978.,y)*ramp(119.,187.,x)*5.5*wave(t,4.,1.92);
    float shade=chest*0.026*w_air+0.055*cuffs*wave(t,5.0,0.42);
    return vec3(p,shade);
}

vec3 pose_master(vec2 p, float t, float zone) {
    float x = p.x;
    float y = p.y;
    float head=ramp(174.0,100.0,y)*ramp(510.0,450.0,x)+ramp(450.0,510.0,x)*ramp(122.0,85.0,y);
    float nearlock=box(339.0,366.0,383.0,407.0,x)*box(113.0,169.0,244.0,275.0,y);
    float farlock=box(398.0,413.0,432.0,453.0,x)*box(85.0,125.0,179.0,217.0,y);
    float shawl=ramp(551.0+0.62*(y-152.0),585.0+0.62*(y-152.0),x)*ramp(126.0,175.0,y)*ramp(448.0,387.0,y);
    float shawl2=box(523.0,541.0,564.0,586.0,x)*box(215.0,266.0,357.0,412.0,y);
    float throat=box(318.0,356.0,488.0,544.0,x)*box(99.0,156.0,226.0,272.0,y);
    float belt=ramp(669.0,310.0,y);
    float chest=ramp(328.0,186.0,y);
    float w_left = 400.0
        + 1.0 * clamp((y-192.0)/91.0, 0.0, 1.0)
        - 22.0 * clamp((y-283.0)/61.0, 0.0, 1.0)
        - 22.0 * clamp((y-344.0)/55.0, 0.0, 1.0)
        - 18.0 * clamp((y-399.0)/35.0, 0.0, 1.0)
        - 18.0 * clamp((y-434.0)/21.0, 0.0, 1.0)
        - 33.0 * clamp((y-455.0)/30.0, 0.0, 1.0)
        - 43.0 * clamp((y-485.0)/54.0, 0.0, 1.0)
        - 45.0 * clamp((y-539.0)/261.0, 0.0, 1.0);
    float arm=ramp(w_left+26.0,w_left-31.0,x)*ramp(159.0,252.0,y);
    float fore=arm*ramp(261.0,321.0,y);
    float grip=arm*ramp(350.0,416.0,y);
    float hook=grip*ramp(385.0,319.0,x);
    float edge = 541.0
        - 20.0 * clamp((y-125.0)/89.0, 0.0, 1.0)
        + 14.0 * clamp((y-214.0)/34.0, 0.0, 1.0)
        + 16.0 * clamp((y-248.0)/47.0, 0.0, 1.0)
        + 29.0 * clamp((y-295.0)/44.0, 0.0, 1.0)
        + 20.0 * clamp((y-339.0)/22.0, 0.0, 1.0)
        - 9.0 * clamp((y-361.0)/37.0, 0.0, 1.0)
        + 11.0 * clamp((y-398.0)/59.0, 0.0, 1.0)
        + 8.0 * clamp((y-457.0)/23.0, 0.0, 1.0)
        + 8.0 * clamp((y-480.0)/24.0, 0.0, 1.0)
        + 10.0 * clamp((y-504.0)/10.0, 0.0, 1.0)
        + 23.0 * clamp((y-514.0)/16.0, 0.0, 1.0)
        + 4.0 * clamp((y-530.0)/35.0, 0.0, 1.0)
        + 8.0 * clamp((y-565.0)/15.0, 0.0, 1.0)
        + 12.0 * clamp((y-580.0)/16.0, 0.0, 1.0)
        + 65.0 * clamp((y-596.0)/14.0, 0.0, 1.0);
    float w_right=ramp(edge-32.0,edge+21.0,x)*ramp(159.0,242.0,y)*(1.0-ramp(339.0,406.0,y))+zone*ramp(339.0,406.0,y);
    w_right*=1.0-ramp(646.0,686.0,x)*ramp(388.0,355.0,y);
    shawl2*=1.0-w_right;
    float chain=w_right*ramp(418.0,460.0,y);
    float palm=w_right*ramp(335.0,379.0,y);
    float bracer=w_right*ramp(228.0,292.0,y);
    float end=chain*ramp(476.0,540.0,y);
    float cloth=box(356.0,394.0,505.0,530.0,x)*box(311.0,387.0,623.0,666.0,y);
    float tail=box(459.0,507.0,556.0,597.0,x)*box(443.0,516.0,629.0,680.0,y);
    float tail2=ramp(546.0+0.73*(y-450.0),576.0+0.73*(y-450.0),x)*box(459.0,551.0,662.0,716.0,y)*(1.0-w_right);
    cloth*=ramp(668.0,561.0,y)+ramp(561.0,668.0,y)*ramp(416.0,465.0,x);
    float sleeve=box(349.0,390.0,532.0,593.0,x)*box(128.0,188.0,249.0,302.0,y);
    float breath=wave(t,4.0,0.64)+0.15*wave(t,8.0,0.91);
    float w_hold=beat(t,4.57,0.41);
    float watch=beat(t,2.36,0.71);
    float w_lower=beat(t,9.81,0.65);
    float lean=wave(t,2.0,1.54);
    float gust=wave(t,5.0,0.26)+0.45*wave(t,8.0,0.36)+1.1*beat(t,8.75,0.48);
    pivot_at(p,head,418.0,137.0,-3.3*wave(t,4.0,0.93)-5.9*watch+6.0*w_hold-4.1*w_lower);
    shift_by(p,head,-5.7*watch+6.0*w_hold+2.0*lean,-2.2*wave(t,4.0,0.88)+2.1*watch);
    shift_by(p,nearlock,5.0*wave(t,5.0,0.57)+3.0*wave(t,4.0,1.2)+2.0*gust,1.8*wave(t,5.0,0.31));
    shift_by(p,farlock,4.0*wave(t,5.0,0.43)+1.8*gust,1.5*wave(t,5.0,0.2));
    shift_by(p,throat,1.4*wave(t,4.0,0.86),-2.0*breath);
    pivot_at(p,shawl,567.0,164.0,-2.6*gust-0.83*lean);
    pivot_at(p,shawl2,531.0,222.0,-3.3*wave(t,5.0,0.51));
    // The curved iron stays rigid from pommel to point.
    pivot_at(p,grip,313.0,414.0,3.0*wave(t,4.0,1.19)+5.6*w_lower-3.8*w_hold);
    pivot_at(p,fore,365.0,286.0,2.8*wave(t,4.0,1.1)+1.8*watch);
    pivot_at(p,arm,379.0,203.0,1.5*wave(t,4.0,0.74)-1.7*lean);
    // Suspended chain follows the hand with a damped delay.
    float lead=6.5*wave(t,4.0,1.27)+7.1*beat(t,4.87,0.42)-6.3*beat(t,5.48,0.49);
    pivot_at(p,end,675.0,487.0,4.3*wave(t,5.0,1.58));
    pivot_at(p,chain,644.0,416.0,lead);
    pivot_at(p,palm,632.0,371.0,-3.8*wave(t,4.0,0.94)-5.0*w_hold);
    pivot_at(p,bracer,594.0,284.0,-3.2*wave(t,4.0,0.85)+4.0*w_hold);
    pivot_at(p,w_right,539.0,177.0,1.6*wave(t,4.0,0.33)-1.6*lean+2.5*w_hold);
    shift_by(p,w_right,-3.0*w_hold,-10.0*w_hold);
    float take=beat(t,2.77,.38)+.48*beat(t,3.33,.32);
    pivot_at(p,w_right,536.,188.,1.75*take);
    shift_by(p,w_right,-1.6*take,-13.*take);
    pivot_at(p,chain,644.,416.,-2.6*beat(t,3.06,.35));
    float wind=wave(t,4.0,1.45)+0.49*wave(t,6.0,0.13);
    pivot_at(p,cloth,431.0,340.0,-2.0*wind);
    pivot_at(p,tail,461.0,461.0,-1.6*wave(t,4.0,1.61));
    pivot_at(p,tail2,560.0,491.0,-2.1*wind);
    shift_by(p,sleeve,0.029*(x-450.0)*breath,0.0);
    float arms=max(arm,w_right);
    shift_by(p,max(chest,0.91*arms),-5.4*lean-5.6*watch+6.0*w_hold,-8.25*breath-4.0*w_hold);
    shift_by(p,max(belt,arms),-3.6*lean,1.6*wave(t,4.0,1.22));
    float shade=chest*0.032*breath+0.03*shawl*gust;
    return vec3(p,shade);
}

vec3 pose_hound(vec2 p, float t, float zone) {
    float x = p.x;
    float y = p.y;
    float feet=ramp(518.0,278.0,y);
    float haunch=ramp(430.0,649.0,x)*ramp(519.0,301.0,y);
    float torso=ramp(536.0,272.0,x)*ramp(462.0,223.0,y);
    float breath=box(177.0,263.0,443.0,543.0,x)*box(68.0,158.0,324.0,432.0,y);
    float head=ramp(331.0-0.25*(y-109.0),228.0-0.22*(y-109.0),x)*ramp(335.0,230.0,y);
    float neck=box(126.0,177.0,265.0,321.0,x)*ramp(385.0,273.0,y);
    float w_lower=ramp(192.0,127.0,x)*ramp(177.0-0.29*(x-104.0),204.0-0.29*(x-104.0),y)*ramp(259.0,223.0,y);
    float ear1=box(132.0,168.0,198.0,235.0,x)*box(21.0,59.0,74.0,115.0,y);
    float ear2=box(58.0,78.0,98.0,120.0,x)*box(36.0,52.0,84.0,108.0,y);
    float ring=box(163.0,200.0,231.0,274.0,x)*box(226.0,250.0,275.0,326.0,y);
    float tail=zone;
    float tip=ramp(680.0,773.0,x)*tail;
    float tip2=ramp(761.0,842.0,x)*tail;
    float tip3=ramp(811.0,885.0,x)*tail;
    float mane=box(268.0,325.0,400.0,466.0,x)*ramp(198.0,126.0,y);
    float sniff=beat(t,1.92,0.34)+0.69*beat(t,2.57,0.22);
    float pull=beat(t,4.39,0.4)+0.34*beat(t,5.05,0.21);
    float listen=beat(t,7.7,0.47);
    float pant=wave(t,8.0,0.17)+0.18*wave(t,16.0,0.22);
    float w_shift=wave(t,3.0,0.24);
    pivot_at(p,ear1,186.0,97.0,17.0*beat(t,1.52,0.092)+10.0*beat(t,1.81,0.074)+20.0*beat(t,7.24,0.11)-3.8*w_shift);
    pivot_at(p,ear2,102.0,105.0,-14.0*beat(t,1.64,0.1)-12.0*beat(t,7.39,0.12));
    pivot_at(p,w_lower,144.0,177.0,-1.95*(1.0+wave(t,11.0,0.2))-4.0*pull);
    pivot_at(p,ring,213.0,237.0,7.4*wave(t,6.0,0.68)-9.0*pull);
    pivot_at(p,head,247.0,189.0,-6.75*sniff-2.8*pant+7.5*listen-3.1*pull+1.3*wave(t,3.0,0.72));
    shift_by(p,head,-6.0*sniff-7.0*pull+3.0*listen,2.4*wave(t,6.0,0.33));
    float scent=beat(t,1.96,.38)+.61*beat(t,2.49,.18);
    float draw=beat(t,2.91,.37);
    pivot_at(p,head,252.,206.,-9.6*scent+3.4*draw);
    shift_by(p,head,-16.5*scent+9.3*draw,11.*scent-4.1*draw);
    shift_by(p,torso,-8.8*scent+4.*draw,3.2*scent);
    shift_by(p,mane,2.55*wave(t,7.0,0.22),-2.3*pant);
    shift_by(p,breath,2.4*pant,(y-245.0)*0.043*pant);
    shift_by(p,torso,-9.6*pull+4.0*w_shift-1.8*pant, -5.2*pant+6.6*pull-4.0*listen);
    shift_by(p,haunch,3.7*wave(t,3.0,0.81),-2.9*wave(t,6.0,0.6));
    shift_by(p,feet,4.1*w_shift-5.7*pull,1.9*wave(t,3.0,0.39));
    // A low, heavy three-joint tail. Motion dies at the rear hock.
    pivot_at(p,tip3,830.0,360.0,10.7*wave(t,5.0,1.42)+4.2*wave(t,7.0,0.97));
    pivot_at(p,tip2,754.0,350.0,10.5*wave(t,4.0,1.07)-6.0*listen);
    pivot_at(p,tip,666.0,314.0,9.6*wave(t,4.0,0.58)+3.5*wave(t,2.0,0.66)-10.8*pull);
    float shade=0.031*breath*pant+0.06*head*pull;
    return vec3(p,shade);
}

vec3 pose_bailiff(vec2 p, float t, float zone) {
    float x = p.x;
    float y = p.y;
    float w_base=ramp(865.0,411.0,y);
    float upper=ramp(403.0,202.0,y);
    float breast=box(126.0,218.0,280.0,387.0,y)*(x-401.0)*0.023;
    float head=ramp(191.0,133.0,y)*ramp(487.0,434.0,x);
    float shoulder=ramp(421.0,553.0,x)*box(106.0,163.0,307.0,419.0,y);
    float wind=ramp(503.0,860.0,y);
    float apron=box(255.0,330.0,451.0,488.0,x)*wind;
    float outer=ramp(541.0+0.38*(y-677.0),596.0+0.38*(y-677.0),x)*wind*ramp(864.0,809.0,y);
    float trim=ramp(267.0,239.0,x)*box(443.0,558.0,613.0,701.0,y);
    float band=ramp(574.0,646.0,x)*box(203.0,258.0,345.0,383.0,y);
    float pendant=box(354.0,381.0,410.0,438.0,x)*box(388.0,523.0,569.0,621.0,y);
    float handle=ramp(112.0,29.0,abs(y-0.512*x-277.0));
    handle=max(handle,ramp(281.0,144.0,x)*ramp(80.0,169.0,y)*ramp(637.0,460.0,y));
    handle=max(handle,ramp(124.0,52.0,length(vec2(x-218.0,y-393.0))));
    handle=max(handle,ramp(124.0,52.0,length(vec2(x-562.0,y-562.0))));
    float rim=ramp(256.0,165.0,y)*ramp(372.0,475.0,x);
    float flex=wave(t,3.0,0.12)+0.2*wave(t,6.0,0.45);
    float w_shift=wave(t,2.0,0.77);
    float up=beat(t,3.54,0.66);
    float check=beat(t,3.74,0.61);
    float sink=beat(t,4.76,0.49);
    float alert=beat(t,9.23,0.54);
    // He checks the heat, lowers the iron and then squares his shoulders.
    pivot_at(p,head,405.0,162.0,2.25*wave(t,3.0,0.43)-7.7*check+4.4*alert);
    shift_by(p,head,-3.6*check+2.6*wave(t,2.0,0.35),2.6*check-1.6*alert);
    pivot_at(p,shoulder,502.0,259.0,1.3*w_shift+1.65*up);
    shift_by(p,band,5.4*wave(t,5.0,0.24)+2.3*wave(t,8.0,0.0),1.6*w_shift);
    shift_by(p,upper,-3.0*w_shift-1.9*up,-8.0*flex-3.7*alert);
    p.x+=flex*breast;
    float dx=5.1*w_shift+2.5*up;
    float dy=1.5*wave(t,4.0,0.77)-1.4*flex;
    shift_by(p,w_base,dx,dy);
    float a=1.3*wave(t,3.0,0.16)+0.45*wave(t,5.0,0.2)+5.48*up-0.97*sink-0.68*alert;
    shift_by(p,pendant,4.0*wave(t,3.0,0.53)-3.0*up,-1.4*flex);
    shift_by(p,apron,8.5*wave(t,3.0,0.66)+4.4*wave(t,5.0,0.25)-3.4*w_shift,2.8*wave(t,3.0,0.43));
    shift_by(p,outer,13.0*wave(t,3.0,1.1)+4.0*wave(t,7.0,0.19),-5.3*wave(t,3.0,0.95));
    shift_by(p,trim,4.5*wave(t,4.0,0.56),1.8*w_shift);
    solid(p,vec2(x,y),handle,421.0,493.0,a,dx+2.3*wave(t,3.0,0.6)+3.3*up,dy-5.3*wave(t,3.0,0.33)-14.1*up+3.1*sink);
    float shade=rim*(0.048*flex+0.048*up)+apron*(0.036*w_shift);
    return vec3(p,shade);
}

vec3 pose_collector(vec2 p, float t, float zone) {
    float x = p.x;
    float y = p.y;
    float w_base=ramp(858.0,414.0,y);
    float chest=ramp(428.0,164.0,y);
    float belly=box(156.0,272.0,358.0,446.0,y)*ramp(399.0,216.0,x);
    float throat=ramp(178.0,117.0,y)*box(245.0,285.0,409.0,445.0,x);
    float bang=ramp(331.0,303.0,x)*box(26.0,50.0,73.0,93.0,y);
    float elbow=ramp(241.0,147.0,x)*ramp(433.0,310.0,y);
    float palm=elbow*ramp(145.0,82.0,x)*ramp(309.0,246.0,y);
    float fingers=palm*ramp(255.0,214.0,y);
    float index=fingers*ramp(74.0,38.0,x);
    float cuff=ramp(193.0,129.0,x)*box(261.0,311.0,383.0,423.0,y);
    float chain=box(191.0,227.0,267.0,302.0,x)*box(269.0,354.0,397.0,438.0,y);
    float tassel=box(303.0,326.0,352.0,385.0,x)*box(432.0,541.0,585.0,630.0,y);
    float end=box(473.0,508.0,541.0,585.0,x)*box(656.0,719.0,785.0,807.0,y);
    float capeL=ramp(219.0-0.037*(y-690.0),126.0-0.037*(y-690.0),x)*ramp(388.0,884.0,y);
    float capeR=ramp(501.0+0.23*(y-730.0),567.0+0.23*(y-730.0),x)*ramp(393.0,889.0,y);
    float centre=box(292.0,323.0,378.0,424.0,x)*ramp(578.0,816.0,y)*ramp(860.0,820.0,y);
    float sash=box(361.0+0.3*(y-400.0),403.0+0.3*(y-400.0),497.0+0.3*(y-400.0),532.0+0.3*(y-400.0),x)*box(399.0,590.0,775.0,830.0,y);
    float book=box(320.0,399.0,555.0,630.0,x+0.27*(y-328.0))*box(151.0,213.0,450.0,528.0,y-0.445*(x-489.0));
    book=max(book,box(347.0,411.0,501.0,582.0,x)*box(303.0,376.0,447.0,516.0,y));
    float mark=box(390.0,432.0,558.0,610.0,x)*box(190.0,253.0,377.0,439.0,y);
    float proud=wave(t,4.0,0.63)+0.15*wave(t,8.0,0.35);
    float lean=wave(t,2.0,1.77);
    float wait=beat(t,6.45,0.93);
    float curl=beat(t,6.11,0.22)+0.72*beat(t,6.86,0.19);
    float release=beat(t,7.53,0.39);
    float clutch=beat(t,1.89,0.51)+0.71*beat(t,9.72,0.47);
    // Turn the palm and crook two fingers in a short impatient double beckon.
    pivot_at(p,index,49.0,225.0,10.6*curl+2.3*wave(t,5.0,0.58));
    pivot_at(p,fingers,73.0,239.0,14.4*curl+3.8*wave(t,4.0,0.78)-3.6*release);
    pivot_at(p,palm,94.0,251.0,4.1*wave(t,3.0,0.51)+7.3*wait-4.3*release);
    pivot_at(p,elbow,177.0,291.0,3.0*wave(t,4.0,0.86)+6.2*wait+1.3*lean-2.7*release);
    shift_by(p,cuff,-4.5*wave(t,4.0,1.14)-4.5*wait,2.0*lean);
    shift_by(p,bang,2.4*wave(t,4.0,0.96)-1.8*wait,1.5*lean);
    pivot_at(p,throat,355.0,142.0,1.78*wave(t,4.0,0.93)+2.2*lean-6.1*wait+3.4*beat(t,8.05,0.48));
    shift_by(p,throat,-5.7*wait+3.0*lean,3.5*wait-2.0*clutch);
    shift_by(p,belly,-6.0*proud+1.7*lean,1.1*proud);
    shift_by(p,chest,3.3*lean-4.0*wait,-7.3*proud-3.4*clutch+2.2*wait);
    float dx=5.1*lean-3.1*wait;
    float dy=-1.9*proud+1.35*wave(t,3.0,0.76);
    shift_by(p,w_base,dx,dy);
    shift_by(p,chain,4.5*wave(t,4.0,1.15)+3.4*lean,-2.0*proud);
    shift_by(p,tassel,7.3*wave(t,3.0,0.24)+2.0*wave(t,5.0,0.0),0.9*lean);
    shift_by(p,centre,7.2*wave(t,2.0,0.66)+4.8*wave(t,5.0,0.61),-2.3*lean);
    shift_by(p,capeL,14.2*wave(t,2.0,0.87)+5.6*wave(t,5.0,0.68),3.7*wave(t,2.0,0.08));
    shift_by(p,capeR,13.4*wave(t,2.0,1.47)+5.2*wave(t,5.0,1.17),-4.7*wave(t,2.0,1.65));
    shift_by(p,sash,6.7*wave(t,3.0,1.28)+2.8*lean,-1.4*proud);
    shift_by(p,end,9.4*wave(t,4.0,1.09)-1.8*lean,1.1*proud);
    solid(p,vec2(x,y),book,495.0,336.0,1.35*wave(t,4.0,0.83)+2.9*clutch-1.4*wait,dx-8.8*clutch+2.7*wave(t,3.0,0.36),dy-4.1*wave(t,4.0,0.81)-11.1*clutch);
    float shade=mark*(0.067*clutch+0.023*proud)+0.037*lean*(capeR-capeL);
    return vec3(p,shade);
}

vec3 pose_executioner(vec2 p, float t, float zone) {
    // Hold the grip and blade together. Return to the original clock before the next drop.
    float hold=ramp(5.43,6.03,t)*ramp(7.43,6.87,t);
    float lower=beat(t,7.19,.15)*ramp(7.51,7.28,t);
    t=mix(t,6.11,hold);
    float x = p.x;
    float y = p.y;
    float w_base=ramp(777.0,414.0,y);
    float torso=ramp(401.0,215.0,y);
    float helm=ramp(292.0,183.0,y)*ramp(1067.0,985.0,x);
    float veil=box(865.0,907.0,989.0,1024.0,x)*box(207.0,275.0,312.0,346.0,y);
    float plate=ramp(996.0,1070.0,x)*ramp(336.0,196.0,y);
    float bicep=box(142.0,247.0,315.0,408.0,y)*(x-1028.0)*0.031;
    float chain=box(1027.0,1049.0,1077.0,1094.0,x)*box(371.0,445.0,480.0,507.0,y);
    float clasp=box(1075.0,1087.0,1105.0,1126.0,x)*box(380.0,431.0,452.0,484.0,y);
    float skirt=box(907.0,972.0,1127.0,1208.0,x)*ramp(524.0,790.0,y)*ramp(844.0,811.0,y);
    float fray=box(976.0,1010.0,1045.0,1116.0,x)*ramp(655.0,801.0,y);
    float red=ramp(1142.0+0.7*(y-571.0),1210.0+0.7*(y-571.0),x)*box(488.0,626.0,666.0,724.0,y);
    // One rigid bone includes the tip, broken plates, guard, shaft and gauntlets.
    float metal=ramp(941.0,902.0,x)*box(353.0,451.0,646.0,721.0,y);
    metal=max(metal,ramp(817.0,748.0,x)*ramp(350.0,444.0,y)*(1.0-ramp(670.0,723.0,x)*ramp(777.0,793.0,y)));
    float bar=ramp(122.0,42.0,abs(y-646.0+0.128*x));
    bar=max(bar,ramp(112.0,51.0,length(vec2(x-967.0,y-510.0))));
    bar=max(bar,ramp(112.0,51.0,length(vec2(x-1152.0,y-492.0))));
    float steel=max(metal,bar);
    float links=box(1017.0,1040.0,1097.0,1118.0,x)*box(353.0,386.0,480.0,500.0,y);
    float heavy=wave(t,3.0,1.22)+0.205*wave(t,6.0,1.54);
    float stance=wave(t,2.0,0.75);
    float brace=beat(t,4.52,0.41);
    float lift=beat(t,5.91,0.73)+0.21*beat(t,6.83,0.43);
    float drop=beat(t,7.53,0.39);
    float stare=beat(t,5.35,0.75);
    float nod=beat(t,10.06,0.59);
    // Lead with the eyes and chin. Raise the guard, ease back into the low stance.
    pivot_at(p,helm,972.0,223.0,2.1*wave(t,3.0,1.56)+6.9*stare-3.7*brace-3.8*nod);
    shift_by(p,helm,-5.7*stare+2.6*wave(t,2.0,0.46),-4.1*stare+2.4*nod);
    shift_by(p,veil,4.2*wave(t,4.0,0.47)+4.6*stare,1.95*stance);
    pivot_at(p,plate,1081.0,246.0,1.35*heavy+2.3*lift-1.6*brace);
    shift_by(p,torso,-4.1*heavy+3.1*stance-5.8*stare,-9.6*heavy+5.8*brace-4.6*lift+3.6*drop);
    shift_by(p,torso,1.2*lower,6.3*lower);
    p.x+=bicep*(heavy+0.47*lift);
    float dx=5.5*stance-4.0*brace+5.0*lift;
    float dy=-2.2*heavy+1.9*brace-2.6*lift;
    shift_by(p,w_base,dx,dy);
    float a=1.28*wave(t,3.0,1.63)+0.56*wave(t,2.0,0.1)-1.12*brace+3.03*lift-1.44*drop+1.6*hold-.65*lower;
    shift_by(p,chain,4.3*wave(t,4.0,0.37)-4.0*beat(t,5.44,0.52)+4.0*beat(t,7.18,0.4),-1.6*lift);
    shift_by(p,clasp,2.2*wave(t,4.0,0.48)+1.2*drop,-0.6*heavy);
    shift_by(p,skirt,8.2*wave(t,2.0,0.91)+4.4*wave(t,4.0,0.35)-5.9*lift,1.83*stance-2.9*lift);
    shift_by(p,fray,5.5*wave(t,5.0,0.77)+2.4*drop,2.0*stance);
    shift_by(p,red,5.9*wave(t,4.0,0.57)+3.6*lift,-6.8*wave(t,3.0,1.07)-3.4*drop);
    solid(p,vec2(x,y),steel,997.0,518.0,a,dx+3.3*wave(t,3.0,1.74)+5.2*lift,dy-5.7*wave(t,3.0,1.48)+4.1*brace-11.4*lift+4.4*drop);
    // Let both hanging chains follow the belt laterally, away from the rising shaft.
    float swing=-4.3*beat(t,5.51,0.49)+5.9*beat(t,6.65,0.53)+3.6*wave(t,4.0,0.37);
    p.x+=links*(x+dx+swing*((y-381.0)/100.0)-p.x)*0.73;
    float shade=plate*(0.052*heavy+0.066*lift)+skirt*(0.054*stance);
    return vec3(p,shade);
}

// The regular UV grid has a second set of seam vertices shifted by two in U.
// Extra geometry above V=1 is restricted to the chain and the blade drip.
void vertex() {
    tint=COLOR;
    float t=seconds;
    float zone=step(1.5,UV.x);
    vec3 pose=vec3(VERTEX,0.0);
    detail=vec2(0.0);
    if(UV.y>1.5) {
        if(actor_id==2) {
            vec2 start=handler.xy+handler.z*pose_master(vec2(695.0,581.0),handler.w,1.0).xy;
            vec2 end_pos=pose_hound(vec2(218.0,268.0),t,0.0).xy;
            vec2 span=end_pos-start;
            float u=UV.x;
            float sag=clamp(54.0-0.1*length(span)+4.0*wave(t,4.0,0.0),9.0,54.0);
    // Take up slack after the sniff. The endpoints stay on the animated hook and collar.
    sag=max(6.,sag+9.*beat(t,2.07,.35)-20.*beat(t,2.87,.41));
            vec2 tangent=span+vec2(0.0,4.0*sag*(1.0-2.0*u));
            vec2 normal=vec2(-tangent.y,tangent.x)/max(1.0,length(tangent));
            pose.xy=mix(start,end_pos,u)+vec2(0.0,4.0*sag*u*(1.0-u))+normal*(UV.y-2.5)*17.0;
            detail=vec2(u*8.0,UV.y-2.5);
            if(handler.z==0.0) pose.xy=vec2(0.0);
        } else {
            detail=VERTEX;
        }
    } else {
        UV.x-=2.0*zone;
        if(actor_id==0) {
            float tip=pose_overseer(vec2(194.6565,1001.7857),t,0.0,981.0).y;
            pose=pose_overseer(VERTEX,t,zone,tip);
        } else if(actor_id==1) pose=pose_master(VERTEX,t,zone);
        else if(actor_id==2) pose=pose_hound(VERTEX,t,zone);
        else if(actor_id==3) pose=pose_bailiff(VERTEX,t,zone);
        else if(actor_id==4) pose=pose_collector(VERTEX,t,zone);
        else pose=pose_executioner(VERTEX,t,zone);
    }
    VERTEX=pose.xy;
    shading=pose.z;
}

vec4 links_color(vec2 loc) {
    float dx=(fract(loc.x)-0.5)*13.0;
    float h=loc.y*11.0;
    float ring=length(vec2(max(0.0,abs(dx)-2.4),h));
    float edge=ramp(0.72,1.15,abs(h)/1.83);
    float joint=(1.0-edge)*ramp(1.9,3.8,abs(dx));
    float light=exp(-0.88*abs(ring-2.82))*ramp(-2.0,2.0,-h);
    vec3 metal=vec3(.07,.045,.045)+vec3(.46,.305,.208)*light;
    vec3 pin=vec3(.097,.065,.065)+vec3(.32,.204,.172)*exp(-2.0*abs(h+.7));
    return vec4(mix(metal,pin,joint),max(joint,ramp(2.0,.95,abs(ring-2.95))));
}

float ellipse(vec2 p,vec2 size) {
    vec2 q=p/size;
    return exp(-dot(q,q)*1.75);
}
vec4 blade_drop(vec2 p,float t) {
    // At release the drops inherit the blade's position and tangent.
    vec4 initial=t<7.63 ? vec4(126.89,742.04,.70,26.23) : vec4(133.14,782.56,4.38,44.89);
    float age=t-(t<7.63 ? 2.82 : 7.63);
    if(age<0.0 || age>2.9) return vec4(0.0);
    float g=2512.0;
    float hit=(sqrt(initial.w*initial.w+2.0*g*(855.75-initial.y))-initial.w)/g;
    float dt=min(age,hit);
    vec2 k=p-initial.xy-dt*initial.zw-vec2(0.0,.5*g*dt*dt);
    if(age<hit) {
        float r=length(k/vec2(3.35,5.1+9.0*age));
        vec3 crimson=mix(vec3(.48,.012,.014),vec3(.11,.001,.005),ramp(.41,.97,r));
        crimson+=vec3(.47,.19,.15)*ellipse(k-vec2(-.9,1.0),vec2(1.4,1.8));
        return vec4(crimson,ramp(1.16,.73,r));
    }
    float d=age-hit;
    float spot=ellipse(k,vec2(6.0+8.0*ramp(0.0,.075,d),3.7))
            +ellipse(k-vec2(11.0,1.4),vec2(3.8,2.0))+ellipse(k-vec2(-10.0,-1.0),vec2(2.0,1.6));
    float splash=(ellipse(k-vec2(-d*97.0,d*(1160.0*d-173.0)),vec2(1.8,2.6))
            +ellipse(k-vec2(d*122.0,d*(1160.0*d-136.0)),vec2(2.1,2.5)))*ramp(.15,.093,d);
    return vec4(.25,.004,.014,min(1.0,(spot+splash)*1.6)*ramp(2.81,.45,d));
}

void fragment() {
    float t=seconds;
    if(UV.y>1.5) {
        COLOR=(actor_id==2 ? links_color(detail) : blade_drop(detail,t))*tint;
    } else {
        vec2 p=UV*design_size;
        vec2 d=p-eye;
        vec4 art=texture(TEXTURE,UV);
        // The three older sprites do not ship mipmaps. Integrate their pixel
        // footprint at combat scale so fine gold trim does not sparkle in motion.
        if(actor_id==0 || actor_id==3 || actor_id==4) {
            vec2 dx=dFdx(UV);
            vec2 dy=dFdy(UV);
            float footprint=max(length(dx/TEXTURE_PIXEL_SIZE),length(dy/TEXTURE_PIXEL_SIZE));
            vec4 sum=vec4(0.0);
            for(int j=0;j<4;j++) {
                for(int i=0;i<4;i++) {
                    vec2 offset=(float(i)-1.5)*dx+(float(j)-1.5)*dy;
                    vec4 s=textureLod(TEXTURE,UV+offset*.25,0.0);
                    sum+=vec4(s.rgb*s.a,s.a);
                }
            }
            art=mix(art,vec4(sum.rgb/max(sum.a,.0001),sum.a/16.0),ramp(1.0,2.4,footprint));
        }
        float a=art.a<.03 ? 0.0 : (art.a>.97 ? 1.0 : art.a);
        vec3 c=art.rgb*(1.0+shading);
        float power=.49+.24*wave(t,4.0,.2*float(actor_id))+.36*beat(t,4.36,.5)+.4*beat(t,7.44,.38);
        if(actor_id>=3) power=.37+.15*wave(t,4.0,.2*float(actor_id-3))+.96*beat(t,5.35,.67)+.39*beat(t,9.64,.38);
        float outside=texture(TEXTURE,UV+vec2(2.6,-2.3)/design_size).a;
        c+=max(0.0,a-outside)*vec3(.39,.101,.063)*(.78+.36*power)*(1.0-ramp(.04,1.0,UV.y));
        if(actor_id==0) {
            d.y+=d.x*.35;
            float shut=min(1.0,1.5*(beat(t,2.77,.051)+beat(t,8.52,.072)+beat(t,8.85,.042)));
            vec3 lid=mix(vec3(.122,.064,.061),vec3(.69,.49,.383),ramp(.65,1.9,abs(d.y-1.6+.021*d.x*d.x)));
            c=mix(c,lid,shut*ramp(1.1,.8,length(d/vec2(9.8,4.35))));
        } else if(actor_id<=2) {
            float f=exp(-dot(d,d)/(actor_id==2 ? 68.0 : 39.0));
            float shut=actor_id==1 ? beat(t,6.17,.064) : beat(t,3.1,.059)+beat(t,9.3,.085);
            c+=vec3(.38,.035,.01)*power*f+vec3(.75,.24,.062)*exp(-dot(d,d)/5.5)*(.35+.88*power);
            c=mix(c,c*vec3(.22,.28,.3),shut*min(1.0,1.8*f));
        } else if(actor_id<=4) {
            bool iron=actor_id==3;
            float heat=.33+.22*wave(t,4.0,.27)+.6*beat(t,3.54,.56)+.37*beat(t,9.43,.27);
            float shut=iron ? 1.43*(beat(t,3.08,.053)+beat(t,8.58,.062)) :
                1.6*(beat(t,2.77,.063)+beat(t,7.44,.05)+beat(t,7.73,.039)+beat(t,10.33,.052));
            d.y+=d.x*(iron ? .51 : .43);
            vec2 dims=iron ? vec2(4.9,2.38) : vec2(7.7,3.54);
            float mask=ramp(1.14,.80,length(d/dims));
            vec3 lid=iron ? vec3(.46,.25,.24) : vec3(.81,.68,.67);
            lid=mix(vec3(.103,.04,.05),lid,ramp(.38,1.55,abs(d.y-1.1+.043*d.x*d.x)));
            c=mix(c,lid,min(1.0,shut)*mask);
            if(iron) {
        vec2 lamp=(p-vec2(178.,364.))/vec2(79.,66.);
            float spread=exp(-dot(lamp,lamp))*(.15+.93*beat(t,3.58,.65)+.39*beat(t,9.37,.36));
            float bevel=ramp(.015,.23,c.r)*ramp(301.,195.,p.x);
            c+=spread*(vec3(.133,.033,.005)+bevel*vec3(.349,.116,.018));
                vec2 k=(p-vec2(65.0,282.0))/vec2(69.0,57.0);
                float rad=exp(-dot(k,k));
                c+=rad*(.44+heat)*(ramp(.25,.78,c.r-c.b)*vec3(.48,.325,.061)+vec3(.16,.049,.004));
                float glow=rad*(.28+heat*.32)*ramp(0.0,15.0,p.x);
                c=mix(vec3(1.0,.29,.05),c,a/max(.001,a+glow*(1.0-a)));
                a+=glow*(1.0-a);
            } else {
                vec2 k=(p-vec2(491.0,325.0))/vec2(30.0,33.0);
                c+=vec3(.157,.033,.019)*ramp(1.11,0.0,length(k))*ramp(.17,.57,c.r-c.g)*heat;
            }
        } else {
            d.y+=d.x*.48;
            vec2 k=d/vec2(12.0,4.7);
            c+=power*(vec3(.45,.014,.006)*exp(-dot(k,k))+vec3(.83,.23,.053)*exp(-dot(d,d)*.164));
            float dist=p.y+.104*p.x;
            float metal=ramp(559.0,591.0,dist)*ramp(724.0,644.0,dist)*ramp(920.0,828.0,p.x)*ramp(.3,.73,c.g);
            float sweep=cos((t-5.8)*.5235988-(p.x-427.0)*.00063);
            c+=metal*vec3(.33,.29,.26)*pow(max(0.0,sweep),76.0);
        }
        COLOR=vec4(c,a)*tint;
    }
}
