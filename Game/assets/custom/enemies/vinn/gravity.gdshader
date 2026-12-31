shader_type canvas_item;
render_mode unshaded,blend_add;
uniform vec2 foot;
uniform vec2 caster;
uniform float mag;
uniform float sec;
uniform float strike;
uniform float pull;
uniform float power;
uniform float release_wave;
uniform float progress;
float sq(float t){return t*t;}
float rnd(float x){return fract(sin(x*4.18113)*402.3817);}
float vapor(vec2 p,float t,float seed){
    float lane=floor(p.x);
    float h=rnd(lane*13.9+seed);
    float y=fract(p.y-t*(7.32+4.0*h)+5.4*h);
    float depth=exp(-sq((y-.51)/(.097+.083*h)));
    float x=exp(-sq((fract(p.x)-.5)/(.046+.057*h)));
    return x*depth*h;
}
void fragment(){
    vec2 xy=SCREEN_UV*vec2(1920,1080);
    vec2 p=(xy-foot)/mag;
    vec2 b=(xy-caster)/mag;
    float q=power+.30*pull+(.68+.32*progress)*strike;
    float x=p.x;
    float y=p.y;
    float ceiling=smoothstep(-407.,-152.,y);
    float floorMask=1.-smoothstep(-1.,18.,y);
    float above=ceiling*floorMask;
    float field=exp(-sq(x/(128.+26.*q)))*above;
    float vault=exp(-sq((b.x+10.)/142.)-sq((b.y+161.)/196.));
    float echo=exp(-sq(y/25.)-sq(x/260.));
    float density=exp(-sq(x/115.)-sq((y+85.)/182.))*above;
    float compress=field*q;
    float t=sec;
    vec3 col=vec3(0.);
    vec2 flow=vec2(x*(1.-.00028*y)+.72*sin(y*.021+t*3.),y);
    float grain=vapor(flow/vec2(6.7,167.),t,1.)+vapor(flow/vec2(8.9,245.),t*.83,33.)
               +.85*vapor(flow/vec2(5.3,124.),t*1.41,62.);
    float bed=exp(-sq(x/90.)-sq((y+122.)/182.))*above;
    float under=.15*field+.19*density+.082*bed;
    float inner=exp(-sq((abs(x)-78.)/44.))*above;
    col*=1.-.24*compress;
    // Reinforce the falling field near the body. Keep the ceiling fade and ground flash.
    float presence=1.+.22*exp(-sq(x/141.))*ceiling;
    col+=vec3(.98,.004,.058)*q*(under+inner*.071+grain*field*.59)*presence;
    col+=vec3(1.,.092,.075)*grain*compress*.26*presence;
    float halo=exp(-sq(x/170.)-sq(y/9.));
    col+=vec3(.96,.017,.041)*(echo*.17+halo*.35)*q;
    col+=vec3(1.,.113,.092)*exp(-sq(y/2.5))*exp(-sq(x/235.))*strike*.73;
    col+=vec3(.31,.09,.13)*strike*field*.53;
    col+=vec3(.15,.16,.19)*release_wave*field;
    float mask=(1.-smoothstep(148.,320.,abs(x)))*smoothstep(-474.,-308.,y)*(1.-smoothstep(18.,68.,y));
    COLOR=vec4(col,mask);
}
