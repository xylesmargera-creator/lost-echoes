// Mesh poses in the drawing units of the approved Golden Sanctuary study.
// A shared shader moves the original textures. Only the local clock changes per tick.
shader_type canvas_item;
render_mode unshaded;
uniform int actor_id;
uniform float seconds;
uniform vec2 design_size;
varying vec4 tint;
varying float shading;
varying vec4 vents;
varying vec2 cage;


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

float edge_0(float y) {
    if(y<650.0) return mix(490.0,500.0,clamp((y-0.0)/650.0,0.0,1.0));
    if(y<852.0) return mix(500.0,555.0,clamp((y-650.0)/202.0,0.0,1.0));
    return 555.0;
}

float edge_1(float y) {
    if(y<134.0) return mix(311.0,282.0,clamp((y-0.0)/134.0,0.0,1.0));
    if(y<221.0) return mix(282.0,211.0,clamp((y-134.0)/87.0,0.0,1.0));
    if(y<315.0) return mix(211.0,179.0,clamp((y-221.0)/94.0,0.0,1.0));
    if(y<473.0) return mix(179.0,126.0,clamp((y-315.0)/158.0,0.0,1.0));
    if(y<576.0) return mix(126.0,93.0,clamp((y-473.0)/103.0,0.0,1.0));
    return 93.0;
}

float edge_2(float y) {
    if(y<134.0) return mix(214.0,204.0,clamp((y-0.0)/134.0,0.0,1.0));
    if(y<221.0) return mix(204.0,137.0,clamp((y-134.0)/87.0,0.0,1.0));
    if(y<315.0) return mix(137.0,102.0,clamp((y-221.0)/94.0,0.0,1.0));
    if(y<473.0) return mix(102.0,58.0,clamp((y-315.0)/158.0,0.0,1.0));
    if(y<576.0) return mix(58.0,44.0,clamp((y-473.0)/103.0,0.0,1.0));
    return 44.0;
}

float edge_3(float y) {
    if(y<134.0) return mix(390.0,407.0,clamp((y-0.0)/134.0,0.0,1.0));
    if(y<247.0) return mix(407.0,489.0,clamp((y-134.0)/113.0,0.0,1.0));
    if(y<400.0) return mix(489.0,604.0,clamp((y-247.0)/153.0,0.0,1.0));
    return 604.0;
}

float edge_4(float y) {
    if(y<134.0) return mix(475.0,469.0,clamp((y-0.0)/134.0,0.0,1.0));
    if(y<247.0) return mix(469.0,552.0,clamp((y-134.0)/113.0,0.0,1.0));
    if(y<400.0) return mix(552.0,671.0,clamp((y-247.0)/153.0,0.0,1.0));
    return 671.0;
}

float edge_5(float y) {
    if(y<405.0) return mix(397.0,418.0,clamp((y-310.0)/95.0,0.0,1.0));
    if(y<530.0) return mix(418.0,454.0,clamp((y-405.0)/125.0,0.0,1.0));
    if(y<632.0) return mix(454.0,490.0,clamp((y-530.0)/102.0,0.0,1.0));
    if(y<687.0) return mix(490.0,521.0,clamp((y-632.0)/55.0,0.0,1.0));
    if(y<795.0) return mix(521.0,580.0,clamp((y-687.0)/108.0,0.0,1.0));
    return 580.0;
}

float edge_6(float y) {
    if(y<177.0) return mix(311.0,294.0,clamp((y-0.0)/177.0,0.0,1.0));
    if(y<277.0) return mix(294.0,180.0,clamp((y-177.0)/100.0,0.0,1.0));
    if(y<420.0) return mix(180.0,163.0,clamp((y-277.0)/143.0,0.0,1.0));
    if(y<567.0) return mix(163.0,185.0,clamp((y-420.0)/147.0,0.0,1.0));
    if(y<704.0) return mix(185.0,144.0,clamp((y-567.0)/137.0,0.0,1.0));
    return 144.0;
}

