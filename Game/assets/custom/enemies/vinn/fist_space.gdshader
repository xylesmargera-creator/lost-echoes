shader_type canvas_item;
render_mode unshaded;

// The copy sits behind both bodies. Inverse-map the painted bridge into
// the closing gap, preserving the outer edges of the camera frustum.
uniform sampler2D bridge : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 viewport_size;
uniform vec2 origin;
uniform vec2 glove;
uniform vec2 rift;
uniform float rift_scale = 1.0;
uniform float shift;
uniform float phase;
uniform float pull;
uniform float strike;
uniform float time_after;
float bell(float x){return exp(-x*x);}
// Piecewise linear faults keep their corners while the lips of the tear
// move apart. Neither the growth nor the current changes the path per frame.
float key(float i){
    float h=fract(i*.1031);
    h*=h+33.33;
    return fract(h*(h+h))-.5;
}
float shard(float i){
    float k=floor(i);
    return mix(key(k),key(k+1.),fract(i));
}
float cut(float y){
    return -.46*y+112.*shard(y/88.+12.7)+47.*shard(y/31.+23.5)
            +16.*shard(y/9.+53.7)+4.*shard(y/3.2);
}
// Distance from a tapered side fracture. Each root is fixed to the main cut.
float fork_line(vec2 p,float at,vec2 span,float width,float reach,float opening){
    vec2 v=p-vec2(cut(at),at);
    float t=dot(v,span)/dot(span,span);
    if(t<=0. || t>=reach)return 999.;
    float across=dot(v,normalize(vec2(-span.y,span.x)));
    float kink=46.*shard(t*5.+at)+19.*shard(t*15.+at)+6.*shard(t*47.);
    float edge=abs(across+kink*smoothstep(0.,.16,t));
    return edge-(1.-t/reach)*width*opening;
}
void fragment(){
    vec2 p=SCREEN_UV*viewport_size;
    vec2 q=p-origin;
    vec2 rim=min(p,viewport_size-p);
    float edges=smoothstep(0.,88.,min(rim.x,rim.y));
    float span=max(glove.x-origin.x,80.);
    float x=q.x/span;
    float y=(p.y-mix(origin.y,glove.y,.5))/viewport_size.y;
    float h=bell(2.15*y);
    float extent=bell(1.46*(x-.5));
    float field=pull*extent*h;
    // The seams bow out above and below the pressure axis. As the available
    // length shrinks, more of the horizon is packed into the same few pixels.
    float fold=x+(.5-x)*.58*(1.-bell(3.2*y));
    float displacement=min(max(shift,0.),max(0.,origin.x*.72));
    float ramp=smoothstep(0.,max(origin.x,1.),p.x);
    float bend=ramp*(1.-smoothstep(-.12,1.,fold));
    vec2 lens=vec2(-displacement*bend*h,(.95+pull*.82)*q.y*field);
    float inward=abs(fold-.5);
    float bands=24.*inward+phase*12.+6.*y*y;
    float wave=sin(bands);
    lens+=field*vec2(19.*wave*sign(fold-.5)*smoothstep(.0,.13,inward),17.*sin(phase*9.+fold*8.)*y);
    float r=length(q);
    float front=(r-1780.*time_after)/53.;
    float crest=bell(front);
    lens+=strike*(62.*crest-21.*bell(front+1.65))*q/max(r,1.);
    float life=0.;
    float gap=999.;
    float side=0.;
    vec2 z=(p-rift)/rift_scale;
    float age=time_after;
    if(phase>=1.30 && age<1.30){
        // The fracture races out from the punch. Its ends seal first.
        float reach=smoothstep(-.025,.215,age)*(1.-smoothstep(.85,1.30,age));
        float taper=1.-smoothstep(.02,1.,abs(z.y)/(max(1.,reach)*(z.y<0.?480.:397.)));
        float open_amt=smoothstep(-.012,.145,age)*(1.-smoothstep(.68,1.25,age));
        float blink=exp(-abs(age-.117)*19.)+.47*exp(-abs(age-.364)*24.);
        life=smoothstep(-.01,.045,age)*(1.-smoothstep(1.02,1.30,age));
        float center=cut(z.y);
        float dx=z.x-center;
        side=sign(dx);
        float torn=taper*open_amt;
        float width=(65.+13.*blink+32.*shard(z.y/50.+10.)+11.*shard(z.y/13.))*torn;
        gap=abs(dx)-width+260.*(1.-smoothstep(0.,.035,taper));
        // Sample opposite sides of the actual stage at different offsets.
        // Leave a missing strip where the backdrop used to meet.
        float influence=torn*bell(dx/365.);
        lens+=vec2(-side*(width*.88+15.*influence),-side*influence*43.)*bell(dx/485.);
        lens+=vec2(-side*13.,6.)*influence*shard(z.y/18.+age*.92);
        float forks=smoothstep(.04,.31,age)*(1.-smoothstep(.76,1.16,age));
        if(forks>.002 && abs(z.x)<520.){
            gap=min(gap,fork_line(z,-112.,vec2(-312.,-133.),18.,forks,open_amt));
            gap=min(gap,fork_line(z,-187.,vec2(273.,-101.),11.,forks,open_amt));
            gap=min(gap,fork_line(z,  31.,vec2(-283.,  70.),20.,forks,open_amt));
            gap=min(gap,fork_line(z,  97.,vec2( 211., 214.),13.,forks,open_amt));
            gap=min(gap,fork_line(z, 173.,vec2(-196.,-37.),9.,forks,open_amt));
            gap=min(gap,fork_line(z,-256.,vec2(-90.,-160.),9.,forks,open_amt));
        }
    }
    // Use up the remaining border gradually, avoiding a strip of edge pixels.
    lens*=edges;
    vec2 room=max(vec2(1.),mix(p,viewport_size-p,step(vec2(0.),lens)));
    lens=room*tanh(lens/room);
    vec2 uv=SCREEN_UV+lens/viewport_size;
    vec2 split=(lens*.014+strike*crest*vec2(6.,1.))/viewport_size;
    vec3 col=texture(bridge,uv).rgb;
    col.r=texture(bridge,uv+split).r;
    col.b=texture(bridge,uv-split).b;
    float compression=field*(.36+.64*bell((fold-.5)*4.));
    float seams=pow(max(0.,wave),14.)*field*smoothstep(.03,.17,inward);
    col*=1.-field*vec3(.17,.61,.48)-.32*compression;
    col+=vec3(.73,.027,.063)*(.28*compression+.34*seams+.58*strike*crest);
    col+=vec3(.59,.045,.066)*bell(y*56.)*compression;
    col+=strike*bell(r/440.)*exp(-12.*time_after)*vec3(1.,.51,.39);
    if(life>.001 && gap<140.){
        float near_edge=abs(gap);
        float charge=.69+.31*shard(z.y*.045-19.*age)+.27*sin(z.y*.044+age*32.);
        float arc=bell((gap+9.+11.*shard(z.y/16.+age*6.))/1.32);
        float rim_light=bell(near_edge/3.5);
        float spill=bell(near_edge/26.);
        float ember=bell(near_edge/68.);
        float opacity=(1.-smoothstep(-1.,1.,gap))*life;
        vec3 void_color=vec3(.012,.002,.023)+vec3(.17,.001,.02)*spill;
        void_color+=vec3(.43,.002,.028)*arc*max(.0,charge);
        col=mix(col,void_color,opacity);
        col+=life*vec3(.92,.006,.053)*(.17*ember+.42*spill+rim_light);
        col+=life*vec3(1.,.51,.31)*bell((gap+1.4*side)/1.26)*charge;
    }
    COLOR=vec4(col,1.);
}
