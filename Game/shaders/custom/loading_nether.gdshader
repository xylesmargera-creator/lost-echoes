shader_type canvas_item;
render_mode unshaded;
uniform sampler2D wallpaper : source_color, filter_linear_mipmap;
uniform sampler2D dust : filter_linear,repeat_enable;
uniform vec3 sky : source_color = vec3(.32,.33,.79);
uniform vec3 rim : source_color = vec3(.66,.38,.86);
uniform float age=0.0;
uniform float charge=0.0;
uniform float aspect=1.7778;
float cloud(vec2 p) {
    float z=0.0;
    float a=0.52;
    for(int i=0;i<6;i++) {
        z+=texture(dust,(p+0.5)/128.0).r*a;
        p=mat2(vec2(1.59,1.31),vec2(-1.31,1.59))*p+17.0;
        a*=0.51;
    }
    return z;
}
void fragment(){
    vec2 p=(UV-vec2(.5,.44444))*vec2(aspect,1.);
    vec2 uv=(UV-.5)*vec2(min(1.,aspect/1.77778),min(1.,1.77778/aspect))+.5;
    float t=age*.02;
    vec2 q=vec2(4.*p.x,6.*(p.y+.39*p.x));
    float n=cloud(q*.69+vec2(-t,.68*t));
    float f=cloud(q+vec2(n*2.9+t,.16*t-2.6*n));
    float v=cloud(q*1.35+vec2(f*3.2,f*2.2-n*2.3)+t);
    vec3 bg=texture(wallpaper,uv).rgb;
    float band=p.y+p.x*.39+.12*sin(p.x*6.2-.7)+.4*(f-.5)+.19*(v-.5);
    float w=exp(-abs(band)*8.);
    float veil=exp(-abs(band-.044)*15.0)*smoothstep(.31,.72,v);
    float side=smoothstep(.15,.55,abs(p.x));
    vec3 ink=mix(sky,rim,smoothstep(.0,.82,n*.65+.23+p.x*.64-.15));
    float haze=(.38+.52*side)*(1.08*v*v+1.6*max(0.,f-.45));
    float dist=length(p);
    vec3 rgb=bg*1.08+vec3(.009,.011,.036);
    rgb+=ink*(haze*(w+.15)+veil*.77);
    rgb+=sky*pow(max(0.,1.-dist*2.67),2.)*(.54+.34*charge);
    rgb+=mix(sky,rim,.3)*exp(-abs(dist-.158)*18.)*(.14+.12*charge)*v;
    rgb*=1.-.65*smoothstep(.48,1.28,length(p*vec2(1.,1.88)));
    float text_area=(1.-smoothstep(.22,.62,abs(p.x)))*smoothstep(.21,.33,abs(p.y));
    rgb*=1.-.67*text_area;
    rgb+=vec3(.005)*texture(dust,FRAGCOORD.xy/256.).r;
    COLOR=vec4(rgb,1.);
}