float edge_7(float y) {
    if(y<177.0) return mix(230.0,198.0,clamp((y-0.0)/177.0,0.0,1.0));
    if(y<277.0) return mix(198.0,89.0,clamp((y-177.0)/100.0,0.0,1.0));
    if(y<420.0) return mix(89.0,36.0,clamp((y-277.0)/143.0,0.0,1.0));
    if(y<567.0) return mix(36.0,57.0,clamp((y-420.0)/147.0,0.0,1.0));
    if(y<704.0) return mix(57.0,21.0,clamp((y-567.0)/137.0,0.0,1.0));
    return 21.0;
}

float edge_8(float y) {
    if(y<198.0) return mix(358.0,395.0,clamp((y-0.0)/198.0,0.0,1.0));
    if(y<297.0) return mix(395.0,424.0,clamp((y-198.0)/99.0,0.0,1.0));
    if(y<371.0) return mix(424.0,454.0,clamp((y-297.0)/74.0,0.0,1.0));
    if(y<567.0) return mix(454.0,530.0,clamp((y-371.0)/196.0,0.0,1.0));
    if(y<631.0) return mix(530.0,577.0,clamp((y-567.0)/64.0,0.0,1.0));
    return 577.0;
}

float edge_9(float y) {
    if(y<198.0) return mix(451.0,489.0,clamp((y-0.0)/198.0,0.0,1.0));
    if(y<297.0) return mix(489.0,519.0,clamp((y-198.0)/99.0,0.0,1.0));
    if(y<371.0) return mix(519.0,571.0,clamp((y-297.0)/74.0,0.0,1.0));
    if(y<567.0) return mix(571.0,678.0,clamp((y-371.0)/196.0,0.0,1.0));
    if(y<631.0) return mix(678.0,715.0,clamp((y-567.0)/64.0,0.0,1.0));
    return 715.0;
}

vec3 pose_devotee(vec2 rest,float t,float zone) {
    vec2 p=rest;
    float x=rest.x, y=rest.y;
    float torso=ramp(875.0, 320.0, y);
    float head=ramp(234.0, 161.0, y)*box(256.0, 316.0, 441.0, 516.0, x);
    float chest=box(173.0, 294.0, 416.0, 524.0, x)*ramp(424.0, 274.0, y);
    float tassel_l=box(199.0, 259.0, 294.0, 337.0, x)*box(440.0, 530.0, 613.0, 680.0, y);
    float tassel_r=box(353.0, 377.0, 405.0, 437.0, x)*box(429.0, 528.0, 609.0, 688.0, y);
    float tabard=box(255.0, 305.0, 437.0, 468.0, x)*box(479.0, 714.0, 915.0, 938.0, y);
    float edgeL=ramp(293.0, 210.0, x)*box(467.0, 719.0, 789.0, 865.0, y);
    float edgeR=ramp(516.0, 618.0, x)*ramp(505.0, 774.0, y);
    float sleeve=ramp(523.0, 639.0, x)*box(183.0, 312.0, 440.0, 515.0, y);
    float staff=max(max(max(ramp(102.0, 26.0, abs(y - 0.656*x - 206.0)),ramp(259.0, 174.0, x)*ramp(440.0, 341.0, y)),ramp(111.0, 58.0, length(vec2(x - 235.0,y - 371.0)))),ramp(112.0, 60.0, length(vec2(x - 554.0,y - 558.0))));

    float b=wave(t, 3.0, 0.43) + 0.13*wave(t, 6.0, 0.47);
    float lean=wave(t, 2.0, 0.81);
    float bow=beat(t, 4.14, 0.65) + 0.39*beat(t, 9.85, 0.49);
    float raise_=beat(t, 3.54, 0.72) - 0.32*beat(t, 5.08, 0.46);
    float dx=5.6*lean - 6.0*bow;
    float dy=-9.0*b + 4.0*bow;
    pivot_at(p,tassel_l,287.0,429.0,2.7*wave(t, 5.0, 1.1));
    pivot_at(p,tassel_r,382.0,430.0,2.8*wave(t, 5.0, 1.24));
    shift_by(p,tabard,9.0*wave(t, 3.0, 1.43) + 4.0*wave(t, 5.0, 0.9),-3.8*wave(t, 3.0, 0.87));
    shift_by(p,edgeL,9.0*wave(t, 3.0, 0.94),6.0*wave(t, 3.0, 0.58));
    shift_by(p,edgeR,12.0*wave(t, 3.0, 1.1),8.0*wave(t, 3.0, 1.6));
    pivot_at(p,sleeve,562.0,254.0,3.4*wave(t, 4.0, 1.4) - 3.0*raise_);
    pivot_at(p,head,391.0,166.0,-2.1*wave(t, 3.0, 0.8) - 9.8*bow + 2.6*raise_);
    shift_by(p,head,-3.3*bow,5.6*bow);
    shift_by(p,torso,dx,dy);
    solid(p,rest,staff,424.0,484.0,1.67*wave(t, 3.0, 0.69) + 3.6*raise_ - 0.8*lean,dx - 3.0*b,dy*0.74 - 12.0*raise_);
    float tone=chest*(0.046*b + 0.12*bow) + staff*0.044*raise_;
    return vec3(p,tone);
}

