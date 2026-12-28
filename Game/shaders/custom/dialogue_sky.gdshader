shader_type canvas_item;
render_mode unshaded;
uniform vec3 tint;
uniform float time;
uniform float light;
uniform bool portrait;
uniform float empty;

float rand(vec2 p) {
    vec3 v = fract(vec3(p.xyx)*vec3(.1031,.11369,.13787));
    v += dot(v,v.yzx + 33.33);
    return fract((v.x+v.z)*v.y);
}
float noise(vec2 p) {
    vec2 a=floor(p),f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(rand(a),rand(a+vec2(1.,0.)),f.x),
               mix(rand(a+vec2(0.,1.)),rand(a+1.),f.x),f.y);
}
float clouds(vec2 p) {
    mat2 m=mat2(vec2(1.70,1.12),vec2(-1.12,1.70));
    float a=noise(p)*.49;
    p=m*p;
    a+=noise(p)*.28;
    p=m*p;
    return a+.16*noise(p)+.07*noise(m*p);
}
void fragment(){
    vec2 uv=UV;
    vec2 edge=min(uv,1.-uv);
    float t=time;
    float rough=(rand(floor(FRAGCOORD.xy))-.5)*.009;
    vec3 c;
    float alpha;
    if (portrait) {
        vec2 q=uv-.5;
        float vign=smoothstep(.22,.65,length(q));
        float haze=clouds(uv*vec2(3.2,4.0)+vec2(t*.026,-t*.04)+7.);
        float ribbon=clouds(vec2(uv.x*3.1+t*.04,uv.y*4.6+uv.x*3.5+haze*2.7));
        float depth=exp(-4.9*dot(q,q));
        float mist=pow(clamp(.43*haze+.83*ribbon-.13,0.,1.),2.);
        vec3 hue=mix(tint*tint,vec3(.18,.24,.68),.2);
        c=vec3(.018,.021,.063)+depth*(vec3(.037,.053,.133)+hue*(.27+light*.12));
        c+=hue*mist*(.58+.46*empty)+tint*.11*pow(mist,2.)+vec3(.03,.07,.17)*haze;
        c*=1.-vign*.54;
        c+=tint*.08*exp(-abs(uv.y-.89)*14.)*(1.-vign);
        alpha=.993;
    } else {
        vec2 q=(uv-vec2(.08,.14))*vec2(3.55,1.52);
        float sky=exp(-dot(q,q));
        float far=pow(uv.x,4.);
        float haze=clouds(vec2(uv.x*6.2-t*.011,uv.y*1.8-uv.x*3.2)+12.);
        c=mix(vec3(.021,.027,.059),vec3(.042,.057,.107),pow(1.-uv.y,2.4));
        c+=sky*(.062+light*.052)*tint*tint;
        c+=far*(.030+.089*haze*haze)*mix(vec3(.21,.32,.78),tint,.65);
        c+=vec3(.014,.019,.04)*haze*haze;
        c+=tint*(.088*sky+.065)*exp(-edge.y*33.);
        c+=tint*exp(-uv.x*39.)*.046;
        alpha=.933+.025*sky-.05*far;
    }
    COLOR=vec4(c+rough,alpha)*COLOR;
}
