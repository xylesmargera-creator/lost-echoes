shader_type canvas_item;
render_mode unshaded;
uniform float veil=1.;
uniform float clock=0.;
float hash(vec2 p) {return fract(sin(dot(p,vec2(34.515,67.17)))*21632.323);}
void fragment(){
    vec3 normal=texture(TEXTURE,UV).rgb;
    vec3 c=normal;
    if(veil>.0001){
        // Only borrow changing light from the left-hand side. Never sample the city for the veiled view.
        vec2 st=vec2(.09,.18)+UV*vec2(.44,.67);
        vec3 ambient=vec3(0.);
        for(int i=0;i<9;i++){
            float phase=float(i)*2.39996;
            ambient+=texture(TEXTURE,st+vec2(cos(phase),sin(phase))*.048*sqrt(float(i))).rgb/9.;
        }
        vec2 uv=UV-.5;
        float a=uv.x*1.35+uv.y*.43+.028*sin(clock*.32);
        float b=uv.x*.54-uv.y;
        vec3 ink=vec3(.017,.018,.052)+ambient*.24;
        ink+=vec3(.085,.056,.158)*exp(-29.*pow(abs(a+.42),2.));
        ink+=vec3(.058,.093,.194)*exp(-17.*pow(abs(a-.50),2.));
        ink+=vec3(.064,.037,.113)*smoothstep(.52,.92,b);
        vec2 dust=UV*vec2(52.,29.)+vec2(.029,-.044)*clock;
        vec2 cell=floor(dust);float h=hash(cell);
        float r=length(fract(dust)-.18-.64*vec2(h,hash(cell+7.13)));
        ink+=vec3(.59,.65,1.)*step(.91,h)*(.66+.26*cos(1.8*clock+h*212.))*exp(-r*r*990.);
        c=mix(normal,ink,veil);
    }
    COLOR=vec4(c,1.);
}