vec3 pose_priest(vec2 rest,float t,float zone) {
    vec2 p=rest;
    float x=rest.x, y=rest.y;
    float torso=ramp(882.0, 330.0, y);
    float hood=box(252.0, 314.0, 477.0, 553.0, x)*ramp(216.0, 143.0, y);
    float wrist=ramp(273.0, 159.0, x)*ramp(332.0, 202.0, y);
    float grip=ramp(107.0, 58.0, length(vec2(x - 421.0,y - 369.0)));
    float loop=box(146.0, 204.0, 367.0, 421.0, x)*box(273.0, 368.0, 405.0, 454.0, y);
    float sash=box(273.0, 318.0, 398.0, 436.0, x)*box(464.0, 705.0, 909.0, 947.0, y);
    float tassel_l=ramp(274.0, 209.0, x)*box(475.0, 714.0, 791.0, 886.0, y);
    float tail=ramp(edge_0(y), 626.0, x)*ramp(321.0, 633.0, y);
    float clasp=box(288.0, 307.0, 444.0, 493.0, x)*box(150.0, 217.0, 275.0, 342.0, y);
    float swing=zone*ramp(200.0, 242.0, y);
    float sleeve_arm=max(wrist, swing);

    float b=wave(t, 3.0, -0.48) + 0.18*wave(t, 6.0, -0.27);
    float ritual=beat(t, 7.32, 0.82) + 0.46*beat(t, 1.89, 0.57);
    float sw=wave(t, 2.0, 1.4);
    float dx=5.0*sw - 6.0*ritual;
    float dy=-8.0*b - 6.0*ritual;
    float reach=dx - 6.0*wave(t, 4.0, 0.85) - 6.0*ritual;
    float up=dy - 6.0*wave(t, 4.0, 1.16) - 17.0*ritual;
    float a=4.36*wave(t, 5.0, 0.55) + 1.62*wave(t, 4.0, 1.2) + 2.5*beat(t, 7.68, 0.37) - 1.9*beat(t, 8.59, 0.41);
    shift_by(p,sash,11.0*wave(t, 3.0, 0.91),-4.1*wave(t, 3.0, 0.43));
    shift_by(p,tassel_l,-9.0*wave(t, 3.0, 1.39),6.0*wave(t, 4.0, 0.76));
    shift_by(p,tail,12.5*wave(t, 3.0, 0.62) + 4.0*wave(t, 6.0, 1.0),-10.0*wave(t, 3.0, 0.9));
    pivot_at(p,hood,386.0,164.0,1.77*wave(t, 3.0, 0.23) - 7.7*beat(t, 7.92, 0.74) + 2.6*ritual);
    shift_by(p,torso,dx,dy);
    shift_by(p,loop,-4.0*wave(t, 5.0, 0.72),6.2*wave(t, 4.0, 1.14) - 6.5*ritual);
    shift_by(p,grip,4.7*wave(t, 4.0, 0.51),5.0*wave(t, 3.0, 0.4) - 8.0*ritual);
    solid(p,rest,sleeve_arm,132.0,178.0,a,reach,up);
    // Swing around the moving suspension point. The same pose also locates the smoke.
    float decay=-3.85*beat(t,8.53,.32)+2.74*beat(t,9.37,.35)-1.52*beat(t,10.17,.36)+.72*beat(t,10.94,.27);
    float follow=2.65*beat(t,2.73,.34)-1.85*beat(t,3.54,.36);
    pivot_at(p,swing,132.+reach,178.+up,(decay-a)*ramp(7.7,8.51,t)*ramp(11.9,10.68,t)+follow);
    float tone=0.052*b*clasp + (0.06*wave(t, 5.0, 1.41) + 0.095*ritual)*swing;
    return vec3(p,tone);
}

