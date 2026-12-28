// Mesh poses in the drawing units of the approved Highruin Forest study.
// A shared shader moves the original textures. Only the local clock changes per tick.
shader_type canvas_item;
render_mode unshaded;
uniform int actor_id;
uniform float seconds;
uniform vec2 design_size;
varying vec4 tint;
varying float shading;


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

vec3 pose_mossling(vec2 p, float t, float zone) {
    float x = p.x;
    float y = p.y;
    float body=ramp(615.0,496.0,y);
    float chest=box(86.0,174.0,372.0,548.0,y)*box(96.0,152.0,496.0,598.0,x);
    float face=box(101.0,151.0,372.0,457.0,x)*box(109.0,186.0,338.0,411.0,y);
    float brow=box(115.0,172.0,301.0,378.0,x)*box(157.0,226.0,257.0,290.0,y);
    float stem=ramp(155.0,99.0,y)*ramp(333.0,397.0,x);
    float leaf=ramp(419.0,467.0,x)*ramp(172.0,134.0,y);
    float tuft=box(331.0,375.0,429.0,462.0,x)*box(143.0,178.0,211.0,242.0,y);
    float coat=ramp(311.0,404.0,y)*ramp(578.0,513.0,y)*box(120.0,202.0,460.0,529.0,x);
    float armL=ramp(191.0,115.0,x)*ramp(242.0,379.0,y)*ramp(596.0,563.0,y);
    float armR=ramp(460.0,562.0,x)*ramp(225.0,358.0,y)*ramp(604.0,575.0,y);
    float handL=armL*ramp(393.0,469.0,y);
    float handR=armR*ramp(381.0,457.0,y);
    float fingers=handR*ramp(455.0,532.0,y);
    float thigh=box(175.0,256.0,498.0,560.0,x)*box(480.0,535.0,564.0,615.0,y);
    float m=ramp(416.0,465.0,x);
    stem=stem*(1.0-m)+zone*m;
    leaf*=zone;
    float b=wave(t,4.0,0.34)+0.18*wave(t,8.0,0.35);
    float w_shift=wave(t,2.0,0.75);
    float scowl=beat(t,3.54,0.48);
    float puff=beat(t,4.41,0.63);
    float jolt=beat(t,8.29,0.21)+0.59*beat(t,8.83,0.24);
    float w_air=b+0.93*puff-0.85*scowl;
    // A puff of the moss coat. The twig and last pair of leaves catch up late.
    pivot_at(p,leaf,429.0,104.0,8.1*wave(t,6.0,0.45)-12.0*beat(t,8.54,0.2));
    pivot_at(p,stem,418.0,125.0,8.0*wave(t,4.0,0.69)+6.0*wave(t,5.0,0.24)+11.0*scowl+14.0*jolt);
    pivot_at(p,tuft,379.0,189.0,6.1*wave(t,5.0,0.24)+6.0*puff);
    shift_by(p,brow,1.3*w_shift,5.1*scowl-3.1*jolt);
    pivot_at(p,face,271.0,309.0,1.65*w_shift-3.7*scowl+1.9*puff);
    shift_by(p,face,-4.0*scowl+1.9*w_shift,4.2*scowl-2.0*jolt);
    pivot_at(p,handL,94.0,434.0,-5.7*wave(t,4.0,0.91)+7.0*scowl);
    pivot_at(p,armL,135.0,334.0,3.3*wave(t,4.0,0.6)+3.7*scowl-1.6*w_shift);
    pivot_at(p,fingers,603.0,469.0,5.8*wave(t,6.0,0.37)+8.7*scowl);
    pivot_at(p,handR,591.0,418.0,4.1*wave(t,4.0,0.96)+4.2*w_shift-2.7*jolt);
    pivot_at(p,armR,538.0,317.0,-3.8*wave(t,4.0,0.78)-4.5*puff+2.6*w_shift);
    shift_by(p,chest,(x-323.0)*0.026*w_air,-3.1*w_air);
    shift_by(p,coat,(x-306.0)*0.023*w_air,3.15*wave(t,4.0,0.72)+5.2*puff);
    shift_by(p,thigh,2.1*w_shift,1.8*w_air);
    shift_by(p,body,7.7*w_shift-7.0*scowl+4.4*puff,-8.0*w_air-6.0*jolt+1.7*w_shift);
    float shade=0.058*chest*w_air-0.06*brow*scowl+0.077*leaf*b;
    return vec3(p,shade);
}

