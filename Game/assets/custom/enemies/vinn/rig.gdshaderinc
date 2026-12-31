// Bind space is in Vinn A pixels. One unit per pixel, positive Y down.
uniform float sec;
uniform float clock;
float pulseSnap(float x,float width){float y=(clock-x)/width;return exp(-y*y);}
uniform int piece;
uniform vec4 bobX;
uniform vec4 bobY;
uniform vec4 lockX;
uniform vec4 lockY;
uniform vec4 sashX;
uniform vec4 sashY;
uniform vec4 stance;
uniform vec4 ribs;
uniform vec4 chin;
uniform vec4 trims;
const float tau=6.28318530718;
float ease(float a,float b,float v){ float t=clamp((v-a)/(b-a),0.0,1.0); return t*t*(3.0-2.0*t); }
float windowed(float a,float b,float c,float d,float x){return ease(a,b,x)*ease(d,c,x);}
float beat(float n,float lag){return sin(tau*n*(sec-lag)/12.0);}
float accent(float at,float width){
    float t=(mod(sec-at+6.0,12.0)-6.0)/width;return exp(-0.5*t*t);
}
float hold(float a,float b,float c,float d){ return windowed(a,b,c,d,sec); }
vec2 turn(vec2 p,float degrees_){
    float a=radians(degrees_);
    return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*p;
}
// Solve two bones about the elbow while keeping the grasp attached to its prop.
vec2 elbow(vec2 S,vec2 joint,vec2 W, vec2 A,vec2 B){
    vec2 d=B-A;float l=length(d);vec2 axis=d/l;
    float a=length(joint-S),b=length(joint-W);
    float h=(a*a-b*b+l*l)/(2.0*l);
    float side=sign(dot(joint-S,vec2(S.y-W.y,W.x-S.x)));
    return A+h*axis+side*sqrt(max(a*a-h*h,0.0))*vec2(-axis.y,axis.x);
}
vec2 bone(vec2 p,vec2 a,vec2 b,vec2 u,vec2 v){
    vec2 d=normalize(b-a), e=normalize(v-u);
    float c=dot(d,e),s=d.x*e.y-d.y*e.x;
    return u+mat2(vec2(c,s),vec2(-s,c))*(p-a);
}
float response(vec4 data, float t) {
    // Hermite interpolation through four progressively softer spring joints.
    float a=clamp(t,0.0,1.0)*4.0;
    int j=min(3,int(a));
    float l=a-float(j);
    float v=j==0?0.0:data[j-1], w=data[j];
    float left=j<2?0.0:data[j-2], right=j==3?w:data[j+1];
    return mix(v,w,l*l*(3.0-2.0*l))+0.5*l*(1.0-l)*((1.0-l)*(w-left)-l*(right-v));
}

