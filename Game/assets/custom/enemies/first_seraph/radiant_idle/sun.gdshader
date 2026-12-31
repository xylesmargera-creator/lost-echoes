shader_type canvas_item;
render_mode unshaded;
uniform int piece;
uniform sampler2D hand_mask:filter_linear_mipmap;
varying vec4 item_tint;
uniform sampler2D matte:filter_linear_mipmap;
uniform float phase;
uniform vec4 cloth;
uniform float wind;
uniform float breath;
uniform float nod;
uniform float wrist;
uniform float power;
uniform vec2 shoulder;
uniform vec4 span;
uniform vec3 flap;
varying vec2 bind_pos;
varying float margin;
float gate(float a,float b,float x){return smoothstep(0.,1.,(x-a)/(b-a));}
vec2 rotate_at(vec2 p,vec2 c,float a){
    float ca=cos(a),sa=sin(a);
    return c+mat2(vec2(ca,sa),vec2(-sa,ca))*(p-c);
}
vec2 wing(vec2 p){
    vec2 root=vec2(768.,389.);
    float side=piece<3 ? -1. : 1.;
    int j=piece%3;
    vec2 offset=vec2(abs(p.x-root.x),p.y-root.y);
    // Two joined spans fold about the shoulder, then the wrist sweeps back.
    // Rotations in three dimensions foreshorten the visible outer plane.
    vec2 axis=normalize(vec2(1.,j==0 ? -.48 : j==1 ? .09 : .63));
    float l=max(dot(offset,axis),0.);
    float f=clamp(l/741.,0.,1.);
    float late=clamp((l-256.)/443.,0.,1.);
    float bend=flap.y*smoothstep(0.,1.,late);
    float curl=flap.z*gate(275.,732.,l);
    vec2 elbow=axis*285.;
    vec2 q=rotate_at(offset,elbow,bend);
    float yaw=span.x+span.y*late;
    float depth=q.x*sin(yaw);
    q.x*=cos(yaw);
    q.y+=curl+depth*span.z+f*f*4.*sin(phase*8.+side*1.1);
    q=rotate_at(q,vec2(0.),flap.x);
    q.x*=side;
    return root+shoulder+q;
}
// No scaling on the breastplate, pauldron, helm, gem or exposed glove.
// Breath turns the whole cuirass about the waist. The sash absorbs the
// remaining travel only below its solid buckle.
vec2 bearing(vec2 p){
    return rotate_at(p,vec2(680.,458.),-.013*breath+.007*sin(phase*2.))+shoulder;
}
vec2 drape(vec2 p){
    float cloth_end=gate(446.,559.,p.y);
    float lock=gate(647.,565.,p.x)*gate(559.,433.,p.y);
    vec2 q=rotate_at(p,vec2(630.,388.),wrist*lock);
    q.x+=cloth_end*lock*cloth.x*.076;
    return mix(bearing(q),q,gate(475.,593.,p.y));
}
vec2 torso(vec2 p){
    float helm=gate(338.,298.,p.y)*gate(655.,699.,p.x)*gate(839.,788.,p.x);
    vec2 head=rotate_at(p,vec2(736.,322.),nod*helm);
    vec2 q=mix(bearing(head),p,gate(478.,593.,p.y));
    float right=gate(909.,1180.,p.x);
    float longcloth=gate(529.,942.,p.y)*gate(802.,968.,p.x);
    float left=gate(608.,479.,p.x)*gate(602.,891.,p.y);
    float ribbon=gate(440.,561.,p.y)*gate(675.,525.,p.y)*gate(878.,1070.,p.x);
    float low=gate(537.,856.,p.y);
    float trailing=gate(806.,925.,p.x);
    float hem=left*cloth.z*.64+longcloth*(.46*cloth.z+6.6*sin(phase*4.-p.y*.006));
    q.x+=hem+low*3.4*wind;
    q.y+=right*(cloth.w*.85+5.4*sin(phase*4.-p.x*.009))+ribbon*cloth.z*.44+left*cloth.w*.48;
    q.x+=trailing*gate(623.,932.,p.y)*4.3*sin(phase*2.-.72);
    return q;
}
void vertex(){
    bind_pos=VERTEX;
    item_tint=COLOR;
    margin=UV.x;
    UV=VERTEX/vec2(1536.,1024.);
    if(piece<6){VERTEX=wing(VERTEX);}
    else if(piece==6){VERTEX=torso(VERTEX);}
    else if(piece==9){
        // Move the open fingers, cuff and visible arm as one rigid drawing.
        vec2 p=rotate_at(VERTEX,vec2(529.,412.),wrist*.44);
        VERTEX=bearing(rotate_at(p,vec2(630.,388.),wrist));
    }
    else if(piece==8 || piece==11){VERTEX=drape(VERTEX);}
    else{
        vec2 p=VERTEX;
        VERTEX=rotate_at(p,vec2(786.,124.),.044*sin(phase*2.))+vec2(2.8*sin(phase*2.),-11.+5.*sin(phase*4.-1.)-4.*breath);
    }
}
float twinkle(float p){return pow(max(0.,cos(p)),27.);}
void fragment(){
    vec2 p=bind_pos;
    vec4 c=texture(TEXTURE,UV);
    vec3 col=c.rgb;
    float a=smoothstep(.03,.93,c.a);
    float luminous=0.;
    if(piece<6){
        float t=length(p-vec2(768.,389.));
        float radial=phase*4.-t*.0068+float(piece%3)*.51;
        float shine=twinkle(radial*1.0-.12);
        float lash=cos(radial*2.+p.y*.058+.64*sin(p.x*.035));
        float hot=clamp((col.g-.5)*2.,0.,1.);
        col=mix(vec3(.99,.48,.04),vec3(1.,.959,.53),hot);
        col=mix(col,vec3(1.,1.,.98),smoothstep(.41,.94,c.b));
        col=mix(col,vec3(1.,.99,.93),(.18+.51*shine+.1*lash)*hot);
        float bloom=textureLod(TEXTURE,UV,4.7).a;
        float mist=textureLod(TEXTURE,UV,5.6).a;
        float ray=exp(-abs(fract(radial/6.2831853+.175)-.5)*15.);
        luminous=(.52*bloom+.18*mist)*(.36+.45*shine+.5*ray);
        col+=vec3(.11,.057,.004)*ray;
        col=mix(col,vec3(1.,.966,.66),min(.18,hot*.2));
        col=mix(vec3(1.,.51,.045),col,smoothstep(.018,.28,c.a));
        a=max(clamp(c.a*(.92+.19*shine),0.,1.)*smoothstep(.035,.31,c.a),luminous*smoothstep(.003,.101,c.a));
        // Keep the feathered outer glow completely clear at the cut.
        float diffuse=(bloom*.52+mist*.21)*(.74+shine*.62+power*.22);
        float falloff=smoothstep(.03,.44,margin)*smoothstep(0.,19.,min(min(p.y,1024.-p.y),min(p.x,1536.-p.x)));
        col=mix(vec3(1.,.604,.117),col,smoothstep(.06,.79,c.a));
        a=max(a,diffuse*falloff);
        a*=gate(15.,70.,abs(p.x-768.));
    }else if(piece!=7){
        float m=texture(matte,UV).r;
        a=m*smoothstep(.08,.81,c.a);
        if(piece==8){
            // Hidden overlap. Continue the existing inner cuff edge only
            // under the moving leather. Project a faint contact shadow onto it.
            vec2 wh=vec2(1536.,1024.);
            float margin_in=texture(hand_mask,UV).r;
            if(margin_in>.0 && p.x<535. && p.y<436.){
                float along=clamp((p.x-497.)/35.,0.,1.);
                float edge=405.+27.*along;
                vec2 patch=vec2(max(500.,p.x),edge+2.+abs(p.y-edge)*.23);
                vec3 under=textureLod(TEXTURE,patch/wh,0.).rgb;
                float shade=gate(385.,431.,p.y);
                col=mix(col,under*(.52+.48*shade),margin_in);
                a*=gate(384.,403.,p.y);
            }
            vec2 cast=rotate_at(p-vec2(1.,4.),vec2(529.,412.),-wrist*.44);
            float shadow=textureLod(hand_mask,cast/wh,2.4).r;
            col*=1.-shadow*.21;
        }
        float gold=smoothstep(.22,.6,c.r-c.b)*smoothstep(.56,.88,c.r);
        float sweep=twinkle(phase*2.-p.y*.004-p.x*.002+.1);
        col+=vec3(.25,.135,.053)*gold*sweep;
        col+=vec3(.06,.046,.023)*power*smoothstep(.22,.92,c.r);
    }else{
        vec2 w=p-vec2(786.,124.);
        float r=length(w);
        float mask=max(1.-smoothstep(66.,92.,r),max(gate(13.,3.,abs(w.x)),gate(19.,5.,abs(w.y))));
        mask=max(mask,gate(20.,6.,abs(abs(w.x)-81.))*gate(54.,30.,abs(w.y)));
        mask*=gate(163.,134.,abs(w.x))*gate(107.,82.,abs(w.y));
        a=c.a*mask;
        col=mix(vec3(1.,.58,.08),col,smoothstep(.18,.79,c.a));
        float arc=atan(w.y,w.x+.001);
        col+=vec3(.26,.17,.04)*(power+twinkle(arc*6.+phase*6.)*gate(59.,37.,r));
    }
    COLOR=vec4(col,clamp(a,0.,1.))*item_tint;
}