vec3 pose_guardian(vec2 rest,float t,float zone) {
    vec2 p=rest;
    float x=rest.x, y=rest.y;
    float torso=ramp(848.0, 305.0, y);
    float helm=ramp(222.0, 143.0, y)*box(221.0, 266.0, 386.0, 443.0, x);
    float wingL=ramp(edge_1(y), edge_2(y), x)*ramp(646.0, 545.0, y);
    float wingR=ramp(edge_3(y), edge_4(y), x);
    float tipL=wingL*ramp(102.0, 482.0, y);
    float tipR=wingR*ramp(92.0, 443.0, y);
    float skirt=box(225.0, 273.0, 332.0, 390.0, x)*box(392.0, 516.0, 607.0, 720.0, y);
    float sword=max(ramp(233.0 - 0.46*(y - 500.0), 177.0 - 0.46*(y - 500.0), x)*ramp(333.0, 455.0, y), ramp(113.0, 64.0, length(vec2(x - 150.0,y - 495.0))));
    float edge=edge_5(y);
    float shield=ramp(edge - 59.0, edge + 1.0, x)*ramp(448.0 - 0.429*x, 510.0 - 0.429*x, y)*ramp(865.0, 774.0, y);
    float heart=ramp(148.0, 41.0, length(vec2(x - 278.0,y - 259.0)));

    float b=wave(t, 3.0, 0.81) + 0.12*wave(t, 6.0, 0.84);
    float brace=beat(t, 5.64, 0.61) + 0.36*beat(t, 9.68, 0.58);
    float ease=beat(t, 6.85, 0.42);
    float fold=wave(t, 2.0, 0.42) - 0.87*brace;
    float dx=4.5*wave(t, 2.0, 1.67) - 8.0*brace;
    float dy=-9.0*b + 6.0*brace;
    pivot_at(p,wingL,256.0,272.0,-3.3*fold - 2.0*wave(t, 3.0, 0.31));
    pivot_at(p,wingR,432.0,263.0,3.6*fold + 1.6*wave(t, 3.0, 0.36));
    shift_by(p,tipL,-13.0*wave(t, 2.0, 1.15) - 10.0*brace,9.0*wave(t, 3.0, 0.53) - 7.2*brace);
    shift_by(p,tipR,15.0*wave(t, 2.0, 1.27) + 8.0*brace,7.0*wave(t, 3.0, 0.76) - 6.0*brace);
    pivot_at(p,helm,320.0,154.0,-2.7*wave(t, 3.0, 1.23) - 5.8*brace + 2.2*ease);
    shift_by(p,skirt,7.1*wave(t, 3.0, 1.48),-4.0*b);
    shift_by(p,torso,dx,dy);
    solid(p,rest,sword,154.0,483.0,2.4*wave(t, 3.0, 1.19) + 4.0*brace - 2.2*ease,dx - 1.6*b,0.76*dy - 6.1*brace);
    solid(p,rest,shield,530.0,423.0,1.2*wave(t, 3.0, 0.38) + 1.88*brace,dx - 8.5*brace,0.86*dy - 19.0*brace + 5.0*ease);
    float tone=(0.07*b + 0.12*brace)*heart + (0.068*brace + 0.02*b)*shield;
    return vec3(p,tone);
}

