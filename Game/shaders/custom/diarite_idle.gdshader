// Mesh poses in the drawing units of the approved Diarite Mines study.
// A shared shader moves the original textures. Only the local clock changes per tick.
shader_type canvas_item;
render_mode unshaded;
uniform int actor_id;
uniform float seconds;
uniform vec2 design_size;
varying vec4 tint;
varying float shading;
varying float lining;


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

float cart_push(float t) {
    return beat(t,3.47,.56)+.83*beat(t,8.18,.74)-.34*beat(t,4.23,.38);
}
float cart_handle(float t) {
    return -1.16*wave(t,4.0,.37)-3.4*cart_push(t);
}

vec3 pose_miner(vec2 rest,float t,float zone) {
    vec2 p=rest;
    float x=rest.x, y=rest.y;
    float chest=ramp(659.0, 289.0, y)*ramp(656.0, 531.0, x);
    float face=ramp(387.0, 290.0, y)*ramp(432.0, 329.0, x);
    float ear=box(291.0, 336.0, 429.0, 465.0, x)*ramp(243.0, 182.0, y);
    float far=ramp(150.0, 115.0, y)*box(219.0, 251.0, 312.0, 346.0, x);
    float nose=ramp(229.0, 161.0, x)*box(223.0, 276.0, 302.0, 334.0, y);
    float mouth=ramp(265.0, 219.0, x)*ramp(0.0, 23.0, y + 0.47*x - 368.0)*ramp(366.0, 326.0, y);
    float pack=ramp(441.0, 523.0, x)*box(162.0, 244.0, 332.0, 383.0, y);
    float knee=box(294.0, 342.0, 385.0, 470.0, x)*box(435.0, 545.0, 586.0, 658.0, y);
    float tool=max(max(max(ramp(259.0, 220.0, x)*ramp(290.0, 341.0, y),ramp(68.0, 23.0, abs(y - 0.415*x - 375.0))*ramp(508.0, 462.0, x)),ramp(95.0, 48.0, length(vec2(x - 269.0,y - 489.0)))),ramp(88.0, 39.0, length(vec2(x - 390.0,y - 538.0))));
    float wrap=box(415.0, 438.0, 455.0, 485.0, x)*box(537.0, 575.0, 604.0, 626.0, y);
    float tail=zone*ramp(448.0, 541.0, y);
    float end=tail*ramp(554.0, 698.0, y);

    float b=wave(t, 4.0, 0.28) + 0.18*wave(t, 8.0, 0.49);
    float check=beat(t, 3.8, 0.53) + 0.61*beat(t, 8.48, 0.35);
    float grunt=beat(t, 5.83, 0.32) + 0.33*beat(t, 10.45, 0.42);
    float twitch=beat(t, 3.18, 0.098) + 0.48*beat(t, 3.5, 0.086) + 0.87*beat(t, 8.11, 0.127);
    float reach=beat(t, 4.23, 0.63) + 0.5*beat(t, 9.85, 0.54);
    float dx=5.1*wave(t, 2.0, 0.61) - 9.0*check;
    float dy=-9.2*b + 6.0*grunt - 4.1*check;
    pivot_at(p,far,273.0,131.0,-4.8*wave(t, 5.0, 0.44) - 10.0*twitch);
    pivot_at(p,ear,331.0,212.0,3.3*wave(t, 4.0, 0.73) + 15.0*twitch - 6.0*check);
    shift_by(p,nose,-2.0*wave(t, 7.0, 0.4),1.9*wave(t, 8.0, 0.6) + 1.4*grunt);
    pivot_at(p,mouth,271.0,251.0,-2.4*grunt - 1.1*b);
    pivot_at(p,face,330.0,285.0,1.93*wave(t, 4.0, 0.56) + 5.7*check - 3.1*grunt);
    shift_by(p,face,-3.0*check,3.0*grunt);
    shift_by(p,pack,3.8*wave(t, 4.0, 0.73),4.6*wave(t, 4.0, 0.5));
    shift_by(p,knee,-4.6*b,2.4*b);
    shift_by(p,chest,dx,dy);
    solid(p,rest,tool,341.0,517.0,2.7*wave(t, 4.0, 0.46) + 6.3*reach - 2.7*grunt,dx*0.81 - 2.4*b,0.75*dy - 12.0*reach + 5.6*grunt);
    pivot_at(p,wrap,440.0,558.0,4.5*wave(t, 5.0, 0.98) + 10.0*beat(t, 4.87, 0.55));
    pivot_at(p,tail,600.0,446.0,5.1*wave(t, 3.0, 0.49) + 2.4*wave(t, 5.0, 0.81));
    pivot_at(p,end,764.0,586.0,11.0*wave(t, 3.0, 1.1) + 10.0*beat(t, 4.3, 0.32) - 8.0*grunt);
    float tone=0.028*b*chest + 0.057*reach*tool;
    return vec3(p,tone);
}

