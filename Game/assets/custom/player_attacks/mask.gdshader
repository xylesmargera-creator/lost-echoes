shader_type canvas_item;
uniform int pose;
uniform float fire;
void fragment(){
 vec2 p=UV*vec2(375.,500.);
 vec4 c=texture(TEXTURE,UV);
 bool hide=false;
 if(pose==0) hide=(p.y<179. && p.x<134.)||p.y<123.||(p.y<166.&&p.x<155.&&p.x<134.+(165.-p.y)*.65)||(p.x<116.&&p.y<186.&&p.y<280.-p.x);
 if(pose==1) hide=(p.y<166.&&p.x>148.&&p.y<238.-p.x*.54)||(p.y<143.&&p.x>50.)||(p.x>246.&&p.y<166.)||(p.x<146.&&p.y<151.);
 if(pose==2) hide=(p.y<103.||p.x>211.&&p.y<296.||p.x>219.&&p.y<325.||p.x>263.||p.x>173.&&p.y<137.||p.x>206.&&p.y>304.&&p.y<353.&&p.x>218.+(p.y-316.)*.22);
 if(pose==3) hide=p.x>206.||p.y<159.&&p.x>183.||p.y<283.&&p.x>196.||p.y>310.&&p.x>202.&&p.y<350.;
 if(pose==4) hide=(p.x<192.&&p.y<251.&&p.x<192.-max(0.,250.-p.y)*.25)||(p.x<170.&&p.y<276.)||(p.x<199.&&p.y>251.&&p.y<290.&&c.r>c.g*1.9&&c.g>.22);
 if(pose==2 && p.y>199. && p.x>145. && p.y<284. && p.x>141.+(p.y-196.)*.55)hide=true;
 if(pose==2&&p.x>190.&&p.y>270.&&p.y<382.&&c.r>1.5*c.g&&c.g>.075&&c.b<c.g*.8)hide=true;
 if(pose==2&&p.x>229.&&p.y>268.&&p.y<368.)hide=true;
 if(pose==2&&p.x>194.&&p.y>281.&&p.y<319.&&p.x>194.+(p.y-281.)*.47)hide=true;
 if(pose==1&&p.y<173.&&p.x>149.&&p.x<205.&&c.r>c.g*1.55)hide=true;
 if(pose==4&&p.x<200.&&p.y<254.&&c.r>c.g*1.45&&c.g>c.b*1.75)hide=true;
 if(pose==0 && p.y<179. && p.x<137.+max(0.,164.-p.y)*.803) hide=true;
 if(pose==0 && p.y<142. && p.x>195.)hide=true;
 if(pose==0 && p.y<127. && p.x<184.)hide=true;
 if(pose==1 && p.y<157. && p.x>147. && p.x<192.)hide=true;
 if(pose==4 && p.x<198. && p.y<248. && p.x<193.-(245.-p.y)*.18)hide=true;
 if(pose==0){
   vec2 q=UV*vec2(1752.,2336.)-vec2(380.,495.);
   float x=q.x;float y=q.y;
   if(y<90.)hide=true;
   if(y>=90.&&y<186.){
     bool lock=false;
     if(x>460.&&x<582.){
       float top=89.+.0063*(x-493.)*(x-493.);
       float bottom=96.+.010*(x-492.)*(x-492.);
       lock=(y>top-3.&&y<bottom+3.&&x<555.)||(y>=102.&&x>551.-.0052*(y-139.)*(y-139.)&&x<581.-.009*(y-141.)*(y-141.));
     }
     if(y<155.+.0026*(x-473.)*(x-473.)&&!lock)hide=true;
     if(x<382.+(185.-y)*1.5)hide=true;
   }
   if(y>=186.&&y<349.){
     float boundary= y<211.?383.-(y-186.)*1.17:(y<275.?354.-(y-211.)*.73:(y<313.?307.-(y-275.)*.33:295.));
     if(x<boundary)hide=true;
   }
   if(y>=349.&&y<383.&&x>193.&&x<229.)hide=true;
   if(y>=349.&&y<378.&&x>=229.&&y<363.-.008*(x-259.)*(x-259.))hide=true;
   if(y>=382.&&y<454.&&x>197.&&x<240.)hide=true;
 }
 if(hide)c.a=0.;
 c.rgb+=vec3(.29,.089,.009)*fire*smoothstep(.22,.75,p.x/375.)*(.54+.46*c.r);
 COLOR=c;
}
