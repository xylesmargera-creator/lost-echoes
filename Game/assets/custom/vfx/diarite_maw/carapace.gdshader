shader_type canvas_item;
render_mode unshaded;
uniform vec2 size_px;
uniform vec2 mouth;
uniform float time_s;
uniform float rest;
uniform float breath;
uniform float flex;
uniform float bend;
uniform float bite;
uniform float charge;
uniform float kick;
uniform float collapse;
uniform float rush;
uniform float floor_px=6000.;
uniform float idle_mix;
uniform float wheel;
varying float layer;
varying vec2 local_px;
uniform float heat;
uniform float upright;
varying vec2 joint_uv;
varying float floor_y;
varying vec4 tint;

vec2 swivel(vec2 p,vec2 origin,float a){
    vec2 d=p-origin;
    return origin + vec2(cos(a)*d.x-sin(a)*d.y,sin(a)*d.x+cos(a)*d.y);
}

void vertex(){
    vec2 p=VERTEX;
    tint=COLOR;
    // Each layer has the original UVs plus an even offset. Rotate the
    // cutouts in object space before applying the common head transforms.
    layer=floor(UV.x*.5);
    joint_uv=UV-vec2(layer*2.,0.);
    if(layer>1.5 && mod(layer,2.)>.5) p=swivel(p,vec2(181.,302.),wheel);
    else if(layer>1.5) p=swivel(p,vec2(172.,302.),wheel);
    local_px=p;
    if(rest>.5){
        // The large outer tooth ring and forehead travel as one solid body.
        // Overlap the three joints where adjacent black basalt plates cross.
        vec2 q=p;
        float skull=(1.-smoothstep(320.,456.,q.x-.03*(q.y-250.)))*(1.-smoothstep(465.,574.,q.y));
        float nape=max(skull,1.-smoothstep(666.,845.,q.x+q.y));
        float waist=max(nape,1.-smoothstep(458.,586.,q.y));
        p=swivel(p,vec2(306.,234.),bite*skull*idle_mix);
        p=swivel(p,vec2(431.,304.),bend*nape*idle_mix);
        p=swivel(p,vec2(512.,530.),flex*waist*idle_mix);
        VERTEX=p;
    }
    floor_y=(MODEL_MATRIX*vec4(p,0.,1.)).y;
}
void fragment(){
    vec2 p=joint_uv*size_px;
    vec4 ink=texture(TEXTURE,joint_uv);
    float a=ink.a<.03?0.:(ink.a>.97?1.:ink.a);
    if(floor_y>floor_px || a<.002) discard;
    vec3 outc=ink.rgb;
    if(layer>.5){
        // Keep the opening and cast shadows in skull space. The crystals
        // travel under the fixed rim and darken as they pass behind it.
        vec2 d=local_px-vec2(172.,302.);
        float r=length(d);
        float bore=length(local_px-vec2(189.,301.));
        // A broad shadow under the overhanging upper teeth falls on the
        // moving layer, so a moving tip can pass into darkness before occlusion.
        float recess=length((local_px-vec2(172.,303.5))*vec2(.91,1.08));
        float brow=smoothstep(-3.,23.,d.x)*(1.-smoothstep(-34.,-12.,d.y));
        float edge=1.-smoothstep(40.-9.*brow,59.-11.*brow,recess);
        float shade=smoothstep(20.,51.,bore);
        if(layer<1.5){
            // Use low-contrast ochre from the painted throat to line the
            // exposed sockets. There are no stationary tooth silhouettes.
            vec3 lining=texture(TEXTURE,(vec2(298.,130.)+d*.61)/640.).rgb;
            float relief=dot(lining,vec3(.65,.29,.06));
            vec3 wall=vec3(.077,.024,.014)+vec3(.24,.09,.04)*min(.36,relief);
            outc=mix(vec3(.009,.005,.009),wall,shade);
            outc+=vec3(.053,.018,.002)*breath*shade;
        }else if(layer>3.5){
            float bevel=smoothstep(.08,.84,ink.r);
            float backing=mod(layer,2.)>.5?.50:1.;
            outc=vec3(.059,.017,.009)+backing*vec3(.219,.085,.028)*bevel*(.57+.43*edge);
        }else{
            float deep=step(2.5,layer);
            float reach=mix(r,length(local_px-vec2(181.,302.)),deep);
            float root=1.-smoothstep(mix(46.,29.,deep),mix(61.,42.,deep),reach);
            float rake=clamp(.65-dot(normalize(d),vec2(.36,.39)),.16,1.);
            float cut=smoothstep(.04,.50,ink.r);
            float glimmer=1.-smoothstep(.0,.32,abs(dot(normalize(d),vec2(.67,.74))-.22));
            float light=(.65+.21*rake+.16*breath+.16*glimmer)*mix(1.,.48,deep);
            vec3 facet=ink.rgb*vec3(1.,.92,.76);
            outc=facet*(.58+.52*root)*light;
            outc+=cut*root*vec3(.15,.077,.023)*light;
            vec3 shade_color=mix(vec3(.119,.038,.019),vec3(.052,.018,.011),deep);
            outc=mix(shade_color,outc,.24+.76*edge);
            outc=mix(outc,vec3(.091,.027,.014),brow*(1.-edge)*.87);
            // Teeth glint near the opening while the socket ends stay dark.
            outc+=vec3(.052,.018,.002)*cut*root*breath;
        }
    }else if(collapse>=0.){
        float dying=1.-smoothstep(.05,.84,collapse+.2*joint_uv.y);
        outc=mix(vec3(dot(outc,vec3(.18,.32,.095)))*vec3(.61,.74,1.),outc,dying);
    }else{
        float gold=smoothstep(.085,.42,ink.r-ink.b)*smoothstep(.32,.82,ink.r);
        float trace=smoothstep(.21,.56,ink.r-ink.b)*(1.-smoothstep(.56,.91,ink.g));
        float arc=1.25-joint_uv.y*.76-joint_uv.x*.51;
        float wave=fract(time_s*.125);
        float glint=1.-smoothstep(.015,.074,abs(arc-wave*1.52+.22));
        float seam=1.-smoothstep(.01,.17,abs(arc-wave*1.52+.22));
        float live=.2+.8*seam;
        float dist=length((p-mouth)/size_px.y);
        float inner=1.-smoothstep(.015,.20,dist);
        vec3 amber=vec3(1.,.345,.037);
        vec3 lemon=vec3(1.,.898,.39);
        outc+=gold*(glint*vec3(.11,.237,.395)+vec3(.04,.053,.08)*breath);
        outc+=trace*live*amber*.41;
        outc+=gold*vec3(.154,.204,.32)*(charge+kick*.78+heat*.49);
        outc+=trace*lemon*(charge*.48+heat*.31);
        // Lit seams throw a faint reflected edge onto their adjacent dark plates.
        vec2 dx=vec2(2.6,0.)/size_px;
        vec2 dy=vec2(0.,2.6)/size_px;
        vec3 t=texture(TEXTURE,joint_uv+dx).rgb+texture(TEXTURE,joint_uv-dx).rgb+
               texture(TEXTURE,joint_uv+dy).rgb+texture(TEXTURE,joint_uv-dy).rgb;
        float bounce=smoothstep(.45,1.85,t.r-t.b)*(1.-gold);
        outc+=amber*bounce*(charge*.31+live*.19+heat*.24);
        outc+=inner*amber*(.12*breath+.02+.28*charge+.56*kick);
        outc+=inner*inner*lemon*max(0.,kick-.36)*.66;
        if(upright>.5){
            float crest=1.-smoothstep(.014,.092,abs(rush-joint_uv.y));
            outc+=vec3(.35,.52,.69)*(gold+trace)*crest;
        }
        // Keep the crystal's cut faces legible, even at full charge.
        vec3 added=max(vec3(.0),outc-ink.rgb);
        vec3 luminous=ink.rgb+(vec3(1.)-ink.rgb)*(1.-exp(-added*vec3(.87,.75,.49)));
        outc=mix(outc,luminous,.97*gold);
        outc+=vec3(.72,.36,.12)*max(0.,heat-1.)*.62;
    }
    COLOR=vec4(outc,a)*tint;
}
