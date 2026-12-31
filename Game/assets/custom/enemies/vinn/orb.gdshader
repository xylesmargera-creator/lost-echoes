shader_type canvas_item;
render_mode unshaded;
uniform float sec;
uniform bool light_only;
float g(float x){return exp(-x*x);}
float hash1(vec2 p){
    vec3 q=fract(p.xyx*vec3(.1031,.11369,.13787));
    q+=dot(q,q.yzx+19.19);
    return fract((q.x+q.y)*q.z);
}
// Nearest two cells give a stationary, irregular web of compression faults.
// The depth of each shard changes in discrete steps while the centre stays fixed.
vec3 fracture(vec2 p){
    vec2 i=floor(p);
    vec2 f=fract(p);
    float d1=6.;
    float d2=6.;
    float seed=0.;
    for(int y=-1;y<=1;y++){
        for(int x=-1;x<=1;x++){
            vec2 k=vec2(float(x),float(y));
            float a=hash1(k+i);
            vec2 pos=k+.14+.72*vec2(a,hash1(k+i+vec2(16.81,31.12)))-f;
            float d=dot(pos,pos);
            if(d<d1){d2=d1;d1=d;seed=a;}
            else if(d<d2){d2=d;}
        }
    }
    return vec3(sqrt(d2)-sqrt(d1),seed,d1);
}
void fragment(){
    vec2 p=(UV-.5)*410.;
    float r=length(p);
    float f=sec*60.-92.;
    float spark=g((f-1.6)/1.3);
    float burst=g((f-70.)/1.26);
    float energy=smoothstep(.15,5.6,f)*(1.-smoothstep(68.,73.,f));
    float loadup=smoothstep(58.,69.,f);
    float hit=spark+burst;
    float frame=floor(f*.35);
    vec4 result=vec4(0.);
    if(light_only){
        float aura=(.32*energy+.26*loadup*energy)*g(r/68.)+hit*.51*g(r/64.);
        result=vec4(.98,.001,.04,aura);
    }else if(r<125.){
        float a=atan(p.y,p.x);
        vec2 n=p/max(r,.001);
        float pulse=hash1(vec2(frame,19.));
        vec3 cells=fracture(p*.085+vec2(.46,.13));
        float chunk=cells.y;
        float solid=smoothstep(.12,1.3,f-chunk*6.);
        // All fragments lock to the same radius. Nothing orbits the sphere.
        float radius=36.8-3.1*loadup+1.47*g((f-9.)/2.);
        float cr=radius*(.37+.63*smoothstep(.1,6.,f));
        float rel=r/max(cr,.1);
        float shell=1.-smoothstep(cr-.55,cr+.32,r);
        float split=1.-smoothstep(67.4+chunk*4.2,69.5+chunk*4.2,f);
        float cuts=cells.x;
        float line=g(cuts/(.026+.105*loadup+.024*pulse));
        float rim=g((r-cr+1.2)/1.46);
        float facing=.51+.49*dot(n,normalize(vec2(-.21,.97)));
        float base=pow(clamp(rel,0.,1.),3.75);
        float flash=step(.73,hash1(vec2(floor(chunk*73.),frame)));
        float shard=smoothstep(.45,.95,rel);
        float alive=energy*(1.-smoothstep(69.,73.,f));
        float tension=clamp(.19+.55*loadup+.51*flash,0.,1.);
        vec3 ruby=vec3(.96,.003,.055);
        vec3 core=vec3(.008,.003,.022);
        vec3 black=vec3(.018,.006,.033);
        vec3 col=black+base*vec3(.37,.001,.026)*(.5+facing);
        col+=ruby*shard*(.021+.085*chunk);
        col+=ruby*(line*.83*tension+g(cuts/.21)*.115)*smoothstep(.41,.89,rel);
        col+=ruby*rim*(.37+facing*.74+.39*loadup);
        col+=vec3(1.,.15,.095)*rim*line*.74;
        // An almost featureless inner mass. No spinning striations or liquid surface.
        col=mix(core,col,smoothstep(.40,.58,rel));
        float alpha=shell*solid*split*smoothstep(.05,1.,f);
        float corona=g((r-cr)/5.)*(.46+.33*facing)+g((r-cr)/14.)*.16;
        float heat=corona*alive;
        if(r>=cr-.24)col=mix(col,ruby,.91);
        alpha=max(alpha,heat*smoothstep(cr-.96,cr+1.,r));
        // A two-frame contact spark and an inward blackout at the end.
        float pin=g(r/10.)+g(p.y/.88)*g(p.x/41.)+g(p.x/.91)*g(p.y/31.);
        float crunch=burst*(1.-smoothstep(4.,24.,r));
        col=mix(col,vec3(1.,.72,.49),clamp(spark*pin,0.,1.));
        col=mix(col,core,crunch);
        alpha=max(alpha,max(spark*pin,crunch));
        result=vec4(col,clamp(alpha,0.,1.));
    }
    COLOR=result;
}
