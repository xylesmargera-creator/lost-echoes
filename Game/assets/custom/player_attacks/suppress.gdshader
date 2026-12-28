shader_type canvas_item;
uniform int pose;
uniform float charge;
void fragment(){
 vec2 p=UV*vec2(438.,584.);
 float x=p.x,y=p.y;
 vec4 c=COLOR;
 float blue=smoothstep(.043,.21,c.b-c.r)*smoothstep(.18,.43,c.b);
 float m=0.;
 if(pose==0 && x<157. && y<256.){
  if(y<min(160.,197.-.4*x)|| (x<73. && y<181.))m=1.;
  if(y>min(209.,282.-.65*x)&&y<295.-x*.62)m=1.;
  if(x<69.||y<134.|| (x<113. && y>208. && y<259.-x*.20))m=1.;
  if(y>199. && x>112. && y<296.-x*.57)m=1.;
  if(y<148. && x<125. || x<79. && y<164.)m=1.;
  if(x>119. && y<143. && x<150.)m=1.;
  if(x<147. && y>151. && y<213.)m=max(m,blue*.72);
 }
 if(pose==1 && y<303.){
  if(x>309. && (y>min(220.,433.-.685*x) || y<min(160.,382.-.64*x)))m=1.;
  if(x>350. && y>489.-.866*x)m=1.;
  if(y>224. && y<299. && x>255.)m=1.;
  if(y>236. && y<288. && x<157. && x>77.)m=1.;
  if(x>397. || x>326.&&y<132. || x>371.&&y>178. || x>321.&&y>216. || x>277.&&y>235.)m=1.;
  if(x<151.&&y>188. || x>271.&&y>217.)m=max(m,blue);
  if(x>99. && x<151. && y>234.&&y<299.)m=1.;
 }
 if(pose==2 && y<385.){
  if(x>303. && y>227. && y<296.)m=1.;
  if(x>312. && y>472.-.86*x && y<313.)m=1.;
  if(x>381. && y<132.)m=1.;
  if(x>390. || (x>359. && y>174.) || (x>295. && y>221. && y<332.) || (x>279. && y>277. && y<316.))m=1.;
  if(y>284.&&x<127. || y>361.&&x<138. || x>288.&&y>216.)m=max(m,blue);
  if(x<120.&&y>302.&&y<377.)m=1.;
  if(x>305. && y>278. && y<357.)m=1.;
 }
 if(pose==3 && y<345.){
  if(x>289. || x>264.&&y>235.&&y<282. || y<121.&&x>241.)m=1.;
  if(x>268. && y>177.&&y<233.)m=max(m,blue);
 }
 if(pose==3 && x<129. && y>325. && y<383.)m=1.;
 if(pose==4 && y<380.){
  if(x>354. || x<135.&&y>187. || y>329.)m=blue;
  if(x>375.&&y<236. || x<82.&&y<200.)m=1.;
 }
 // Only where the painted water crosses solid fabric, tone down the blue underpainting.
 if((pose==1&&y>240.&&y<301.) || (pose==2&&y>292.&&y<380.)||(pose==3&&y>280.&&y<368.)){
  float l=dot(c.rgb,vec3(.29,.57,.14));
  vec3 cloth=pose==1?vec3(.86,.85,.92):vec3(.48,.33,.23)*(.51+l*.54);
  c.rgb=mix(c.rgb,cloth,.80*blue*(1.-m));
 }
 if(pose==0 && x>72. && x<122. && y>162. && y<205.)m=min(m,blue*.37);
 if(pose==3 && y>279. && y<300. && x>248.+(y-279.)*.92)m=1.;
 if(pose==2 && y>252. && y<304. && x>247.+(y-252.)*.54)m=1.;
 c.a*=1.-clamp(m,0.,1.);
 c.rgb+=charge*vec3(.009,.077,.12)*smoothstep(205.,407.,x)*(1.-smoothstep(292.,381.,y));
 COLOR=c;
}