vec3 pose_briarjaw(vec2 p, float t, float zone) {
    float x = p.x;
    float y = p.y;
    float edge = 256.0
        + 1.0 * clamp((x-0.0)/151.0, 0.0, 1.0)
        + 24.0 * clamp((x-151.0)/84.0, 0.0, 1.0)
        + 13.0 * clamp((x-235.0)/65.0, 0.0, 1.0)
        - 5.0 * clamp((x-300.0)/74.0, 0.0, 1.0)
        - 14.0 * clamp((x-374.0)/75.0, 0.0, 1.0);
    float gape=ramp(443.0,278.0,x);
    float lip=ramp(edge+63.0,edge-63.0,y)*gape;
    float jaw=(1.0-ramp(edge+65.0,edge-65.0,y))*gape*ramp(454.0,389.0,y+0.43*(x-226.0));
    // The silhouette below the open mouth is clear of the far hand.
    jaw=max(jaw,ramp(245.0,174.0,x)*ramp(241.0,342.0,y));
    float neck=ramp(525.0,304.0,y);
    float head=ramp(440.0,339.0,y)*ramp(590.0,426.0,x);
    float gullet=box(173.0,244.0,356.0,414.0,x)*box(181.0,228.0,332.0,390.0,y);
    float fan=ramp(393.0,489.0,x)*ramp(226.0,134.0,y);
    float tip=ramp(522.0,649.0,x)*ramp(239.0,185.0,y);
    float frond=ramp(534.0,612.0,x)*box(142.0,213.0,330.0,394.0,y);
    float sprig=box(286.0,316.0,348.0,396.0,x)*ramp(435.0,503.0,y)*ramp(546.0,513.0,y);
    float wrist=box(189.0,240.0,312.0,356.0,x)*box(381.0,439.0,552.0,604.0,y);
    float claw=box(365.0,412.0,489.0,557.0,x)*box(368.0,425.0,512.0,558.0,y);
    float curl=claw*ramp(440.0,509.0,y);
    float leftfinger=wrist*ramp(441.0,506.0,y);
    float stem=box(307.0,385.0,484.0,547.0,x)*box(291.0,371.0,495.0,613.0,y);
    float w_base=ramp(612.0,450.0,y);
    float breath=wave(t,3.0,0.14)+0.13*wave(t,6.0,0.36);
    float sway=wave(t,2.0,1.14);
    float scent=beat(t,6.95,0.58);
    float tighten=beat(t,7.99,0.41);
    float poised=ramp(7.25,7.83,t)*ramp(8.99,8.44,t);
    float flutter=beat(t,2.2,0.31)+0.75*beat(t,2.87,0.23);
    float ease=beat(t,9.12,0.47);
    // Work the jaws against each other. Teeth stay anchored to their own lip.
    pivot_at(p,lip,391.0,272.0,1.85*breath+2.4*scent-2.1*tighten-3.85*poised);
    pivot_at(p,jaw,394.0,280.0,-3.8*wave(t,3.0,0.42)-3.4*scent+8.1*tighten+1.6*flutter-2.6*ease+poised*(12.-8.1*tighten+3.8*wave(t,3.,.42)));
    shift_by(p,gullet,-2.5*breath,3.0*wave(t,5.0,0.6)-3.4*scent);
    pivot_at(p,tip,548.0,86.0,6.4*wave(t,5.0,1.23)+4.5*wave(t,8.0,0.66));
    pivot_at(p,fan,480.0,156.0,4.1*wave(t,3.0,0.74)+2.5*sway+3.4*tighten);
    pivot_at(p,frond,548.0,244.0,5.2*wave(t,5.0,0.17)+2.8*wave(t,7.0,0.54)-4.2*scent);
    pivot_at(p,sprig,341.0,427.0,6.5*wave(t,5.0,0.67)-4.5*sway);
    pivot_at(p,leftfinger,283.0,456.0,9.3*wave(t,4.0,0.39)+8.4*flutter);
    pivot_at(p,wrist,319.0,420.0,5.2*wave(t,3.0,0.61)-5.9*tighten);
    pivot_at(p,curl,456.0,460.0,-6.5*wave(t,4.0,0.1)-9.8*flutter);
    pivot_at(p,claw,477.0,405.0,5.2*wave(t,3.0,0.38)+4.6*sway-5.3*scent);
    pivot_at(p,head,435.0,294.0,1.9*wave(t,3.0,0.29)+1.4*scent+1.6*ease-2.9*tighten);
    shift_by(p,stem,-3.0*breath,2.0*sway);
    shift_by(p,neck,-7.0*breath-10.0*scent+7.0*tighten,-5.4*breath-4.8*scent+4.0*tighten);
    shift_by(p,w_base,7.1*sway,1.9*wave(t,4.0,0.71));
    float shade=gullet*(0.115*breath-0.17*tighten+0.09*scent)+0.054*fan*sway;
    return vec3(p,shade);
}

