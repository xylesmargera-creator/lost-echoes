shader_type canvas_item;
render_mode unshaded;
#include "res://assets/custom/enemies/vinn/rig.gdshaderinc"
uniform sampler2D shut : filter_linear_mipmap,repeat_disable;
uniform sampler2D other_arm : filter_linear_mipmap,repeat_disable;
varying vec2 master_uv;
void vertex(){
    master_uv=VERTEX/vec2(1037.0,1516.0);
    if(piece==1)VERTEX=pairedArm(VERTEX,UV*vec2(1037.0,1516.0));
    else if(piece==2)VERTEX=pairedHand(VERTEX,UV*vec2(1037.0,1516.0));
    else VERTEX=place(VERTEX,piece);
}
float blink(float at){
    return hold(at-0.091,at-0.014,at+0.042,at+0.177);
}
void fragment(){
    vec2 p=UV*vec2(1037.0,1516.0);
    vec4 ink=texture(TEXTURE,UV);
    if(piece==1 || piece==2){
        vec4 a=texture(TEXTURE,master_uv);
        vec4 b=texture(other_arm,UV);
        float k=piece==1?armBlend():shiftGlove();
        // Cross the registered row first. Mix premultiplied colours only inside ink.
        float paint=smoothstep(0.23,0.78,k);
        float cov=mix(a.a,b.a,paint);
        ink.rgb=mix(a.rgb*a.a,b.rgb*b.a,paint)/max(0.00001,cov);
        if(piece==2){
            // Preserve a single set of fold lines at every intermediate orientation.
            float frontier=0.46+0.07*clamp((p.y-217.0)/90.0,0.0,1.0)-0.055*clamp((p.x-110.0)/82.0,0.0,1.0);
            float roll=smoothstep(frontier-0.032,frontier+0.032,k);
            ink.rgb=mix(ink.rgb,mix(a.rgb,b.rgb,roll),smoothstep(0.65,0.98,min(a.a,b.a)));
        }
        // The contour travels between the drawings. Use the filtered coverage as a
        // distance estimate near mismatched edges so there is only one solid outline.
        float edge=mix(textureLod(TEXTURE,master_uv,2.4).a,textureLod(other_arm,UV,2.4).a,paint);
        float weight=smoothstep(0.0,0.21,paint)*(1.0-smoothstep(0.79,1.0,paint));
        float av=cov*0.16+edge*0.84;
        ink.a=mix(cov,smoothstep(0.37,0.56,av),weight);
        ink.rgb*=1.0-weight*(1.0-smoothstep(0.47,0.67,av))*0.25;
    }
    if(piece==0 && p.x>370.0 && p.x<471.0 && p.y>144.0 && p.y<211.0){
        float lid=blink(1.34)+blink(3.29)+blink(6.88)+blink(9.71)+0.88*blink(10.03);
        bool nearEye=p.x>414.0;
        vec2 d=nearEye?p-vec2(440.0,174.0):p-vec2(401.0,191.0);
        float y=d.y+(nearEye?0.381:0.31)*d.x;
        float bounds=nearEye?windowed(-19.0,-14.5,13.3,17.1,d.x)*windowed(-10.8,-7.2,9.3,12.7,y):windowed(-11.0,-6.2,2.1,5.0,d.x)*windowed(-8.1,-5.4,6.7,9.8,y);
        vec2 offset=nearEye?vec2(1.5,0.2):vec2(1.9,-0.5);
        // Keep the frame of the glasses on the original plate. Reveal the painted shut lid from above.
        vec4 closed=texture(shut,UV+offset/vec2(1037.0,1516.0));
        float ly=mix(-11.0,6.0,lid);
        float w=clamp(smoothstep(0.0,0.27,lid)*(1.0-smoothstep(ly-1.6,ly+2.6,y))+smoothstep(0.67,1.0,lid),0.0,1.0);
        ink.rgb=mix(ink.rgb,closed.rgb,w*bounds);
        float stroke=exp(-pow(abs(y-ly)*0.811,2.0))*windowed(0.01,0.3,0.75,1.0,lid);
        ink.rgb=mix(ink.rgb,vec3(0.115,0.067,0.091),stroke*bounds);
        float gleam=hold(1.09,1.26,1.32,1.57)+hold(6.73,6.92,7.00,7.28);
        float rnd=sec<3.0?(sec-1.09)/0.48:(sec-6.73)/0.55;
        float r=p.x+0.48*(p.y-178.0)-(372.0+106.0*rnd);
        float glass=nearEye?windowed(-22.0,-16.0,14.0,18.0,d.x)*windowed(-13.0,-9.0,12.0,15.0,y):bounds;
        ink.rgb+=vec3(0.61,0.68,0.79)*gleam*glass*(0.6*exp(-abs(r)*0.17)+0.25*exp(-abs(r+9.0)*0.7));
    }
    if(piece==2)ink.a*=1.0-step(0.99999,shiftGlove());
    if(piece==3||piece==9)ink.a*=step(0.99999,shiftGlove());
    if(piece==5){
        float rise=0.25*ease(753.0,701.0,p.x)+0.27*ease(732.0,812.0,p.y);
        ink.a*=1.0-smoothstep(0.28+rise,0.48+rise,swapFist());
    }
    if(piece==6){
        float rise=0.25*ease(725.0,792.0,p.y)+0.49*ease(753.0,697.0,p.x);
        ink.a*=smoothstep(rise,rise+0.24,swapFist());
    }
    if(piece==7)ink.a*=1.0-smoothstep(0.76,0.977,swapFist());
    if(piece==8)ink.a*=1.0-smoothstep(0.55,0.82,swapFist());
    float pulse=hold(3.535,3.77,4.61,4.80);
    float glitter=pulseSnap(1.58,0.077)+pulseSnap(2.71,0.065);
    float side=1.0-smoothstep(310.0,630.0,p.x);
    float gleamLight=(0.17*pulse+0.29*glitter)*side*ease(694.0,140.0,p.y);
    ink.rgb+=vec3(1.0,0.057,0.044)*gleamLight*(0.6+0.53*ink.r);
    COLOR=ink;
}
