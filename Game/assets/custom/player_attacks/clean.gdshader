shader_type canvas_item;
uniform int pose;
void fragment(){
 vec4 c=COLOR;
 vec2 p=UV/TEXTURE_PIXEL_SIZE;
 float green=c.g-max(c.b,c.r);
 float mask=0.;
 if(pose==0 && p.x>232. && p.y<220.){
  mask=smoothstep(.008,.066,green);
  if(p.x>297. || p.y<119.)mask=1.;
 }
 if(pose==1 && p.x>323. && p.y<278.){
  mask=smoothstep(.012,.065,green);
  if(p.x>438. || p.y<135. || p.y>207.)mask=1.;
 }
 if(pose==2){
  if(p.x>429. || (p.x>339. && p.y<151.) || (p.x>319. && p.y>205.))mask=1.;
  if(p.x>286. && p.y<331.)mask=max(mask,smoothstep(.008,.054,green));
 }
 if(pose==3){
  if(p.x>376. || (p.x>313. && p.y<161.) || (p.x>350. && p.y>218. && p.y<305.))mask=1.;
  if(p.x>291. && p.y<315.)mask=max(mask,smoothstep(.012,.057,green));
 }
 if(pose==4 && p.x>281. && p.y<280.){
  mask=smoothstep(.009,.058,green);
  if(p.x>313. || p.y<156. || p.y>216.)mask=1.;
 }
 c.a*=1.-mask;
 COLOR=c;
}