vec3 pose_keeper(vec2 rest,float t,float zone) {
    vec2 p=rest;
    float x=rest.x, y=rest.y;
    float torso=ramp(668.0, 267.0, y)*ramp(654.0, 537.0, x);
    float face=ramp(383.0, 251.0, y)*box(111.0, 160.0, 358.0, 446.0, x);
    float ear=ramp(271.0, 371.0, x)*ramp(297.0, 204.0, y);
    float far=box(190.0, 246.0, 325.0, 363.0, x)*ramp(249.0, 183.0, y);
    float jaw=box(158.0, 194.0, 249.0, 293.0, x)*box(278.0, 302.0, 333.0, 350.0, y);
    float staff=max(max(ramp(80.0, 42.0, abs(x - 0.249*y - 67.0))*ramp(713.0, 590.0, y),ramp(203.0, 158.0, x)*ramp(276.0, 199.0, y)),ramp(80.0, 45.0, length(vec2(x - 162.0,y - 391.0))));
    float sleeve=box(135.0, 194.0, 264.0, 319.0, x)*box(285.0, 377.0, 492.0, 533.0, y);
    float claw=box(258.0, 389.0, 458.0, 538.0, x)*box(216.0, 299.0, 374.0, 452.0, y);
    float gem=box(278.0, 326.0, 363.0, 394.0, x)*box(294.0, 341.0, 404.0, 439.0, y);
    claw=claw*(1.0 - gem) + 0.63*gem;
    float fingers=box(365.0, 384.0, 408.0, 454.0, x)*box(254.0, 301.0, 376.0, 392.0, y);
    float amulet=ramp(73.0, 32.0, length(vec2(x - 349.0,y - 376.0)));
    float cowl=box(462.0, 515.0, 579.0, 619.0, x)*box(304.0, 436.0, 512.0, 584.0, y);
    float skirt=box(354.0, 447.0, 517.0, 610.0, x)*ramp(465.0, 680.0, y);
    float blend=ramp(351.0, 307.0, y);
    staff=staff*(1.0 - blend) + zone*blend;
    float tail=zone*ramp(393.0, 433.0, y)*max(ramp(638.0, 538.0, y), ramp(681.0, 735.0, x));
    float tip=tail*ramp(554.0, 461.0, y);

    float b=wave(t, 3.0, 0.92) + 0.14*wave(t, 6.0, 0.86);
    float power=beat(t, 6.54, 0.81) + 0.46*beat(t, 1.15, 0.54);
    float gust=beat(t, 7.36, 0.41);
    float look=beat(t, 9.53, 0.39) + 0.69*beat(t, 3.69, 0.55);
    float a=1.14*wave(t, 3.0, 1.15) - 1.79*power + 0.68*gust - 0.56;
    pivot_at(p,ear,315.0,232.0,4.0*wave(t, 4.0, 0.5) - 8.0*look + 11.0*beat(t, 6.07, 0.15));
    pivot_at(p,far,265.0,186.0,3.3*wave(t, 4.0, 0.92) + 9.0*look);
    shift_by(p,jaw,1.2*power,3.6*power + 1.3*b);
    pivot_at(p,face,305.0,276.0,2.0*wave(t, 3.0, 1.28) + 4.8*power - 4.5*look);
    shift_by(p,face,-7.0*look,-4.0*power);
    pivot_at(p,fingers,442.0,338.0,-4.0*wave(t, 5.0, 1.18) + 9.0*power - 6.0*gust);
    shift_by(p,claw,-7.0*wave(t, 3.0, 1.3) - 15.0*power,-6.0*b - 16.0*power + 8.0*gust);
    pivot_at(p,amulet,347.0,314.0,5.1*wave(t, 4.0, 1.04) + 4.0*gust);
    shift_by(p,cowl,9.0*wave(t, 3.0, 0.69) + 6.0*gust,7.3*wave(t, 4.0, 0.95));
    shift_by(p,skirt,12.0*wave(t, 3.0, 1.24) + 4.0*wave(t, 6.0, 0.76),-6.0*wave(t, 3.0, 0.87));
    shift_by(p,torso,4.8*wave(t, 2.0, 0.15) - 5.0*look,-8.6*b - 7.5*power);
    shift_by(p,sleeve,7.0*wave(t, 3.0, 1.58),6.0*wave(t, 3.0, 0.42));
    solid(p,rest,staff,240.0,716.0,a,0.0,0.0);
    pivot_at(p,tail,675.0,644.0,6.3*wave(t, 3.0, 0.09) - 3.4*power);
    pivot_at(p,tip,656.0,505.0,9.6*wave(t, 3.0, 0.76) + 7.0*wave(t, 4.0, 0.98) - 6.4*gust);
    float tone=staff*(0.038*b + 0.125*power) + amulet*0.24*power;
    return vec3(p,tone);
}