vec3 pose_cantor(vec2 rest,float t,float zone) {
    vec2 p=rest;
    float x=rest.x, y=rest.y;
    float hood=ramp(259.0, 138.0, y)*box(214.0, 265.0, 366.0, 423.0, x);
    float wingL=ramp(edge_6(y), edge_7(y), x);
    float wingR=ramp(edge_8(y), edge_9(y), x);
    float grip=ramp(211.0, 111.0, x)*box(108.0, 167.0, 251.0, 349.0, y);
    float cuff=box(67.0, 109.0, 142.0, 193.0, x)*box(244.0, 315.0, 409.0, 493.0, y);
    float bells=ramp(142.0, 73.0, length(vec2(x - 382.0,y - 443.0)));
    float smallL=box(284.0, 312.0, 358.0, 380.0, x)*box(387.0, 439.0, 486.0, 521.0, y);
    float smallR=box(358.0, 391.0, 421.0, 458.0, x)*box(417.0, 465.0, 518.0, 568.0, y);
    float robe=ramp(371.0, 873.0, y);
    float stoleL=ramp(239.0, 149.0, x)*ramp(487.0, 784.0, y);
    float stoleR=ramp(443.0, 558.0, x)*ramp(406.0, 806.0, y);
    float toe=box(304.0, 361.0, 413.0, 455.0, x)*ramp(720.0, 981.0, y);
    float halo=ramp(98.0, 66.0, y);
    float bell=zone*ramp(223.0, 249.0, y)*ramp(351.0, 332.0, y);
    wingL*=(1.0 - bell)*(1.0 - grip);
    float featherL=zone*(x < 255.0 ? 1.0 : 0.0)*(y > 500.0 ? 1.0 : 0.0);
    float featherR=zone*(x > 460.0 ? 1.0 : 0.0)*(y > 390.0 ? 1.0 : 0.0);
    float a=ramp(532.0, 650.0, y);
    float b=ramp(410.0, 549.0, y);
    wingL=wingL*(1.0 - a) + featherL*a;
    wingR=wingR*(1.0 - b) + featherR*b;
    stoleL*=1.0 - wingL;
    stoleR*=1.0 - wingR;
    float sleeve_arm=max(grip, bell);

    b=wave(t, 3.0, 0.54) + 0.13*wave(t, 6.0, 0.22);
    float ring=beat(t, 3.98, 0.45) + 0.77*beat(t, 8.52, 0.41);
    float settle_ring=beat(t, 4.7, 0.32) + 0.76*beat(t, 9.24, 0.32);
    float lift=6.7*ring + 25.0*b;
    pivot_at(p,wingL,214.0,254.0,-4.25*wave(t, 3.0, 0.04) + 1.4*wave(t, 6.0, 0.25) - 3.0*ring);
    pivot_at(p,wingR,438.0,228.0,5.25*wave(t, 3.0, 0.18) - 1.4*wave(t, 6.0, 0.36) + 3.6*ring);
    shift_by(p,wingL,6.0*wave(t, 3.0, 0.29),7.0*wave(t, 3.0, 0.08));
    shift_by(p,wingR,9.0*wave(t, 3.0, 0.37),8.0*wave(t, 3.0, 0.25));
    pivot_at(p,cuff,134.0,251.0,2.4*wave(t, 4.0, 1.12) + 2.0*settle_ring);
    solid(p,rest,sleeve_arm,96.0,197.0,-4.2*wave(t, 4.0, 0.78) + 12.0*ring - 7.0*settle_ring,5.1*wave(t, 4.0, 0.31) - 6.0*ring,-5.0*wave(t, 4.0, 0.65) - 18.0*ring + 7.0*settle_ring);
    pivot_at(p,bell,87.0,211.0,4.2*wave(t, 6.0, 0.84) + 9.0*beat(t, 4.27, 0.23) - 9.0*beat(t, 4.8, 0.26) + 7.0*beat(t, 8.81, 0.23) - 6.8*beat(t, 9.34, 0.26));
    pivot_at(p,smallL,372.0,403.0,4.2*wave(t, 5.0, 0.34) + 2.0*settle_ring);
    pivot_at(p,smallR,378.0,408.0,4.0*wave(t, 5.0, 0.58) - 2.0*ring);
    float left=beat(t,4.94,.18)-.63*beat(t,5.34,.19)+.77*beat(t,9.49,.18)-.48*beat(t,9.89,.19);
    float right=beat(t,5.16,.19)-.65*beat(t,5.62,.21)+.76*beat(t,9.71,.19)-.48*beat(t,10.17,.21);
    pivot_at(p,smallL,372.,403.,9.5*left);
    pivot_at(p,smallR,378.,408.,8.4*right);
    shift_by(p,bells,-6.5*wave(t, 3.0, 1.07),4.6*wave(t, 4.0, 0.49) - 8.0*settle_ring);
    pivot_at(p,hood,321.0,183.0,2.1*wave(t, 3.0, 0.92) - 5.9*ring);
    shift_by(p,halo,0.0,3.2*wave(t, 3.0, 0.26));
    shift_by(p,robe,15.0*wave(t, 2.0, 0.75) + 6.0*wave(t, 3.0, 0.98),5.0*wave(t, 3.0, 0.33));
    shift_by(p,stoleL,22.0*wave(t, 3.0, 1.31),10.0*wave(t, 4.0, 0.74));
    shift_by(p,stoleR,24.0*wave(t, 3.0, 1.54),10.0*wave(t, 2.0, 0.99));
    shift_by(p,toe,-12.0*wave(t, 2.0, 1.43),-4.9*wave(t, 3.0, 1.4));
    pivot_at(p,1.0,317.0,367.0,1.25*wave(t, 2.0, 1.14) - 1.15*ring);
    shift_by(p,1.0,10.0*wave(t, 2.0, 0.7),-lift);
    float tone=0.028*b + 0.086*halo*ring + 0.15*settle_ring*bells;
    return vec3(p,tone);
}

