shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"
// An extended version of an ordinary Echo forming. Follow the actual branch.
// Dust rises into the shape of the selected island. Only the terrain gets the bright edge.
vec3 fx(vec2 p,vec3 bg,inout float cover){
 if(t<=0.56 || t>3.74)return bg;
 vec2 q=p-at;
 vec2 arc=at-home;
 float L=length(arc);
 vec2 axis=arc/max(L,0.001),side=vec2(-axis.y,axis.x);
 float along=dot(p-home,axis),off=dot(p-home,side);
 float run=si(0.63,1.37), front=run*L;
 float life=bell(0.58,1.11,1.92);
 vec3 frost=vec3(0.27,0.69,1.0),snow=vec3(0.83,0.96,1.0);
 vec3 c=bg*(1.0-bell(0.57,1.59,3.54)*0.27);
 float thread=heat(off,4.0)+gaus(off,18.0)*0.25;
 float ink=ramp(0.0,18.0,along)*ramp(L+9.0,L-2.0,along)*ramp(front+3.0,front-8.0,along);
 c=lit(c,life*(frost*thread*ink+snow*flare(p-mix(home,at,run),80.0)));
 float live=si(0.9,1.38)*si(3.55,2.88);
 float rise=si(1.11,2.17);
 float settle=si(2.15,3.09);
 float sz=mix(mix(128.0,196.0,rise),aux,settle);
 vec2 center=vec2(0.0,mix(22.0,-18.0,rise)*(1.0-settle));
 vec2 piecePos=q-center;
 vec4 land=stamp(sprite0,piecePos,vec2(sz),0.0);
 float cloud=fbm(q*0.021+vec2(0.4,t*1.83));
 float dust=fbm(q*0.047-vec2(0.5,-t*3.4));
 float edge=piecePos.y/sz+mix(-0.59,0.66,rise)+0.23*(cloud-0.5)+0.07*(dust-0.5);
 float reveal=ramp(-0.04,0.025,edge);
 float flash=bell(1.84,2.07,2.64);
 float veil=bell(0.93,1.75,2.99);
 float glow=gaus(length(q/vec2(1.0,0.79)),121.0);
 // Broken shafts of starlight behind the island.
 float sweep=q.x+q.y*0.22;
 float column=pow(dustNoise(vec2(31.0+sweep*0.046+t*0.29,15.2)),3.0);
 float shaft=column*gaus(sweep,91.0)*gaus(q.y+58.0,171.0);
 c=lit(c,veil*(frost*(shaft*0.74+glow*0.52*cloud)+snow*glow*pow(dust,3.0)*0.63));
 float ed=heat(edge*sz,6.0)+gaus(edge*sz,31.0)*0.46;
 c=lit(c,frost*ed*glow*veil*0.34);
 land.rgb=mix(land.rgb,frost,0.44*si(2.48,1.43));
 land.rgb+=snow*(ed*1.63+0.13*flash);
 cover=land.a*live*reveal; c=lay(c,land,live*reveal);
 vec2 glint=q-vec2(3.0,-65.0);
 c=lit(c,flash*(snow*flare(glint,154.0)*0.89+frost*gaus(length(glint/vec2(1.0,0.073)),204.0)*0.64));
 return mix(c,bg,si(2.91,3.46));
}

void fragment(){
 float cover=0.0;
 vec3 rgb=fx(UV*extent,vec3(0.0),cover);
 COLOR=vec4(clamp(rgb,vec3(0.0),vec3(1.0)),clamp(cover,0.0,1.0))*COLOR.a;
}