vec3 pose_burrower(vec2 rest,float t,float zone) {
    vec2 p=rest;
    float x=rest.x, y=rest.y;
    float rib=ramp(559.0, 256.0, y);
    float neck=ramp(542.0, 263.0, x)*ramp(532.0, 408.0, y);
    float head=ramp(431.0, 266.0, x)*ramp(489.0, 438.0, y);
    float brow=box(158.0, 211.0, 297.0, 355.0, x)*box(288.0, 347.0, 380.0, 415.0, y);
    float crest=box(321.0, 448.0, 601.0, 740.0, x)*ramp(267.0, 161.0, y);
    float ridge=ramp(512.0, 718.0, x)*ramp(390.0, 227.0, y);
    float plate=ramp(194.0, 86.0, length(vec2(x - 471.0,y - 353.0)));
    float wrist=ramp(172.0, 88.0, length(vec2(x - 541.0,y - 442.0)))*ramp(523.0, 435.0, y);
    float haunch=ramp(179.0, 86.0, length(vec2(x - 858.0,y - 405.0)))*ramp(548.0, 446.0, y);
    float chip=ramp(67.0, 21.0, length(vec2(x - 249.0,y - 388.0)));

    float b=wave(t, 3.0, 0.18) + 0.22*wave(t, 6.0, 0.22);
    float low=beat(t, 3.8, 0.58) + 0.43*beat(t, 9.79, 0.65);
    float listen=beat(t, 5.15, 0.88) + 0.62*beat(t, 8.31, 0.53);
    float rumble=wave(t, 13.0, 0.1)*beat(t, 4.2, 0.39);
    pivot_at(p,crest,528.0,254.0,1.9*wave(t, 3.0, 0.71) + 2.5*low - 2.2*listen);
    shift_by(p,crest,1.7*rumble,-4.5*wave(t, 3.0, 0.62));
    pivot_at(p,ridge,682.0,315.0,1.4*wave(t, 3.0, 1.04) + 1.2*listen);
    shift_by(p,plate,7.0*wave(t, 3.0, 0.33) + 5.0*low,-4.0*b - 4.0*listen);
    pivot_at(p,plate,497.0,395.0,2.4*b + 1.6*listen);
    shift_by(p,haunch,6.6*wave(t, 3.0, 1.42),-4.8*wave(t, 3.0, 0.97));
    shift_by(p,wrist,-4.0*wave(t, 3.0, 0.58) - 4.0*low,-3.0*wave(t, 3.0, 0.46));
    shift_by(p,brow,-2.8*listen,3.3*low - 1.6*b);
    pivot_at(p,head,343.0,407.0,1.85*wave(t, 3.0, 0.44) + 5.2*listen - 3.1*low);
    shift_by(p,neck,-7.2*listen + 5.4*low - 3.4*b,6.8*low - 5.3*listen + 1.3*rumble);
    shift_by(p,rib,5.5*wave(t, 2.0, 0.61) - 4.5*listen,-11.0*b + 6.6*low - 5.0*listen);
    float tone=0.054*plate*b + 0.043*ridge*wave(t, 3.0, 1.05) + 0.08*crest*listen + 0.19*chip*listen;
    return vec3(p,tone);
}