vec3 pose_hollowhorn(vec2 p, float t, float zone) {
    float x = p.x;
    float y = p.y;
    float body=ramp(615.0,431.0,y);
    float legs=box(235.0,322.0,391.0,447.0,x)*box(416.0,465.0,518.0,625.0,y);
    float breast=box(193.0,253.0,360.0,411.0,x)*box(266.0,326.0,407.0,515.0,y);
    float withers=ramp(493.0,326.0,x)*ramp(506.0,323.0,y);
    float neck=ramp(412.0,286.0,y)*ramp(435.0,338.0,x);
    float head=ramp(337.0,264.0,y);
    float ear=box(260.0,300.0,355.0,378.0,x)*box(201.0,237.0,270.0,321.0,y);
    float mane=box(275.0,321.0,360.0,390.0,x)*box(253.0,290.0,319.0,351.0,y);
    float tail=ramp(523.0,575.0,x)*box(341.0,396.0,460.0,515.0,y);
    float tip=tail*ramp(393.0,469.0,y)*ramp(536.0,591.0,x);
    float rump=box(425.0,469.0,535.0,561.0,x)*box(339.0,382.0,422.0,481.0,y);
    float crystal=ramp(239.0,185.0,y);
    float b=wave(t,3.0,1.3)+0.16*wave(t,6.0,0.86);
    float sway=wave(t,2.0,0.28);
    float raise_head=beat(t,3.98,0.54);
    float bow=beat(t,7.82,0.81);
    float listen=beat(t,4.14,0.2)+0.64*beat(t,4.7,0.15);
    float flick=beat(t,1.64,0.25)+0.53*beat(t,2.1,0.19)+0.89*beat(t,9.12,0.28);
    // Lead with the ear. The joined antlers pivot with the skull as he dips his chin.
    pivot_at(p,ear,287.0,238.0,8.2*wave(t,4.0,0.78)-19.4*listen+7.6*bow);
    pivot_at(p,head,264.0,279.0,2.4*wave(t,3.0,1.6)+6.65*raise_head-10.7*bow);
    pivot_at(p,mane,294.0,294.0,6.6*wave(t,5.0,0.65)-8.0*raise_head);
    pivot_at(p,neck,301.0,378.0,1.52*wave(t,3.0,0.18)-5.8*bow+2.7*raise_head);
    shift_by(p,neck,-3.3*bow,-6.8*raise_head+9.7*bow);
    shift_by(p,withers,-3.4*sway,-5.6*b+3.1*bow);
    shift_by(p,breast,-4.8*b,-1.7*b);
    shift_by(p,rump,1.9*sway,-3.8*wave(t,3.0,1.57));
    pivot_at(p,tip,565.0,421.0,-7.2*wave(t,4.0,1.46)-9.0*flick);
    pivot_at(p,tail,529.0,411.0,6.8*wave(t,3.0,0.49)-18.9*flick+5.6*bow);
    shift_by(p,legs,2.9*wave(t,3.0,1.79),1.2*bow);
    shift_by(p,body,4.9*sway-5.8*bow,-1.5*b+3.0*bow);
    float shade=0.052*breast*b+0.065*crystal*raise_head+0.044*rump*sway;
    return vec3(p,shade);
}

