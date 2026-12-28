shader_type canvas_item;
render_mode unshaded;
uniform sampler2D reflections:filter_linear_mipmap,repeat_enable;
uniform vec4 uv_remap;
uniform vec4 bounds_uv;
uniform float phase;
varying vec4 values;
void vertex(){values=COLOR;}
float luma(vec3 x){return dot(x,vec3(.26,.64,.10));}
float inside(vec2 p){return step(0.,min(p.x,p.y))*step(max(p.x,p.y),1.);}
void fragment(){
    vec2 sample_uv=uv_remap.xy+UV*uv_remap.zw;
    vec4 body=texture(TEXTURE,sample_uv);
    vec2 from_screen=bounds_uv.xy+SCREEN_UV*bounds_uv.zw;
    vec2 silhouette_uv=uv_remap.xy+from_screen*uv_remap.zw;
    float silhouette=texture(TEXTURE,silhouette_uv).a*inside(silhouette_uv);
    float edge=values.x/max(.00001,length(vec2(dFdx(values.x),dFdy(values.x))));
    float age=phase+1.;
    float time=age-values.y;
    float split=smoothstep(-.012,.059,time);
    float tip=exp(-abs(time-.042)*18.);
    float finish=smoothstep(-.37,.0,phase);
    float free=smoothstep(.04,.31,phase);
    vec3 coal=vec3(.008,.010,.014);
    vec3 silver=vec3(.917,.935,.946);
    float side=values.z;
    float pane=values.a;
    float shine=pow(max(1.-6.3*abs(pane-.73),0.),4.);
    vec3 base=mix(body.rgb,vec3(luma(body.rgb)),smoothstep(.0,.63,age));
    base=mix(base,silver,.56*exp(-age*age*380.));
    // A passing change of reflection is confined to each piece.
    base*=1.+(.5-pane)*.47*split;
    base+=silver*split*(.055*tip+.037*pane*pane+.061*shine*finish);
    vec2 env=vec2(.55,.36)+UV*.75+vec2(pane*1.52,-pane*1.81)+phase*vec2(.06,.17);
    float sky=luma(texture(reflections,env).rgb);
    float tilt=smoothstep(.22,.80,pane);
    vec3 shard=mix(base,coal+silver*sky*(.25+.81*tilt),free*(.89-.22*tilt));
    shard*=1.-.56*free*(1.-tilt);
    shard+=silver*shine*free*.58;
    // Keep the seams narrow and one-sided. The gap itself comes from mesh motion.
    float line=1.-smoothstep(.08,.89+finish*.15,edge);
    float rim=exp(-abs(edge-.87)*2.65);
    float bevel=mix(.085,.78,pow(side,1.84));
    float level=split*(.53+.47*finish);
    shard=mix(shard,coal,line*level*.76);
    shard+=silver*(rim*.91+line*.36)*bevel*split*(.56+tip*.76+.30*finish);
    shard+=silver*line*free*(.18+.36*shine);
    float alpha=body.a*inside(sample_uv)*(1.-smoothstep(1.02,1.4,phase));
    // Until the break, the silhouette is a hard limit even as neighboring plates slip.
    if(phase<0.)alpha=min(alpha,silhouette);
    COLOR=vec4(shard,alpha);
}