vec3 pose_driver(vec2 rest,float t,float zone) {
    vec2 p=rest;
    float x=rest.x, y=rest.y;
    float torso=ramp(659.0, 325.0, y)*ramp(675.0, 537.0, x);
    float helm=ramp(365.0, 249.0, y)*ramp(429.0, 301.0, x);
    float ear=ramp(214.0, 307.0, x)*ramp(266.0, 184.0, y);
    float near=box(167.0, 217.0, 265.0, 321.0, x)*ramp(184.0, 130.0, y);
    float snarl=box(110.0, 151.0, 216.0, 267.0, x)*box(248.0, 282.0, 308.0, 333.0, y);
    float forearm=ramp(375.0, 187.0, x)*box(301.0, 381.0, 427.0, 496.0, y);
    float grip=ramp(193.0, 107.0, x)*ramp(277.0, 353.0, y);
    float shoulder=ramp(151.0, 57.0, length(vec2(x - 379.0,y - 282.0)));
    float legs=box(266.0, 309.0, 400.0, 456.0, x)*box(445.0, 527.0, 572.0, 648.0, y);
    float tie=ramp(113.0, 44.0, length(vec2(x - 455.0,y - 482.0)));
    float tail=zone*ramp(457.0, 534.0, y);
    float end=tail*ramp(544.0, 684.0, y);

    float b=wave(t, 4.0, 0.14) + 0.13*wave(t, 8.0, 0.35);
    float n=cart_push(t);
    float glance=beat(t, 5.24, 0.42) + beat(t, 10.53, 0.39);
    pivot_at(p,ear,268.0,203.0,4.2*wave(t, 4.0, 0.65) - 8.0*glance + 13.0*beat(t, 2.64, 0.15) + 9.0*beat(t, 7.53, 0.13));
    pivot_at(p,near,229.0,147.0,4.6*wave(t, 4.0, 0.56) + 11.0*glance);
    shift_by(p,snarl,1.1*b,3.7*n - 2.3*b);
    pivot_at(p,helm,313.0,259.0,2.0*wave(t, 4.0, 0.34) - 5.8*n + 6.5*glance);
    shift_by(p,shoulder,-3.0*b - 4.0*n,-4.0*b - 4.0*n);
    shift_by(p,legs,-9.0*n + 3.1*b,3.6*n);
    shift_by(p,tie,6.0*wave(t, 4.0, 0.62) - 4.0*n,4.3*wave(t, 4.0, 0.45));
    shift_by(p,torso,-6.1*wave(t, 2.0, 0.51) - 17.0*n + 3.7*glance,-9.0*b + 10.0*n);
    shift_by(p,forearm,-3.0*b,6.0*wave(t, 4.0, 0.51) - 4.3*n);
    solid(p,rest,grip,64.0,395.0,0.0,0.0,cart_handle(t)/(0.17*1254.0/800.0));
    pivot_at(p,tail,606.0,448.0,4.9*wave(t, 3.0, 0.46) - 3.2*n);
    pivot_at(p,end,776.0,568.0,12.0*wave(t, 3.0, 1.19) + 8.7*glance - 5.0*n);
    float tone=0.068*n*shoulder;
    return vec3(p,tone);
}

vec3 pose_cart(vec2 rest,float t,float zone) {
    vec2 p=rest;
    float x=rest.x, y=rest.y;
    float carriage=ramp(371.0, 288.0, y);
    float ore=ramp(191.0, 139.0, y);
    float gripWeight=ramp(551.0, 685.0, x);

    float n=cart_push(t);
    float dy=cart_handle(t)/0.4;
    shift_by(p,carriage,0.0,dy*0.29);
    shift_by(p,gripWeight,0.0,dy*0.71);
    // One loose crystal tips after each push. The wheel and handle keep their contacts.
    float chip=box(218.,251.,295.,317.,x)*ramp(174.,116.,y);
    float jolt=beat(t,3.92,.17)+.85*beat(t,8.85,.19);
    float impact=beat(t,4.21,.105)+.83*beat(t,9.17,.12);
    float bounce=beat(t,4.44,.15)+.81*beat(t,9.41,.16);
    pivot_at(p,chip,274.,151.,7.3*jolt-4.6*impact+2.3*bounce);
    shift_by(p,chip,3.3*jolt,-11.8*jolt+2.8*impact-4.1*bounce);
    float tone=ore*(0.046*wave(t, 4.0, 1.06) + 0.09*n);
    return vec3(p,tone);
}