const vec2 neck=vec2(471,254);
const vec2 waist=vec2(443,551);
const vec2 S=vec2(368,344);
const vec2 HINGE=vec2(244,424);
const vec2 ALT_ELBOW=vec2(267,442);
const vec2 W=vec2(294,272);
const vec2 H=vec2(184,304);
const vec2 finger=vec2(380,186);
const vec2 S2=vec2(584,346);
const vec2 E2=vec2(658,547);
const vec2 W2=vec2(715,682);
float reach(){return hold(2.38,3.54,5.61,6.83);}
float rollHand(){return hold(2.73,3.21,5.91,6.4);}
float closeHand(){return hold(2.03,2.60,6.86,7.56);}
float invite(){return pulseSnap(1.575,0.115);}
float shiftGlove(){return hold(2.79,3.10,6.00,6.31);}
float swapFist(){return hold(2.115,2.488,6.965,7.40);}
vec2 hipAt(vec2 p){return waist+stance.xy+turn(p-waist,stance.z);}
vec2 chest(vec2 p){
    return waist+stance.xy+ribs.xy+turn(p-waist,stance.w);
}
vec2 skull(vec2 p){return neck+chin.xy+turn(p-neck,ribs.z);}
vec2 leg(vec2 p,bool left){
    vec2 h=left?vec2(378,671):vec2(524,671);
    vec2 k=left?vec2(327,986):vec2(553,986);
    vec2 a=left?vec2(233,1290):vec2(603,1290);
    vec2 h2=hipAt(h);
    // In the plane of this drawing a knee also bends in depth.
    vec2 ideal=elbow(h,k,a,h2,a);
    vec2 hinge=k+(h2-h)*0.54;
    vec2 k2=mix(hinge,ideal,0.27)+vec2(2.6*chin.w-2.2*chin.z,1.1*chin.z);
    vec2 thigh=bone(p,h,k,h2,k2)+(k2-bone(k,h,k,h2,k2))*clamp((p.y-h.y)/(k.y-h.y),0.0,1.0);
    vec2 shin=bone(p,a,k,a,k2)+(k2-bone(k,a,k,a,k2))*clamp((a.y-p.y)/(a.y-k.y),0.0,1.0);
    vec2 knee=mix(thigh,shin,ease(922.0,1051.0,p.y));
    return mix(knee,p,ease(1195.0,1280.0,p.y));
}
vec2 shoulder(vec2 p){
    return chest(p)+vec2(-2.3*ribs.w, (p.x-471.0)*ribs.w*0.01745);
}
// The pivot is inside the elbow under the folds, 64 px below the old sleeve opening.
float armBlend(){return hold(2.42,3.54,5.63,6.83);}
float glassesAngle(){return ribs.z+1.6*beat(3.0,0.3);}
vec2 rimTarget(){return skull(finger)+turn(W-finger,glassesAngle());}
vec2 socket(){
    vec2 a=shoulder(S);
    vec2 b=rimTarget();
    vec2 c=elbow(S,HINGE,W,a,b);
    // Interpolate angles to preserve shoulder length. Lead the wrist by a few beats.
    float sweep=hold(2.38,3.27,5.72,6.83);
    float start=degrees(atan((c-a).y,(c-a).x)-atan((HINGE-S).y,(HINGE-S).x));
    float load=-5.4-0.8*chin.z+6.6*hold(3.12,3.49,4.4,5.55)-4.5*invite();
    return a+turn(HINGE-S,mix(start,load,sweep));
}
vec2 wrist(){
    vec2 a=shoulder(S);
    vec2 b=rimTarget();
    vec2 c=elbow(S,HINGE,W,a,b);
    vec2 k=socket();
    vec2 v=W-HINGE;
    float angle=degrees(atan((b-c).y,(b-c).x)-atan(v.y,v.x));
    float sweep=-49.2-0.93*chin.z+-6.75*invite()+5.0*hold(3.10,3.49,3.50,3.58)+3.0*hold(4.115,4.55,4.69,5.25)-2.35*accent(3.40,0.17)-2.26*accent(5.89,0.18);
    float u=armBlend();
    return k+turn(v,mix(angle,sweep,u)-3.4*accent(2.91,0.17)*u);
}
// Every vertex is registered to both drawings. First align the forearm bones,
// then interpolate their local contours. The cuff rolls with the same segment.
vec2 pairedArm(vec2 pa,vec2 pb){
    vec2 w=wrist(),e=socket();
    vec2 a=bone(pa,W,HINGE,w,e);
    vec2 b=w+(bone(pb,H,ALT_ELBOW,w,e)-w)*length(W-HINGE)/length(H-ALT_ELBOW);
    return mix(a,b,armBlend());
}
vec2 sleeve(vec2 p){
    vec2 a=shoulder(S);
    vec2 e=socket();
    vec2 raised=bone(p,HINGE,S,e,a);
    float join=ease(276.0,319.0,p.x);
    return mix(raised,shoulder(p),join);
}
vec2 lower(vec2 p){
    float f=closeHand();
    float a=stance.w+ribs.w-0.8*chin.z-3.8*f+1.4*beat(2.0,0.5);
    float b=stance.w+2.3*beat(3.0,0.4)+9.3*f+1.5*invite();
    vec2 q=shoulder(S2);
    vec2 k=q+turn(E2-S2,a);
    vec2 w=k+turn(W2-E2,b);
    vec2 arm=mix(q+turn(p-S2,a),k+turn(p-E2,b),ease(476.0,580.0,p.y));
    float hanging=1.5*beat(3.0,0.6)+4.8*f+1.7*accent(2.55,0.18);
    return mix(arm,w+turn(p-W2,b+hanging),ease(640.0,695.0,p.y));
}
vec2 beckon(vec2 p){
    // Trim projected length along the three phalanges. Keep the knuckle width and palm.
    float c=invite();
    float open=hold(3.10,3.54,5.56,6.00);
    vec2 m=vec2(117,260), k=vec2(105,226), d=vec2(114,199);
    float a=(-4.4+3.1*c)*open;
    float b=(-21.0+62.0*c)*open;
    float j=(-10.0+31.0*(hold(3.76,4.06,4.16,4.46)+hold(4.70,4.99,5.13,5.55)))*open;
    vec2 tip=d+turn(p-d,j);
    tip=mix(p,tip,ease(211.0,187.0,p.y));
    vec2 mid=k+turn(tip-k,b);
    vec2 q=mix(tip,mid,ease(242.0,210.0,p.y));
    float isIndex=ease(129.0,121.5,p.x-0.12*(p.y-245.0))+ease(227.0,217.0,p.y);
    q=turn(q-m,a);
    float distal=ease(253.0,214.0,p.y);
    q*=mix(vec2(1.0,0.87),vec2(0.86,0.77),distal);
    return mix(p,m+q,clamp(isIndex,0.0,1.0)*ease(266.0,244.0,p.y));
}
float palmAngle(){
    float follow=hold(2.42,3.57,5.72,6.83);
    float readjust=10.4*hold(3.14,3.49,3.50,3.56)-16.5*invite()+4.0*accent(3.83,0.13)-8.6*hold(4.24,4.66,4.89,5.59);
    return mix(glassesAngle(),-50.0+readjust,follow)-17.7*rollHand();
}
vec2 raised(vec2 p,int layer){
    vec2 w=wrist();
    if(layer==1)return bone(p,W,HINGE,w,socket());
    if(layer==3)return w+turn((beckon(p)-H)*0.971,palmAngle()+68.6);
    return w+turn(p-W,palmAngle());
}
vec2 pairedHand(vec2 pa,vec2 pb){
    // Align in wrist-local coordinates before turning the palm. The live curl starts
    // after the roll is complete. Hold its neutral silhouette for the transition.
    float k=shiftGlove();
    vec2 m=vec2(117,260);
    float distal=ease(253.0,214.0,pb.y);
    float weight=clamp(ease(129.0,121.5,pb.x-0.12*(pb.y-245.0))+ease(227.0,217.0,pb.y),0.0,1.0)*ease(266.0,244.0,pb.y);
    vec2 q=mix(pb,m+(pb-m)*mix(vec2(1.0,0.87),vec2(0.86,0.77),distal),weight);
    vec2 b=turn((q-H)*0.971,68.6);
    return wrist()+turn(mix(pa-W,b,k),palmAngle());
}
vec2 snapHand(vec2 p,int layer){
    float shut=ease(1.516,1.569,clock);
    float grip=shut-0.055*ease(1.585,1.76,clock);
    float settle=hold(4.36,4.93,5.41,5.92);
    float roll=1.-hold(3.10,3.32,5.77,6.00);
    vec2 k=vec2(126,265);
    vec2 mid=vec2(130,242);
    vec2 tip=vec2(146,228);
    vec2 a=p;
    if(layer==9){
        // The pad slips off the thumb. Proximal and middle joint rotate separately.
        a=mix(a,tip+turn(a-tip,21.0*ease(1.533,1.58,clock)),ease(142.0,153.0,p.x));
        a=mix(a,mid+turn(a-mid,49.0*ease(1.522,1.58,clock)),ease(251.0,237.0,p.y));
        a=k+turn(a-k,43.0*grip);
    }else{
        float thumb=ease(144.0,161.0,p.x)*ease(279.0,234.0,p.y);
        float index=ease(133.0,110.0,p.x)*ease(249.0,227.0,p.y);
        a=mix(a,vec2(178,268)+turn(a-vec2(178,268),17.0*grip+3.0*invite()-27.0*roll),thumb);
        a=mix(a,vec2(132,244)+turn(a-vec2(132,244),-18.0*grip+31.0*settle+7.0*invite()+(42.+18.*grip)*roll),index);
    }
    a.y+=10.*ease(253.,218.,p.y)*ease(154.,163.,p.x)*roll;
    if(layer==9)a.x+=2.8*ease(134.0,157.0,p.x)*(1.0-shut);
    vec2 d=a-vec2(182.0,305.0);
    return wrist()+turn(d*0.963,palmAngle()+68.6);
}
vec2 place(vec2 p,int layer){
    if(layer==3||layer==9)return snapHand(p,layer);
    if(layer==1||layer==2||layer==3)return raised(p,layer);
    if(layer==4)return sleeve(p);
    // Three staggered grips cross in depth. The incoming art paints the concealed knuckles.
    if(layer==7){
        float f=hold(2.14,2.50,7.00,7.40);
        vec2 q=p;
        q.x+=f*(-14.8*ease(729.0,767.0,p.y)+8.0*ease(768.0,804.0,p.y));
        q.y-=f*max(0.0,p.y-748.0)*0.49;
        return lower(q);
    }
    if(layer==8){
        float f=hold(1.99,2.34,7.19,7.60);
        vec2 q=p;
        q.y-=f*max(0.0,p.y-746.0)*0.62;
        q.x+=f*(9.0-0.28*(p.x-701.0));
        return lower(q);
    }
    if(layer==5){
        float f=hold(2.055,2.455,7.075,7.51);
        vec2 q=p;
        float knuckle=ease(713.0,772.0,p.y);
        float distal=ease(776.0,841.0,p.y);
        q.x+=f*(-11.8*knuckle+8.8*distal);
        q.y-=f*max(p.y-760.0,0.0)*0.685;
        return lower(q);
    }
    if(layer==6){
        vec2 q=p-vec2(13.0,1.0);
        // Foreshortened fist turns to show its back and settles just past full closure.
        float wrap=1.0-hold(2.22,2.60,6.89,7.285);
        q+=vec2(6.6*ease(733.0,684.0,q.x),8.0)*wrap*ease(706.0,780.0,q.y);
        float squeeze=accent(2.59,0.14)+0.45*invite();
        q+=vec2(-(q.x-714.0)*0.03,-2.5)*squeeze*ease(721.0,771.0,q.y);
        return lower(q);
    }
    vec2 body=hipAt(p);
    if(p.y>614.0){
        vec2 legs=mix(leg(p,true),leg(p,false),ease(421.0,480.0,p.x));
        body=mix(body,legs,ease(621.0,803.0,p.y));
    }
    if(p.y<610.0){
        vec2 top=chest(p);
        top+=vec2((p.x-437.0)*0.026,-2.7)*chin.z*windowed(310.0,381.0,409.0,503.0,p.y)*windowed(316.0,359.0,514.0,572.0,p.x);
        body=mix(body,top,ease(604.0,371.0,p.y));
        float hem=windowed(402.0,516.0,551.0,598.0,p.y);
        float t=(p.y-345.0)/213.0;
        body+=vec2(response(sashX,t),response(sashY,t))*hem*ease(378.0,324.0,p.x);
        body+=vec2(-0.49*response(sashX,t)+trims.z,0.44*response(sashY,t)+trims.w)*windowed(527.0,567.0,594.0,618.0,p.x)*windowed(408.0,540.0,562.0,610.0,p.y);
        if(p.x<356.0 && p.y>286.0 && p.y<449.0)body=mix(body,shoulder(p),windowed(286.0,318.0,419.0,448.0,p.y)*ease(356.0,328.0,p.x));
        float right=ease(555.0,593.0,p.x-0.16*(p.y-344.0))*ease(266.0,321.0,p.y);
        body=mix(body,lower(p),right);
        if(p.y<320.0){
            vec2 head=skull(p);
            float back=(p.x-515.0+0.13*(p.y-140.0))/157.0;
            float flow=ease(44.0,124.0,p.y)*ease(286.0,223.0,p.y);
            head+=vec2(response(bobX,back),response(bobY,back))*flow;
            float side=windowed(473.0,493.0,511.0,532.0,p.x);
            float v=(p.y-141.0)/131.0;
            head+=vec2(response(lockX,v),response(lockY,v))*side;
            head+=0.71*trims.xy*windowed(382.0,399.0,416.0,437.0,p.x)*ease(202.0,260.0,p.y);
            float mask=ease(311.0,226.0,p.y);
            body=mix(body,head,max(mask,ease(552.0,651.0,p.x)*ease(305.0,240.0,p.y)));
        }
    }
    if(p.y>=591.0&&p.y<723.0&&p.x>624.0)body=mix(body,lower(p),ease(624.0,642.0,p.x)*ease(591.0,609.0,p.y));
    return body;
}