vec3 pose_runehollow(vec2 p, float t, float zone) {
    float x = p.x;
    float y = p.y;
    float w_left = 224.0
        + 19.0 * clamp((y-130.0)/75.0, 0.0, 1.0)
        + 3.0 * clamp((y-205.0)/59.0, 0.0, 1.0)
        + 6.0 * clamp((y-264.0)/48.0, 0.0, 1.0)
        + 41.0 * clamp((y-312.0)/45.0, 0.0, 1.0)
        - 22.0 * clamp((y-357.0)/43.0, 0.0, 1.0)
        - 6.0 * clamp((y-400.0)/25.0, 0.0, 1.0)
        - 34.0 * clamp((y-425.0)/67.0, 0.0, 1.0)
        + 12.0 * clamp((y-492.0)/119.0, 0.0, 1.0);
    float w_right = 727.0
        - 35.0 * clamp((y-169.0)/65.0, 0.0, 1.0)
        - 14.0 * clamp((y-234.0)/34.0, 0.0, 1.0)
        - 86.0 * clamp((y-268.0)/62.0, 0.0, 1.0)
        - 15.0 * clamp((y-330.0)/63.0, 0.0, 1.0)
        + 13.0 * clamp((y-393.0)/64.0, 0.0, 1.0)
        - 0.0 * clamp((y-457.0)/160.0, 0.0, 1.0);
    float west=ramp(w_left+50.0,w_left-44.0,x)*ramp(131.0,220.0,y);
    float east=ramp(w_right-53.0,w_right+48.0,x)*ramp(158.0,273.0,y);
    float lowerWest=west*ramp(371.0,499.0,y);
    float lowerEast=east*ramp(389.0,553.0,y);
    float gem=box(281.0,322.0,406.0,470.0,x)*box(243.0,303.0,411.0,455.0,y);
    float skirt=ramp(427.0,566.0,y)*box(269.0,315.0,502.0,567.0,x);
    float tower=box(288.0,322.0,432.0,496.0,x)*ramp(222.0,152.0,y);
    float vines=box(412.0,475.0,524.0,573.0,x)*ramp(496.0,729.0,y);
    float liana=box(113.0,153.0,178.0,203.0,x)*ramp(567.0,691.0,y);
    float ivy=box(645.0,684.0,719.0,753.0,x)*ramp(589.0,721.0,y);
    float frond=box(672.0,722.0,770.0,821.0,x)*box(188.0,241.0,277.0,319.0,y);
    float float_up=wave(t,3.0,0.7)+0.13*wave(t,6.0,0.2);
    float drift=wave(t,2.0,1.19);
    float hum=beat(t,5.57,0.82);
    float relax=beat(t,6.86,0.55);
    // Counter-rotation and delayed lift keep the suspended arches separate.
    pivot_at(p,vines,492.0,557.0,5.7*wave(t,4.0,0.45)+2.5*hum);
    pivot_at(p,liana,156.0,613.0,6.0*wave(t,5.0,0.28)+4.0*drift);
    pivot_at(p,ivy,694.0,612.0,-5.0*wave(t,5.0,0.56)+4.0*float_up);
    pivot_at(p,frond,732.0,275.0,7.8*wave(t,5.0,0.28)+4.0*float_up);
    pivot_at(p,lowerWest,144.0,426.0,2.5*wave(t,3.0,1.63)-2.4*hum);
    pivot_at(p,lowerEast,753.0,461.0,2.9*wave(t,3.0,1.97)+2.5*hum);
    pivot_at(p,west,209.0,309.0,3.5*wave(t,3.0,1.27)+1.85*hum);
    pivot_at(p,east,687.0,356.0,-3.9*wave(t,3.0,1.67)-2.4*hum);
    shift_by(p,west,-3.3*drift-5.8*hum,-13.0*wave(t,3.0,1.49)-8.0*hum);
    shift_by(p,east,4.0*drift+7.0*hum,-16.0*wave(t,3.0,1.86)-8.0*hum);
    shift_by(p,gem,2.6*wave(t,3.0,0.39),-5.6*wave(t,4.0,0.18)-3.4*hum);
    pivot_at(p,skirt,420.0,507.0,2.9*wave(t,3.0,1.69)+1.8*drift);
    shift_by(p,skirt,0.0,6.5*wave(t,3.0,1.51)+3.6*relax);
    pivot_at(p,1.0,422.0,363.0,1.25*drift-0.92*hum);
    shift_by(p,1.0,9.2*drift,-24.0*float_up-12.4*hum+5.7*relax);
    float shade=0.085*gem*hum+0.05*tower*float_up+0.038*(east-west)*drift;
    return vec3(p,shade);
}

