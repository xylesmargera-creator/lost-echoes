shader_type canvas_item;
render_mode unshaded;
uniform sampler2D reflections:filter_linear_mipmap,repeat_enable;
uniform vec2 tex_size;
uniform vec2 at;
uniform vec4 uv_remap;
uniform bool death=false;
uniform float phase;
varying vec4 data;
void vertex(){data=COLOR;}
float luma(vec3 x){return dot(x,vec3(.26,.64,.10));}
void fragment(){
    vec2 sample_uv=uv_remap.xy+UV*uv_remap.zw;
    vec4 body=texture(TEXTURE,sample_uv);
    vec3 sides=data.rgb/max(fwidth(data.rgb),vec3(.00001));
    float edge=max(0.,min(sides.x,min(sides.y,sides.z)));
    vec2 p=(UV-at)*tex_size;
    float radial=length(p)/(death?238.:1390.);
    float birth=death?-.99:-.55;
    float age=phase-birth;
    float stress=smoothstep(birth,.0,phase);
    float wave=age-(death?.68:.36)*radial;
    float crack=smoothstep(.0,.076,wave);
    float leading=exp(-abs(wave-.058)*21.);
    float blow=exp(-abs(phase)*17.);
    float loose=smoothstep(.0,.23,phase);
    float facet=data.a;
    vec3 ink=vec3(.010,.012,.016);
    vec3 silver=vec3(.918,.937,.956);
    // The texture remains recognizable as the reflection drains away.
    float tint=death?smoothstep(.025,.53,age):smoothstep(.0,.49,age)*.81;
    float mono=luma(body.rgb);
    vec3 base=mix(body.rgb,vec3(mono),tint);
    base*=1.-stress*(death?.26:.48);
    float hit=death?exp(-pow(abs(phase+1.)*21.,2.)):0.;
    base=mix(base,silver,hit*.67);
    vec2 env=vec2(.55,.36)+UV*.75+vec2(facet*1.52,-facet*1.81)+phase*vec2(.06,.17);
    float sky=luma(texture(reflections,env).rgb);
    float tilt=smoothstep(.22,.80,facet);
    float face=pow(max(1.-6.3*abs(facet-.73),0.),4.);
    vec3 shard=mix(base,ink+silver*sky*(.25+.81*tilt),loose*(.89-.22*tilt));
    shard*=1.-.56*loose*(1.-tilt);
    shard+=silver*face*loose*.58;
    // Black grooves carry nearly all the weight, only a bevel catches white.
    float density=death?.88:.13+.47*smoothstep(-.123,.0,phase);
    float variation=.5+.5*sin(dot(UV,vec2(48.,21.))+phase*9.);
    float engrave=crack*mix(density,1.,loose);
    float cut=1.-smoothstep(.8,death?3.5:2.6,edge);
    float bevel=1.-smoothstep(.0,1.12,edge);
    float skim=exp(-abs(edge-2.1)*2.65);
    shard=mix(shard,ink,cut*engrave*(1.-.47*loose));
    shard+=silver*engrave*(bevel*(.23+.40*variation+.49*leading+.25*blow)+skim*.15*(1.-loose));
    shard+=silver*loose*bevel*(.13+.44*face);
    float alpha=body.a*(1.-smoothstep(1.02,1.4,phase));
    if(any(lessThan(sample_uv,vec2(0.)))||any(greaterThan(sample_uv,vec2(1.))))alpha=0.;
    COLOR=vec4(shard,alpha);
}