vec3 pose_gorger(vec2 rest,float t,float zone) {
    vec2 p=rest;
    float x=rest.x, y=rest.y;
    float chest=ramp(595.0, 291.0, y);
    float neck=ramp(542.0, 255.0, x)*ramp(595.0, 495.0, y);
    float head=ramp(433.0, 284.0, x)*ramp(565.0, 496.0, y);
    float brow=ramp(95.0, 42.0, length(vec2(x - 234.0,y - 378.0)));
    float backjaw=box(248.0, 301.0, 329.0, 399.0, x)*box(414.0, 451.0, 498.0, 541.0, y);
    float shell=box(339.0, 476.0, 620.0, 750.0, x)*ramp(398.0, 192.0, y);
    float shoulder=ramp(182.0, 92.0, length(vec2(x - 534.0,y - 345.0)));
    float knee=ramp(119.0, 49.0, length(vec2(x - 594.0,y - 492.0)))*ramp(572.0, 496.0, y);
    float rump=ramp(179.0, 84.0, length(vec2(x - 835.0,y - 385.0)))*ramp(552.0, 465.0, y);
    float tail=ramp(816.0, 1019.0, x)*ramp(502.0, 430.0, y);
    float tip=ramp(943.0, 1053.0, x)*ramp(494.0, 395.0, y);
    float jaw=zone*ramp(263.0, 173.0, x);
    chest=max(chest, jaw);
    neck=max(neck, jaw);
    head=max(head, jaw);

    float b=wave(t, 2.0, 0.32) + 0.19*wave(t, 4.0, 0.29);
    float inhale=beat(t, 4.73, 0.93) + 0.47*beat(t, 10.05, 0.7);
    float crunch=beat(t, 6.05, 0.24) + 0.34*beat(t, 6.47, 0.19);
    float open_=1.11*ramp(4.09,4.93,t)*ramp(6.13,5.64,t) + 0.59*beat(t, 9.9, 0.51);
    float flick=beat(t, 2.61, 0.54) + beat(t, 8.22, 0.47);
    pivot_at(p,tip,971.0,424.0,-8.0*wave(t, 3.0, 1.43) - 9.0*flick);
    pivot_at(p,tail,843.0,403.0,-6.1*wave(t, 3.0, 0.79) - 6.4*flick + 3.0*crunch - 6.4*beat(t,6.55,.33) + 3.2*beat(t,7.19,.32));
    shift_by(p,rump,6.4*wave(t, 2.0, 1.36),-4.6*wave(t, 2.0, 1.12));
    pivot_at(p,shell,503.0,317.0,1.75*wave(t, 2.0, 0.73) - 2.4*inhale + 1.6*crunch);
    shift_by(p,shoulder,-4.8*b - 8.6*inhale,-3.3*b + 4.0*crunch);
    shift_by(p,knee,5.0*b - 6.0*inhale,-2.6*b);
    shift_by(p,brow,-3.8*inhale,3.2*inhale - 1.4*b);
    pivot_at(p,jaw,269.0,448.0,-0.85*(1.0 + wave(t, 3.0, 0.41)) - 9.6*open_);
    pivot_at(p,head,338.0,452.0,1.55*wave(t, 2.0, 0.73) + 4.65*inhale - 2.9*crunch);
    shift_by(p,neck,-13.6*inhale + 4.4*crunch - 3.4*b,-4.8*b - 7.5*inhale + 6.3*crunch);
    shift_by(p,chest,5.1*wave(t, 2.0, 0.98),-10.6*b - 8.6*inhale + 4.0*crunch);
    float tone=0.036*shoulder*b + 0.047*rump*wave(t, 2.0, 0.52) + 0.052*shell*inhale;
    return vec3(p,tone);
}


