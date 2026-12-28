shader_type canvas_item;
render_mode unshaded;
uniform float time_s;

uniform float life;

void fragment(){
 vec2 p=UV*vec2(1920.,1080.)-vec2(960.,432.);
 float x=abs(p.x);
 float h=time_s-.90;
 float k=545.;
 float ink=smoothstep(247.,311.,-p.y)*(1.-smoothstep(127.,348.,x));
 ink*=1.-smoothstep(361.,452.,-p.y);
 float base=smoothstep(247.,313.,p.y)*(1.-smoothstep(157.,369.,x));
 float caption=smoothstep(310.,386.,p.y)*(1.-smoothstep(k-147.,k+71.,x));
 ink=max(max(base,caption*.77)*(.67+.33*smoothstep(-.04,.24,h)),ink);
 float strength=.91*ink*smoothstep(-.037,.12,time_s);
 COLOR=vec4(.008,.009,.031,strength*life);
}