vec3 pose_warden(vec2 p, float t, float zone) {
    float x = p.x;
    float y = p.y;
    float ground=ramp(705.0,376.0,y);
    float torso=ramp(391.0,215.0,y);
    float neck=box(184.0,246.0,393.0,477.0,x)*ramp(215.0,135.0,y);
    float crown=ramp(297.0,379.0,x)*ramp(141.0,77.0,y);
    float pauldron=box(437.0,505.0,586.0,642.0,x)*box(29.0,93.0,191.0,281.0,y);
    float vine=box(354.0,389.0,457.0,494.0,x)*box(167.0,217.0,278.0,318.0,y);
    float ribs=box(200.0,265.0,388.0,460.0,x)*box(114.0,180.0,259.0,346.0,y);
    float edge = 255.0
        + 11.0 * clamp((y-179.0)/75.0, 0.0, 1.0)
        + 25.0 * clamp((y-254.0)/51.0, 0.0, 1.0)
        + 26.0 * clamp((y-305.0)/47.0, 0.0, 1.0)
        - 44.0 * clamp((y-352.0)/48.0, 0.0, 1.0)
        - 29.0 * clamp((y-400.0)/52.0, 0.0, 1.0)
        - 34.0 * clamp((y-452.0)/39.0, 0.0, 1.0)
        - 27.0 * clamp((y-491.0)/59.0, 0.0, 1.0)
        - 3.0 * clamp((y-550.0)/66.0, 0.0, 1.0);
    float arm=ramp(edge+39.0,edge-43.0,x)*ramp(166.0,275.0,y)*ramp(669.0,603.0,y);
    float cuff=arm*ramp(306.0,413.0,y);
    float fist=arm*ramp(392.0,471.0,y);
    float thumb=fist*box(74.0,114.0,154.0,181.0,x)*box(399.0,459.0,504.0,568.0,y);
    float border = 590.0
        + 14.0 * clamp((y-128.0)/95.0, 0.0, 1.0)
        - 30.0 * clamp((y-223.0)/66.0, 0.0, 1.0)
        + 8.0 * clamp((y-289.0)/83.0, 0.0, 1.0)
        + 4.0 * clamp((y-372.0)/88.0, 0.0, 1.0)
        + 69.0 * clamp((y-460.0)/88.0, 0.0, 1.0)
        + 17.0 * clamp((y-548.0)/37.0, 0.0, 1.0)
        + 24.0 * clamp((y-585.0)/35.0, 0.0, 1.0)
        + 14.0 * clamp((y-620.0)/35.0, 0.0, 1.0)
        + 8.0 * clamp((y-655.0)/22.0, 0.0, 1.0)
        + 21.0 * clamp((y-677.0)/19.0, 0.0, 1.0)
        + 9.0 * clamp((y-696.0)/24.0, 0.0, 1.0)
        + 62.0 * clamp((y-720.0)/20.0, 0.0, 1.0);
    float soft=44.0;
    float shield=ramp(border-soft,border+soft,x)*ramp(46.0,102.0,y);
    float leaves=box(605.0,672.0,744.0,816.0,x)*ramp(211.0,148.0,y);
    float apron=box(318.0,357.0,421.0,488.0,x)*box(363.0,417.0,506.0,552.0,y);
    float knee=box(196.0,244.0,326.0,381.0,x)*box(407.0,457.0,537.0,634.0,y);
    float m=ramp(404.0,479.0,y);
    shield=shield*(1.0-m)+zone*m;
    float breathe=wave(t,3.0,1.48)+0.17*wave(t,6.0,1.14);
    float transfer=wave(t,2.0,0.94);
    float clench=beat(t,3.18,0.49);
    float check=beat(t,6.65,0.86);
    float brace=beat(t,7.34,0.74);
    float sink=beat(t,8.87,0.56);
    pivot_at(p,crown,311.0,86.0,3.8*wave(t,4.0,0.67)-4.5*check);
    pivot_at(p,neck,341.0,157.0,2.56*wave(t,3.0,1.86)-3.6*clench+6.6*check-2.7*sink);
    shift_by(p,neck,-4.7*check-2.1*breathe,-2.8*check+2.3*sink);
    pivot_at(p,pauldron,516.0,198.0,2.3*breathe-3.1*brace);
    shift_by(p,vine,4.4*wave(t,4.0,0.61)+2.3*brace,2.5*transfer);
    shift_by(p,ribs,-3.7*breathe,-2.0*breathe);
    pivot_at(p,thumb,130.0,460.0,5.2*wave(t,3.0,0.68)+11.2*clench);
    pivot_at(p,fist,158.0,433.0,-3.2*wave(t,3.0,1.99)+6.5*clench);
    pivot_at(p,cuff,229.0,351.0,2.2*wave(t,3.0,1.88)+4.9*clench-1.6*brace);
    pivot_at(p,arm,263.0,246.0,2.5*wave(t,3.0,1.48)+2.7*clench-1.9*transfer);
    shift_by(p,torso,-3.7*breathe-4.1*brace,-9.6*breathe+4.1*sink-3.1*check);
    float dx=6.9*transfer-5.0*brace;
    float dy=-1.9*breathe+3.1*sink;
    shift_by(p,ground,dx,dy);
    shift_by(p,arm,-1.9*transfer,-4.8*breathe-3.0*clench);
    shift_by(p,apron,6.1*wave(t,3.0,1.81)+3.0*brace,1.4*transfer);
    shift_by(p,knee,3.6*transfer-2.8*brace,1.5*sink);
    // The whole slab moves as a single piece, including the point and stone inlays.
    solid(p,vec2(x,y),shield,639.0,293.0,2.05*wave(t,3.0,1.78)+1.55*brace-1.6*sink-0.72,dx+4.7*wave(t,3.0,0.61)+4.8*brace,dy-8.0*wave(t,3.0,1.68)-15.4*brace+5.4*sink);
    // Hanging vines follow through after the shield braces.
    float rebound=beat(t,8.26,.34)-.74*beat(t,8.99,.29)+.32*beat(t,9.68,.29);
    float underVines=box(442.,475.,548.,585.,x)*ramp(233.,331.,y)*ramp(380.,330.,y);
    float loose=box(268.,306.,335.,387.,x)*box(446.,500.,558.,607.,y);
    pivot_at(p,underVines,496.,232.,10.4*rebound);
    pivot_at(p,loose,319.,451.,6.9*rebound);
    shift_by(p,vine,6.8*rebound,1.8*rebound);
    shift_by(p,leaves,2.8*wave(t,5.0,0.33),2.6*wave(t,4.0,0.71));
    float shade=0.047*ribs*breathe+0.054*pauldron*brace+0.028*shield*transfer;
    return vec3(p,shade);
}

