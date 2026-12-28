shader_type canvas_item;
render_mode unshaded;
uniform float phase : hint_range(0.0,1.0);

float hash(vec2 p) {
    vec3 n=fract(vec3(p.xyx)*vec3(0.1031,0.11369,0.13787));
    n+=dot(n,n.yzx+19.19);
    return fract((n.x+n.y)*n.z);
}
float noise(vec2 p) {
    vec2 i=floor(p),f=fract(p);
    f=f*f*(3.0-2.0*f);
    return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),
        mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void fragment() {
    // Coordinates in card-local pixels, including space for fire around the silhouette.
    vec2 p=(UV-0.5)*vec2(456.,578.);
    float t=phase;
    vec2 uv=p/vec2(300.,422.);
    vec2 q=uv*vec2(6.3,3.8)+vec2(0.,t*7.);
    float swirl=noise(q*0.63+vec2(3.2,t*2.7));
    q.x+=1.36*swirl+sin(uv.y*8.+t*9.)*.4;
    float ink=noise(q)+.42*noise(q*2.3)+.19*noise(q*5.7);
    float v=smoothstep(.02,.48,t);
    float wake=smoothstep(.52,.96,t);
    float peak=exp(-pow(abs(t-.515)*18.,2.));
    float ramp=smoothstep(.01,.19,t)*(1.-smoothstep(.76,.985,t));
    vec2 edge=abs(p)-vec2(142.,201.);
    float crop=length(max(edge,vec2(0)))+min(max(edge.x,edge.y),0.)-14.;
    float d=1.-smoothstep(.0,4.,crop-ink*8.-peak*11.);
    float flow=uv.y+.21*uv.x+.28*(ink-.79)+.08*sin(4.5*uv.x+swirl*6.+t*18.);
    float front=flow+mix(-1.,1.,v);
    float back=flow+mix(1.,-1.,wake);
    float cover=smoothstep(-.012,.025,min(front,back))*d;
    float seam=abs(min(front,back));
    float burn=exp(-seam*20.);
    float tendril=pow(clamp(ink*.72,0.,1.),4.);
    float filigree=exp(-abs(ink-.92)*35.);
    float rim=exp(-abs(crop-5.)*.095);
    float flame=(1.-smoothstep(3.,72.,crop))*smoothstep(-10.,10.,crop)*ramp;
    vec3 violet=vec3(.46,.052,.91);
    vec3 hot=vec3(1.,.51,1.);
    vec3 core=vec3(.043,.008,.102)+violet*(.13+.81*tendril)+vec3(.45,.084,.67)*filigree;
    vec3 light=violet*(.66+ink*.82)+hot*(burn+peak*.72);
    float trace=burn*(1.-smoothstep(0.,44.,crop));
    float haze=flame*(.185+.73*tendril+.25*filigree);
    float flash=peak*exp(-abs(uv.y+.28*uv.x)*6.);
    float glow=max(trace,max(haze,rim*.9*ramp));
    vec3 c=mix(core,light,clamp(glow*1.52,0.,1.))+hot*peak*.45+vec3(1.,.89,1.)*flash;
    float alpha=max(cover,glow)*smoothstep(0.,.07,t)*(1.-smoothstep(.90,1.,t));
    COLOR=vec4(c,alpha*COLOR.a);
}