vec3 pose_champion(vec2 rest,float t,float zone) {
    vec2 p=rest;
    float x=rest.x, y=rest.y;
    float torso=ramp(754.0, 273.0, y);
    float helm=ramp(211.0, 127.0, y)*box(538.0, 627.0, 744.0, 816.0, x);
    float pauldron=ramp(148.0, 68.0, length(vec2(x - 803.0,y - 209.0)));
    float fist=ramp(119.0, 49.0, length(vec2(x - 815.0,y - 471.0)));
    float sword=max(ramp(579.0 - 0.32*(y - 500.0), 526.0 - 0.32*(y - 500.0), x)*ramp(309.0, 407.0, y), ramp(96.0, 48.0, length(vec2(x - 521.0,y - 471.0))));
    float tabard=box(559.0, 596.0, 674.0, 709.0, x)*box(388.0, 596.0, 747.0, 796.0, y);
    float ribbon=box(847.0, 888.0, 944.0, 979.0, x)*ramp(493.0, 753.0, y);
    float cape=ramp(860.0, 1260.0, x)*ramp(192.0, 339.0, y);
    float tip=box(1183.0, 1310.0, 1350.0, 1380.0, x)*ramp(417.0, 558.0, y);
    float lag=(x - 826.0)*0.0069 + 0.003*(y - 430.0);
    float sun=ramp(158.0, 51.0, length(vec2(x - 630.0,y - 247.0)));
    float pennant=zone*ramp(914.0, 1027.0, x);
    float mantle=1.0 - pennant;

    float b=wave(t, 2.0, 0.46) + 0.16*wave(t, 4.0, 0.7);
    float ready=beat(t, 7.17, 0.71);
    float settle=beat(t, 8.49, 0.47);
    float lean=wave(t, 1.0, 0.32);
    float dx=-7.0*lean - 8.3*ready;
    float dy=-9.5*b - 6.0*ready;
    float phase=t*2.0*3.14159265359/12.0;
    float u=3.0*phase - lag;
    float v=2.0*phase - 0.82*lag;
    float flutter=sin(5.0*phase - 1.42*lag);
    shift_by(p,cape,pennant*(11.0*cos(u) + 5.0*flutter) + mantle*(10.0*cos(v) + 6.7*cos(u)),pennant*(30.0*sin(u) + 9.0*flutter - 16.0*ready) + mantle*(26.0*sin(v) + 9.0*sin(u) - 10.0*ready));
    shift_by(p,tip,10.0*wave(t, 4.0, 1.46),8.0*wave(t, 5.0, 1.2));
    shift_by(p,ribbon,11.0*wave(t, 3.0, 1.21),6.2*wave(t, 3.0, 0.9));
    shift_by(p,tabard,7.9*wave(t, 3.0, 1.14),-3.1*wave(t, 2.0, 0.92));
    pivot_at(p,helm,686.0,152.0,2.16*wave(t, 2.0, 1.13) - 6.0*beat(t, 6.54, 0.48) + 4.1*ready - 1.8*settle);
    shift_by(p,pauldron,3.9*b + 4.0*ready,-3.3*b - 4.0*ready);
    pivot_at(p,pauldron,749.0,228.0,-2.36*b - 2.0*ready);
    shift_by(p,torso,dx,dy);
    shift_by(p,fist,5.0*wave(t, 2.0, 1.1) + 6.0*ready,-4.0*wave(t, 2.0, 0.92) - 13.0*ready + 5.0*settle);
    solid(p,rest,sword,521.0,471.0,1.4*wave(t, 2.0, 0.92) + 4.9*ready - 1.01*settle + 0.36*lean,dx,0.83*dy - 7.0*ready);
    float plate=box(538.,599.,710.,786.,x)*box(110.,185.,320.,388.,y);
    solid(p,rest,plate,649.,338.,1.85*b+3.65*ready-1.75*settle,dx-3.1*ready,dy-5.3*ready+3.8*settle);
    float tone=sun*(0.06*b + 0.126*ready) + 0.045*sword*ready + 0.045*cape*cos(u);
    return vec3(p,tone);
}