vec3 articulate_runehollow(vec2 v,float z,vec3 initial){
    float x=v.x,y=v.y;
    float lift=wave(seconds,3.,.70)+.13*wave(seconds,6.,.2);
    float drift=wave(seconds,2.,1.19);
    float hum=beat(seconds,5.57,.82),fall=beat(seconds,6.86,.55);
    float leftEdge=244.+43.*ramp(293.,362.,y)-49.*ramp(376.,512.,y);
    float rightEdge=696.-108.*ramp(191.,367.,y);
    float west=ramp(leftEdge+34.,leftEdge-29.,x)*ramp(146.,223.,y);
    float east=ramp(rightEdge-77.,rightEdge+55.,x)*ramp(214.,337.,y);
    vec2 p=v;
    float liana=ramp(93.,143.,x)*ramp(202.,161.,x)*ramp(604.,687.,y);
    float ivy=ramp(638.,681.,x)*ramp(760.,713.,x)*ramp(586.,689.,y);
    p=rotate_at(p,156.,617.,liana*(6.8*wave(seconds,5.,.43)+3.6*drift));
    p=rotate_at(p,695.,602.,ivy*(-7.74*wave(seconds,5.,.73)+5.2*lift));
    float sway=ramp(578.,666.,y)*ramp(124.,68.,x);
    p=rotate_at(p,73.,602.,sway*6.2*wave(seconds,4.,.56));
    // Suspended arches flare outward as the core lights, then settle at different times.
    vec2 left=rotate_at(p,202.,344.,4.54*wave(seconds,3.,1.27)+3.3*hum-1.17*fall);
    vec2 right=rotate_at(p,686.,357.,-4.9*wave(seconds,3.,1.67)-3.44*hum+.93*fall);
    left+=vec2(-5.3*drift-8.6*hum,-14.5*wave(seconds,3.,1.49)-10.4*hum);
    right+=vec2(5.*drift+9.4*hum,-17.8*wave(seconds,3.,1.86)-10.5*hum);
    p=mix(left,right,step(.5*(leftEdge+rightEdge),x));
    p=rotate_at(p,422.,363.,1.25*drift-.92*hum)+vec2(9.2*drift,-24.*lift-12.4*hum+5.7*fall);
    return vec3(mix(initial.xy,p,max(west,east)),initial.z);
}