vec3 articulate_burrower(vec2 v,float z,vec3 initial){
    float x=v.x,y=v.y;
    float b=wave(seconds,3.,.18)+.22*wave(seconds,6.,.22);
    float low=beat(seconds,3.8,.58)+.43*beat(seconds,9.79,.65);
    float listen=beat(seconds,5.15,.88)+.62*beat(seconds,8.31,.53);
    float tap=wave(seconds,13.,.1)*beat(seconds,4.2,.39);
    // The main quartz and its socket travel together. The smaller rock plates roll behind.
    vec2 p=rotate_at(v,512.,296.,2.5*wave(seconds,3.,.72)+5.1*low-4.9*listen+.56*tap);
    vec2 rear=rotate_at(v,675.,321.,1.9*wave(seconds,3.,.99)-2.*listen+2.7*beat(seconds,4.25,.78));
    p=mix(p,rear,ramp(607.,714.,x));
    p+=vec2(5.5*wave(seconds,2.,.61)-4.5*listen+1.7*tap,-12.8*b+13.8*low-10.4*listen);
    vec2 head=rotate_at(v,356.,404.,2.15*wave(seconds,3.,.44)+5.9*listen-3.6*low);
    head+=vec2(-9.7*listen+6.6*low-4.*b,9.*low-8.3*listen+2.*tap-5.3*b);
    p=mix(head,p,ramp(314.,460.,x+.13*(260.-y)));
    float spine=ramp(394.,228.,y)*ramp(947.,782.,x);
    float muzzle=ramp(424.,308.,x)*ramp(488.,423.,y);
    return vec3(mix(initial.xy,p,max(spine,muzzle)),initial.z);
}

void vertex() {
    tint=COLOR;
    // The second UV band selects the detached side of an outline.
    // The two higher bands join the Gorger's jaws with a strip behind its teeth.
    lining=step(3.5,UV.x);
    UV.x-=4.0*lining;
    float zone=step(1.5,UV.x);
    UV.x-=2.0*zone;
    vec3 pose;
    if(actor_id==0) pose=pose_miner(VERTEX,seconds,zone);
    else if(actor_id==1) pose=pose_keeper(VERTEX,seconds,zone);
    else if(actor_id==2) pose=articulate_burrower(VERTEX,zone,pose_burrower(VERTEX,seconds,zone));
    else if(actor_id==3) pose=pose_driver(VERTEX,seconds,zone);
    else if(actor_id==4) pose=pose_gorger(VERTEX,seconds,zone);
    else pose=pose_cart(VERTEX,seconds,zone);
    VERTEX=pose.xy;
    shading=mix(pose.z,zone,lining);
}

float pulse(float t,float w) {
    float x=(mod(seconds-t+6.,12.)-6.)/w;
    return exp(-.5*x*x);
}
float glow(vec2 p,vec2 span){
    vec2 k=p/span;
    return exp(-dot(k,k));
}