void vertex() {
    tint=COLOR;
    vents=vec4(0.0);
    cage=vec2(0.0);
    shading=0.0;
    // The censer has a separate quad for its two thin trails behind the body.
    if (UV.y>1.5) {
        vents=vec4(pose_priest(vec2(59.0,396.0),seconds,1.0).xy,
                   pose_priest(vec2(147.0,395.0),seconds,1.0).xy);
        cage=pose_priest(vec2(100.0,460.0),seconds,1.0).xy;
    } else {
        float zone=step(1.5,UV.x);
        UV.x-=2.0*zone;
        vec3 pose;
        if(actor_id==0) pose=pose_devotee(VERTEX,seconds,zone);
        else if(actor_id==1) pose=pose_priest(VERTEX,seconds,zone);
        else if(actor_id==2) pose=pose_guardian(VERTEX,seconds,zone);
        else if(actor_id==3) pose=pose_cantor(VERTEX,seconds,zone);
        else pose=pose_champion(VERTEX,seconds,zone);
        VERTEX=pose.xy;
        shading=pose.z;
    }
}

float incense(vec2 d,float t,float s) {
    float h=-d.y;
    if (h<0. || h>224. || abs(d.x)>140.) return 0.;
    float drift=t*4.-h*.046+s;
    float x=d.x+h*(.218+.165*sin(drift*.5))-(3.+h*.092)*sin(drift);
    float w=(3.+.101*h)*(1.+.27*cos(2.*drift));
    float thin=exp(-x*x/(w*w));
    float wide=exp(-x*x/(w*w*9.));
    float flow=.55+.45*sin(drift-1.6+sin(t*3.-h*.061));
    return (thin*.35+wide*.21)*(.48+.62*flow)*smoothstep(0.,15.,h)*(1.-smoothstep(37.,207.,h));
}

