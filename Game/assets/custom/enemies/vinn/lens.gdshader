shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture,filter_linear,repeat_disable;
uniform vec2 origin;
uniform float age;
uniform float strength;
uniform float pressure;
uniform float pull;
uniform float flash;
uniform float fade;
uniform float mag;
float ga(float x){return exp(-x*x);}
void fragment(){
    vec2 p=(SCREEN_UV*vec2(1920.,1080.)-origin)/mag;
    float r=length(p);
    vec2 dir=p/max(.05,r);
    vec2 perpendicular=vec2(-dir.y,dir.x);
    float falloff=1.-smoothstep(92.,216.,r);
    float formed=smoothstep(29.,34.,age);
    float twist=(42.*(1.-formed)*pull+9.*formed)*ga((r-67.)/66.);
    float pull_in=(1100.+2650.*pull+553.*pressure)/max(38.,r);
    float expansion=smoothstep(31.,46.,age);
    float wave=ga((r-36.-expansion*155.)/14.)*sin(expansion*3.14159);
    float radial=-pull_in+46.*wave+flash*18.;
    vec2 move=(dir*radial+perpendicular*twist)*falloff*strength;
    vec2 uv=SCREEN_UV+move*mag*(1./vec2(1920.,1080.));
    vec3 col=texture(screen,uv).rgb;
    col.r=texture(screen,uv+move*mag*(1./vec2(1920.,1080.))*.047).r;
    col.b=texture(screen,uv-move*mag*(1./vec2(1920.,1080.))*.036).b;
    col*=1.-strength*.39*ga(r/127.);
    col+=vec3(.30,.002,.024)*ga((r-56.)/52.)*strength*(.45+.22*pressure);
    col+=vec3(.65,.105,.15)*falloff*(wave*.43+flash*.40);
    COLOR=vec4(col,falloff);
}
