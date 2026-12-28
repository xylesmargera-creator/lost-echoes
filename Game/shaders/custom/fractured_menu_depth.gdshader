shader_type canvas_item;
render_mode unshaded;
uniform sampler2D distance_art: filter_linear_mipmap,repeat_disable;
uniform float angle;
uniform float recoil;
void fragment(){
    vec2 p=UV*vec2(1920.,1080.);
    vec2 x=p-vec2(1382.,487.);
    float r=length(x);
    float a=atan(x.y,x.x);
    float twist=.067*sin(angle+.6)+.06*recoil+.04*cos(2.*angle+r*.008);
    vec2 v=mat2(vec2(cos(twist),sin(twist)),vec2(-sin(twist),cos(twist)))*x;
    vec2 art=(vec2(1236.,412.)+v*(.76+.05*sin(angle)-.080*recoil))/vec2(1672.,941.);
    vec3 plate=texture(TEXTURE,UV*.94+vec2(.03)+vec2(.023*cos(angle),.019*sin(angle))).rgb;
    float ray=pow(max(0.,cos(a*8.+sin(5.*a)+r*.002-angle*2.)),8.);
    float heart=exp(-r*.0057);
    vec3 base=plate*vec3(.86,.87,.96)*(.86+.22*cos(a*3.+angle));
    vec3 depths=texture(distance_art,art).rgb;
    float d=1.-smoothstep(.0,340.,r);
    base=mix(base,depths,.19+d*.73);
    vec3 cold=vec3(.42,.64,.99);
    base+=heart*cold*(.117+.043*sin(2.*angle)+.086*ray)+cold*exp(-r*.057)*(.60+.25*cos(3.*angle));
    base+=vec3(.099,.002,.009)*(exp(-length(x+vec2(265.,225.))*.0038)+.73*exp(-length(x-vec2(175.,396.))*.004));
    base+=vec3(.022,.032,.066)*exp(-length(x+vec2(715.,-195.))*.003);
    base*=.87-.43*smoothstep(430.,1060.,r);
    COLOR=vec4(base,1.);
}