vec3 blink(vec3 c,vec2 p,vec2 eye,float k){
    vec2 d=p-eye;
    vec2 v=vec2(d.x,d.y+.58*d.x);
    float radius=length(v/vec2(14.7,9.3));
    float lid=mix(-10.,10.,k)-.027*(v.x-1.)*(v.x-1.);
    float mask=(1.-smoothstep(.85,1.12,radius))*(1.-smoothstep(lid-1.6,lid+.3,v.y));
    vec3 fold=mix(vec3(.096,.057,.04),vec3(.36,.222,.145),.42+.36*cos(d.x*.41+d.y*.24));
    fold*=.32+.68*smoothstep(.04,4.,abs(v.y-lid+1.6));
    return mix(c,fold,mask*smoothstep(.0,.09,k));
}
void fragment() {
    vec2 p=UV*design_size;
    float phase=seconds*6.28318530718/12.;
    if(lining>0.5) {
        float heat=.14+.50*ramp(4.09,4.93,seconds)*ramp(6.13,5.64,seconds)+.27*pulse(10.,.57);
        float inside=smoothstep(82.,218.,p.x);
        float ridge=.64+.26*sin(p.x*.219+sin(.48*p.x))+.1*cos(p.x*.751);
        float depth=sin(shading*3.14159265);
        float vein=.45+.21*cos(p.x*.31+shading*3.)+.15*sin(p.x*1.12-shading*2.7)+.09*sin(p.x*.081+shading*9.);
        vec3 gum=vec3(.19,.084,.042)*(.66+vein)+vec3(.037,.013,.007);
        vec3 throat=mix(gum,vec3(.082,.036,.023)+heat*ridge*inside*vec3(.35,.114,.036),pow(abs(depth),.65));
        COLOR=tint*vec4(throat,smoothstep(91.+14.*depth,92.4+14.*depth,p.x));
    } else {
        vec4 raw=texture(TEXTURE,UV);
        if(raw.a<.03)discard;
        vec3 c=raw.rgb;
        float gem=smoothstep(.094,.47,c.g-c.b)*smoothstep(.48,.84,c.r);
        float eyeLight=0.,shine=0.,reflection=0.;
        vec2 eye=vec2(0.);
        float eyelid=0.;
        if(actor_id==0){
            eye=vec2(238.6,240.7);
            eyelid=min(1.,1.4*(pulse(1.65,.054)+pulse(5.93,.077)+pulse(8.06,.045)+pulse(8.37,.053)+pulse(10.73,.055)));
            float lift=pulse(4.23,.54)+.49*pulse(9.85,.54);
            shine=.11+.06*sin(phase*4.-1.)+.22*lift;
            reflection=(.34+.16*sin(phase*4.-.3)+.14*lift)*glow(p-vec2(184.,178.),vec2(41.,54.));
            reflection+=.17*lift*glow(p-vec2(112.,520.),vec2(73.,145.));
            eyeLight=.15+.21*pulse(3.8,.56);
        }else if(actor_id==1){
            eye=vec2(237.5,251.9);
            eyelid=min(1.,1.37*(pulse(2.89,.056)+pulse(6.26,.072)+pulse(9.09,.049)+pulse(11.25,.057)));
            float charge=pulse(6.54,.73)+.54*pulse(1.15,.62);
            shine=.098+.057*sin(phase*3.+.24)+.22*charge;
            reflection=(.13+.18*charge)*glow(p-vec2(96.,102.),vec2(100.,153.));
            reflection+=(.125+.224*charge)*glow(p-vec2(350.,378.),vec2(29.,41.));
            eyeLight=.12+.21*charge;
        }else if(actor_id==2){
            eye=vec2(252.,388.);
            float wake=pulse(5.15,.91)+.64*pulse(8.31,.53);
            float gleam=glow(vec2(p.x-527.+.26*p.y-389.*sin(phase*2.-.74),0.),vec2(63.,1.));
            shine=.129+.055*sin(phase*3.-p.x*.006)+.18*gleam+.14*wake;
            reflection=(.05+.19*wake)*glow(p-vec2(551.,154.),vec2(91.,96.));
            eyeLight=.29+.26*sin(phase*3.-.32)+.41*wake;
        }else if(actor_id==3){
            eye=vec2(200.9,218.9);
            eyelid=min(1.,1.38*(pulse(1.96,.053)+pulse(4.21,.062)+pulse(7.5,.049)+pulse(10.18,.06)));
            eyeLight=.17+.16*pulse(5.24,.58)+.22*pulse(10.49,.47);
        }else if(actor_id==4){
            eye=vec2(231.1,402.);
            float heat=pulse(5.26,.71)+.64*pulse(9.94,.61);
            float veins=smoothstep(.09,.47,c.r-c.b)*smoothstep(.26,.65,c.r);
            float flow=.51+.49*sin(phase*3.-p.x*.012-.006*p.y);
            shine=.048+.12*flow+.15*heat;
            reflection=.112*veins*(heat+.53*flow);
            reflection+=(.069*heat+.021)*glow(p-vec2(206.,470.),vec2(163.,52.));
            eyeLight=.32+.41*heat+.12*sin(phase*2.);
        }else{
            float roll=sin(phase*2.-p.x*.015);
            float charge=pulse(3.67,.43)+.83*pulse(8.29,.49);
            shine=(.147+.092*roll+.24*charge)*(1.-smoothstep(196.,246.,p.y));
            reflection=(.086+.12*charge)*glow(p-vec2(295.,119.),vec2(163.,98.));
        }
        if(actor_id==0||actor_id==1||actor_id==3)c=blink(c,p,eye,eyelid);
        float rim=max(0.,raw.a-texture(TEXTURE,UV-vec2(-2.2,2.1)/design_size).a);
        c*=1.+shading;
        c+=vec3(.139,.175,.213)*rim*(1.-smoothstep(.12,.83,UV.y));
        c+=vec3(.99,.625,.135)*(reflection+shine*gem);
        vec2 e=p-eye;
        e.y+=.58*e.x;
        c+=vec3(1.,.674,.097)*eyeLight*(1.-eyelid)*(.43*glow(e,vec2(16.,11.))+.84*glow(e,vec2(8.,4.7)));
        COLOR=tint*vec4(c,raw.a>.97?1.:raw.a);
    }
}