float pulse(float t,float w) {
    float x=(mod(seconds-t+6.,12.)-6.)/w;
    return exp(-.5*x*x);
}
float glow(vec2 p,vec2 span){
    vec2 k=p/span;
    return exp(-dot(k,k));
}
float jewel(vec2 p,float width){
    return .69*glow(p,vec2(width))+.49*glow(p,vec2(width*.36));
}

void fragment() {
    float phase=seconds*TAU/12.0;
    if (UV.y>1.5) {
        vec2 point=(UV-vec2(0.0,2.0))*design_size;
        float smoke=incense((point-vents.xy)*.742,phase,1.0)+incense((point-vents.zw)*.742,phase+.87,2.0);
        float heat=(.21+.046*sin(phase*5.0))*glow(point-cage,vec2(120.0,137.0));
        COLOR=vec4(vec3(1.0,.83,.44)+vec3(.16,.11,.08)*smoke,heat+smoke*.91)*tint;
    } else {
        vec4 raw=texture(TEXTURE,UV);
        if(raw.a<.022) discard;
        vec2 p=UV*design_size;
        vec3 c=raw.rgb*(1.0+shading);
        float radiance=0.;
        float gold=smoothstep(.03,.35,c.r-c.b)*smoothstep(.42,.91,c.r);
        if(actor_id==0){
            float lift=pulse(3.84,.56)+.6*pulse(9.84,.49);
            radiance=jewel(p-vec2(347,273),58.)*(.06+.19*lift+.04*sin(phase*3.));
            radiance+=jewel(p-vec2(98,227),74.)*(.025+.26*lift);
            radiance+=jewel(p-vec2(346,105),32.)*(.14+.41*lift);
        }else if(actor_id==1){
            float heat=.27+.063*sin(phase*5.)+.035*sin(phase*11.)+.23*pulse(7.43,.75);
            radiance=heat*jewel(p-vec2(101.,460.),67.)+.7*heat*jewel(p-vec2(359,253),40.);
        }else if(actor_id==2){
            float brace=pulse(5.77,.57)+.47*pulse(9.77,.57);
            radiance=(.117+.081*sin(phase*3.)+.32*brace)*jewel(p-vec2(560,440),69.);
            radiance+=jewel(p-vec2(279,262),47.)*(.073+.18*brace);
            radiance+=jewel(p-vec2(294,117),25.)*(.06+.24*brace);
        }else if(actor_id==3){
            float bell=pulse(4.29,.36)+.81*pulse(8.83,.41);
            float chime=pulse(4.81,.33)+.67*pulse(9.37,.37);
            radiance=jewel(p-vec2(318,48),67.)*(.18+.1*sin(phase*3.)+.32*bell);
            radiance+=.38*bell*jewel(p-vec2(51,263),35.);
            radiance+=.32*chime*(jewel(p-vec2(341,472),36.)+jewel(p-vec2(400,484),36.));
        }else{
            float ready=pulse(7.18,.79);
            radiance=(.13+.081*sin(phase*2.)+.26*ready)*jewel(p-vec2(639,245),63.);
            radiance+=jewel(p-vec2(663,115),51.)*(.025+.157*pulse(7.05,.47));
            radiance+=jewel(p-vec2(422,550),77.)*(.089+.044*sin(phase*2.-.72)+.32*ready);
            vec2 d=p-vec2(36,810);
            float line=dot(d,vec2(.55,.835));
            float slant=d.x+.42*(d.y+(.66*d.x));
            radiance+=.38*pulse(7.35,.61)*glow(vec2(slant-246.+(seconds-7.35)*474.,line),vec2(31.,52.))*step(p.x,500.);
        }
        c+=vec3(1.,.817,.413)*radiance*(.42+.58*gold+.12*c.r);
        COLOR=vec4(c,raw.a>.967 ? 1.0 : raw.a)*tint;
    }
}