void vertex() {
    tint=COLOR;
    // The second UV band separates the sprout and the Warden's shield along gaps in the art.
    float zone=step(1.5,UV.x);
    UV.x-=2.0*zone;
    vec3 pose;
    if(actor_id==0) pose=pose_mossling(VERTEX,seconds,zone);
    else if(actor_id==1) pose=pose_briarjaw(VERTEX,seconds,zone);
    else if(actor_id==2) pose=pose_hollowhorn(VERTEX,seconds,zone);
    else if(actor_id==3) pose=articulate_runehollow(VERTEX,zone,pose_runehollow(VERTEX,seconds,zone));
    else pose=pose_warden(VERTEX,seconds,zone);
    VERTEX=pose.xy;
    shading=pose.z;
}

float pulse(float t,float w) {
    float x=(mod(seconds-t+6.0,12.0)-6.0)/w;
    return exp(-.5*x*x);
}
float glow(vec2 p,vec2 span){
    vec2 k=p/span;
    return exp(-dot(k,k));
}
vec3 lid(sampler2D art,vec3 c,vec2 p,bool nearEye,float close){
    float side=nearEye?1.0:-1.0;
    vec2 offset=nearEye ? p-vec2(281.6,284.2) : p-vec2(166.4,283.1);
    float brow=nearEye ? -9.65-.475*offset.x : -9.0+1.01*offset.x;
    vec2 v=offset/(nearEye?vec2(30.8,25.9):vec2(17.6,23.8));
    float bottom=sqrt(max(0.0,1.0-v.x*v.x))*(nearEye?26.0:23.8);
    float cover=smoothstep(-2.0,1.4,offset.y-brow)*(1.0-smoothstep(.97,1.065,length(v)));
    float edge=mix(brow-4.0,bottom+2.6,close);
    float line=smoothstep(-1.6,.65,edge-offset.y)*cover;
    vec3 stone=texture(art,(vec2(208.0,331.0)+offset*vec2(.57,.48))/design_size).rgb;
    vec3 fill=stone*mix(.43,.91,smoothstep(0.0,31.0,offset.y-brow));
    fill=mix(fill,vec3(.158,.103,.057),1.0-smoothstep(1.0,2.8,abs(offset.y-edge+3.8+close*(5.2+.22*offset.x*side))));
    return mix(c,fill,line*smoothstep(0.0,.12,close));
}
void fragment(){
    vec2 p=UV*design_size;
    vec4 raw=texture(TEXTURE,UV);
    // Mossling's original texture has no mip chain. Filter the footprint at combat scale.
    if(actor_id==0) {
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
        raw=mix(raw,vec4(sum.rgb/max(sum.a,.0001),sum.a/16.0),ramp(1.0,2.4,footprint));
    }
    float a=raw.a;
    if(a<.03) discard;
    vec3 c=raw.rgb*(1.0+shading);
    float phase=seconds*6.2831853/12.0;
    float edge=max(0.0,a-texture(TEXTURE,UV+vec2(-2.2,-2.8)/design_size).a);
    c+=edge*vec3(.27,.29,.145)*(1.0-smoothstep(.04,1.0,UV.y));
    if(actor_id==0) {
        float blink=min(1.0,1.43*(pulse(1.43,.063)+pulse(5.73,.072)+pulse(8.11,.056)+pulse(8.50,.048)));
        c=lid(TEXTURE,c,p,true,blink);
        c=lid(TEXTURE,c,p,false,blink);
    }else if(actor_id==1) {
        float wet=smoothstep(.25,.68,c.r-c.g)*glow(p-vec2(287.0,302.0),vec2(89.0,36.0));
        c+=vec3(.134,.049,.044)*wet*(.55+.45*sin(phase*3.0));
    }else if(actor_id==2) {
        vec2 d=p-vec2(229.0,266.0);
        d.y+=.70*d.x;
        float charge=.39+.23*sin(phase*3.0)+.77*pulse(4.0,.58);
        c+=vec3(.32,.68,.63)*charge*(glow(d,vec2(12.0,5.0))+.4*glow(d,vec2(25.0,14.0)));
        float quartz=smoothstep(.035,.22,c.g-c.r);
        c+=vec3(.048,.21,.19)*quartz*(.62+charge)*exp(-pow(abs(p.y-170.0-150.0*sin(phase)),2.0)/7400.0);
    }else if(actor_id==3) {
        vec2 d=p-vec2(367.0,360.0);
        float charge=.58+.27*sin(phase*4.0-.4)+.79*pulse(5.56,.64);
        float diamond=abs(d.x)/21.0+abs(d.y)/33.0;
        float halo=glow(d,vec2(94.0,103.0));
        float rune=glow(d,vec2(34.0,50.0));
        c+=vec3(.016,.16,.146)*halo*charge+vec3(.187,.46,.39)*rune*charge;
        c+=vec3(.45,.54,.39)*charge*exp(-abs(diamond-1.0)*7.0);
    }else{
        vec2 d=p-vec2(292.0,116.0);
        d.y+=.85*d.x;
        float glowEye=.53+.21*sin(phase*3.0-.65)+.76*pulse(6.41,.63);
        c+=glowEye*vec3(.11,.76,.53)*(glow(d,vec2(6.1,2.1))+.29*glow(d,vec2(20.0,6.5)));
        float stone=smoothstep(.49,.85,c.b)*smoothstep(430.0,659.0,p.x);
        c+=vec3(.085,.096,.083)*stone*pulse(7.23,.51);
    }
    COLOR=vec4(c,a>.97 ? 1.0 : a)*tint;
}
