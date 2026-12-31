shader_type canvas_item;
render_mode unshaded;

uniform int finish_style=0;
varying vec4 item_tint;
void vertex() { item_tint = COLOR; }
void fragment() {
    // Complete finished card art at its original UVs; no atlas/screenshot crop.
    vec4 art = texture(TEXTURE, UV);
    if (art.a < 0.025) { art.a = 0.0; }
    else if (art.a >= 0.98) { art.a = 1.0; }
    if(finish_style>0){
        float progress=fract(TIME*.39);
        float x=UV.x+.43*UV.y;
        float slide=x-(progress*2.7-.58);
        vec3 gleam=vec3(0.);
        if(finish_style==1){
            for(int i=0;i<3;i++){
                float v=slide+float(i-1)*.135;
                gleam+=vec3(1.,.89,.52)*(exp(-abs(v)*86.)+.18*exp(-abs(v)*19.));
            }
        }else if(finish_style==2){
            gleam=vec3(.68,.95,1.)*(.39*exp(-abs(slide)*6.)+.33*exp(-abs(slide+.13)*52.)+.14*exp(-abs(slide+.175)*99.));
        }else if(finish_style==3){
            float thread=fract(slide*18.);
            gleam=vec3(.65,.89,1.)*exp(-abs(slide)*3.1)*(.13+.94*exp(-abs(thread-.5)*17.));
        }else if(finish_style==4){
            float d=abs(UV.x-.5)+.23*abs(UV.y-.5);
            float line=abs(d-abs(.84-1.68*progress));
            gleam=vec3(1.,.49,.12)*(.69*exp(-line*42.)+.27*exp(-line*10.));
            gleam+=vec3(1.,.88,.5)*exp(-length(UV-.5)*11.)*exp(-abs(progress-.5)*22.);
        }else{
            vec2 p=abs(UV-.5);
            float side=max(p.x,p.y);
            float angle=atan(UV.y-.5,UV.x-.49999)-TIME*1.9;
            float glint=pow(.5+.5*cos(angle),5.);
            gleam=vec3(1.,.69,.13)*smoothstep(.388,.475,side)*(.21+.74*glint);
            gleam+=vec3(1.,.94,.56)*glint*exp(-abs(side-.464)*92.);
        }
        art.rgb+=gleam*(1.-.45*art.rgb);
    }
    COLOR = art * item_tint;
}
