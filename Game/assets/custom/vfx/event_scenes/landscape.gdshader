shader_type canvas_item;
render_mode unshaded;
uniform float time_s;
uniform float focus;
uniform float trigger;
uniform float amount;
uniform int scene_id;
float sq(float x){return x*x;}
float hash(vec2 p){
 vec3 p3=fract(p.xyx*vec3(.1031,.1030,.0973));
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
float noise(vec2 p){
 vec2 a=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(hash(a),hash(a+vec2(1.,0.)),f.x),mix(hash(a+vec2(0.,1.)),hash(a+1.),f.x),f.y);
}
float fb(vec2 p){return noise(p)*.58+noise(p*2.7+3.1)*.29+noise(p*6.2)*.13;}
float plume(vec2 p,vec2 c,vec2 s){vec2 q=(p-c)/s;return exp(-dot(q,q));}
float hot(vec2 v,float w){return w*w/(dot(v,v)+w*w);}
float strip(float x,float w){return exp(-sq(x/w));}
float cy(float x){return .5+.5*cos(x);}
float arc(vec2 v,float r,float w){return strip(length(v)-r,w);}
vec3 radiant(vec2 v,vec3 col,float radius){
 return col*(hot(v,radius)*.9+hot(v,radius*.21)+.52*plume(v,vec2(0.),vec2(radius*2.,1.3)));
}
float wedge(vec2 p,vec2 o,float angle,float scale){
 vec2 v=p-o;
 float x=v.x*cos(angle)-v.y*sin(angle),y=v.y*cos(angle)+v.x*sin(angle);
 return smoothstep(0.,10.,y)*(1.-smoothstep(.0,220.,y))*strip(x,max(1.,scale*(y+4.)));
}
void fragment(){
 vec4 raw=COLOR;
 vec3 c=raw.rgb;
 vec3 s=vec3(0.);
 vec2 p=UV*vec2(640.,360.);
 float x=p.x,y=p.y,t=time_s,h=focus,k=trigger;
 float lum=dot(c,vec3(.25,.65,.1));
 float flick=.46+.27*sin(t*9.3)+.19*sin(t*15.3+2.)+.08*sin(t*25.);
 float wave=.5+.5*sin(t*3.);
 vec3 gold=vec3(1.,.51,.128),fire=vec3(1.,.235,.023),blue=vec3(.11,.62,1.),violet=vec3(.51,.16,1.);
 if(scene_id==1){
   float forge=plume(p,vec2(610.,158.),vec2(54.,60.))+plume(p,vec2(60.,232.),vec2(74.,31.));
   float n=fb(vec2(x*.065+sin(y*.17-t*4.)*.18,y*.031+t*3.));
   float fall=plume(p,vec2(478.,158.),vec2(11.,54.))+plume(p,vec2(417.,179.),vec2(7.,38.));
   float gate=smoothstep(.22,.55,c.r-c.b);
   c+=fire*gate*(forge*(n-.46)*2.+fall*(sin(y*.52-t*14.)*.15+.22*flick));
   s+=gold*forge*max(0.,n-.31)*.62+fire*fall*(.11+.18*flick);
   vec2 v=p-vec2(115.,246.);
   float z=plume(v,vec2(0.),vec2(64.,9.));
   s+=(.17+.21*flick+.23*h+.75*k)*(radiant(v,gold,23.)+z*gold*1.52);
   s+=fire*plume(v,vec2(-7.,-17.),vec2(62.,34.))*n*(.5+1.3*k);
   s+=radiant(p-vec2(143.,83.),gold,4.)*(.09+.55*k);
 }else if(scene_id==2){
   float slit=x+.58*y+4.*sin(t*.72);
   float rays=(strip(slit-505.,21.)+.78*strip(slit-558.,9.)+.36*strip(slit-473.,3.)+.32*strip(slit-583.,42.));
   s+=vec3(1.,.81,.51)*rays*(.19+.075*noise(vec2(slit*.3,t)))*smoothstep(318.,389.,x);
   vec2 v=p-vec2(294.,166.);
   s+=radiant(v,blue,16.)*(.26+.26*wave+.34*h+.78*k);
   s+=radiant(p-vec2(39.,240.),blue,26.)*(.12+.19*cy(t*2.6)) +radiant(p-vec2(264.,309.),blue,9.)*(.12+.38*k);
   float ink=plume(p,vec2(393.,329.),vec2(39.,21.));
   c+=blue*ink*(.1+.36*h+.3*k)*(.55+.45*sin(x*.14-t*5.));
 }else if(scene_id==3){
   float sky=smoothstep(399.,430.,x)*(1.-smoothstep(566.,605.,x))*(1.-smoothstep(37.,160.,y));
   float cloud=fb(p*vec2(.022,.048)+vec2(t*.3,t*.045));
   float thunder=pow(cy(t*3.8+.6),17.)+.76*k;
   s+=vec3(1.,.04,.105)*sky*smoothstep(.105,.5,c.r-c.g)*(.2+.53*thunder)*cloud;
   vec2 v=p-vec2(44.,210.);
   s+=radiant(v,gold,29.)*(.21+.28*flick+.16*k);
   s+=vec3(1.,.014,.09)*plume(p,vec2(501.,181.),vec2(83.,33.))*cloud*(.13+.2*thunder);
   s+=radiant(p-vec2(376.,275.),vec3(1.,.022,.19),10.)*(.15+.4*wave+.5*h+1.1*k);
   float blade=plume(p,vec2(243.,257.),vec2(83.,13.));
   s+=vec3(1.,.62,.47)*blade*strip(x+y*.37-130.-mod(121.*t,360.),5.)*.79*smoothstep(.25,.6,lum);
 }else if(scene_id==4){
   float falls=plume(p,vec2(114.,161.),vec2(10.,28.))+plume(p,vec2(218.,165.),vec2(9.,23.))+plume(p,vec2(64.,192.),vec2(5.,17.));
   float n=fb(vec2(x*.74,y*.115-t*3.9));
   c+=vec3(.67,.89,1.)*falls*smoothstep(.46,.79,lum)*(.08+(n-.5)*.8);
   float air=fb(vec2(x*.015-t*.22,y*.031+.19*t));
   s+=vec3(.69,.91,1.)*smoothstep(.29,.83,air)*plume(p,vec2(143.,212.),vec2(98.,28.))*.35;
   float gap=x+.36*y+5.*sin(t*.72);
   s+=vec3(1.,.92,.52)*(.13+.105*air)*(strip(gap-186.,24.)+strip(gap-221.,7.)+.6*strip(gap-279.,38.))*smoothstep(16.,96.,y);
   c*=1.-.24*(.74-air)*smoothstep(247.,277.,y)*(1.-smoothstep(222.,314.,x));
   s+=radiant(p-vec2(578.,153.),vec3(1.,.9,.54),8.)*(.075+.30*h+.52*k);
 }else if(scene_id==5){
   float l=plume(p,vec2(47.,137.),vec2(33.,30.))+plume(p,vec2(89.,320.),vec2(40.,15.));
   float ore=smoothstep(.3,.76,c.r-c.b);
   float band=strip(x+y*.41-mod(107.*t,300.),10.);
   s+=gold*ore*l*(.32+.31*wave+1.48*band+.27*h+1.11*k);
   s+=radiant(p-vec2(67.,74.),gold,15.)*(.16+.21*flick)+radiant(p-vec2(37.,281.),gold,20.)*(.16+.27*flick);
   s+=radiant(p-vec2(144.,30.),vec3(1.,.83,.5),11.)*(.24+.22*h+.45*k);
   float depth=smoothstep(234.,330.,x);
   float sand=fb(vec2(x*.011-t*.28,y*.033+t*.09));
   s+=depth*vec3(.20,.33,.51)*sand*strip(y-217.-sin(.02*x+t)*12.,34.)*.31;
   s+=depth*gold*ore*(.22+.29*wave+.34*k)*smoothstep(.2,.82,c.r);
   float rail=strip(x-219.-.0052*sq(y-191.),7.)*smoothstep(205.,295.,y);
   s+=gold*rail*strip(y-209.-mod(119.*t,175.),23.)*.31;
 }else if(scene_id==6){
   // Anchor all the filament roots to the existing palm corona at (1043,322).
   vec2 v=p-vec2(347.667,107.333);
   float r=length(v);
   vec2 dir=v/max(r,.001);
   float a=atan(v.y,v.x+.00001);
   float sun=plume(p,vec2(524.,89.),vec2(91.,126.));
   float room=smoothstep(306.,405.,x)*(1.-smoothstep(138.,259.,y));
   c*=mix(vec3(1.),vec3(.83,.70,.69),room*(.58+.22*wave));
   float intensity=.64+.18*wave+.34*h+.49*k;
   float halo=plume(v,vec2(0.),vec2(65.,59.));
   // Tint the air behind the outer light so the fine strands read over marble.
   c*=1.-vec3(.095,.30,.45)*halo*(.94+.28*h);
   if(r<132.){
     float gas=fb(dir*4.3+vec2(.31*t,r*.043-t*.71));
     float filament=fb(dir*22.+vec2(t*.3+r*.063,-t*1.25));
     float strand=pow(max(0.,2.05*filament-.53),2.);
     float span=12.+gas*10.+2.*sin(t*3.)+4.*h+8.*k;
     float field=exp(-max(0.,r-14.)/(span*.86));
     float streak=pow(cy(a*11.+gas*2.+t*.41),18.)+.31*pow(cy(a*34.-gas*2.-t*.52),12.);
     float penumbra=1.-smoothstep(84.,130.,r);
     float stream=0.;
     // A thin rising loop curls over itself and rejoins the glowing limb.
     for(int i=0;i<5;i++){
       float j=float(i);
       float u=fract(t*.29+j*.382);
       float phase=j*2.39+.34*t+sin(t*.72+j)*.31;
       vec2 centre=vec2(cos(phase),sin(phase))*14.8;
       float width=4.+u*(14.+float(i%3)*3.+5.*h+6.*k);
       float rim=length(v-centre)-width*(1.+(gas-.5)*.49+.043*sin(6.*a-t*3.+j));
       stream+=sin(u*3.141593)*sin(u*3.141593)*(strip(rim,.52)*.77+strip(rim,2.4)*.37);
     }
     float bloom=strip(v.y,.84)*strip(v.x,61.+28.*h)+.35*strip(v.y,3.8)*strip(v.x,48.);
     float rimlight=strip(r-span*.97,4.2)*(.22+.58*gas);
     s+=intensity*penumbra*(vec3(1.,.51,.075)*(field*(.39+streak+strand*.67)+rimlight)
          +vec3(1.,.86,.42)*stream*smoothstep(11.,17.,r)
          +vec3(1.,.89,.52)*bloom*(.47+.42*k));
     s+=vec3(1.,.75,.26)*hot(v,15.)*intensity;
   }
   float wheel=pow(cy(16.*atan(y-89.,x-524.)-t*.56),12.);
   s+=sun*vec3(1.,.69,.2)*(.06+.32*wheel+.12*wave+.17*k);
 }else if(scene_id==7){
   vec3 laser=vec3(1.,.026,.082);
   vec2 top=vec2(x+.36*y,y+.256*x);
   float mask=smoothstep(414.,448.,top.x)*smoothstep(311.,295.,top.y)*smoothstep(218.,251.,top.y);
   float scan=strip(top.x-400.-mod(t*142.,324.),3.);
   float grid=strip(fract(top.y*.33)-.5,.13);
   s+=laser*mask*(.075*grid+.29*scan+.14*strip(top.x-400.-mod(t*142.,324.),14.)+.07*h+.11*k);
   float pad=plume(p,vec2(377.,236.),vec2(29.,16.));
   s+=laser*pad*(.18+.33*cy(t*4.)+.19*h+.5*k);
   s+=laser*plume(p,vec2(576.,129.),vec2(39.,33.))*(.2+.49*k);
   float stripe=strip(y-252.+.094*(x-511.),2.)*smoothstep(500.,538.,x)*(1.-smoothstep(578.,604.,x));
   s+=laser*stripe*(.23+.46*cy(x*.23-t*8.));
 }else if(scene_id==8){
   float water=smoothstep(173.,192.,y)*smoothstep(74.,128.,x)*(1.-smoothstep(210.+.35*x,246.+.35*x,y));
   float z=(y-170.)/197.;
   vec2 q=vec2(x*.057,y*.63/(z+1.62));
   float n=fb(q+vec2(-.26*t,t*.64))-.5;
   float n2=fb(q*.57+vec2(.55*t,.18*t))-.5;
   vec2 adv=vec2(n2*9.+n*9.,n*6.)*water*max(.05,1.+z);
   vec3 reflection=texture(TEXTURE,UV+adv/vec2(640.,360.)).rgb;
   c=mix(c,reflection,.93*water);
   float shaft=plume(p,vec2(192.,231.),vec2(90.,74.));
   s+=vec3(.11,.84,1.)*water*(.08+shaft*.74+.14*h+.41*k)*max(.0,n+2.*n2);
   s+=blue*plume(p,vec2(119.,66.),vec2(95.,43.))*(.12+.27*wave+.33*k);
   s+=violet*plume(p,vec2(239.,102.),vec2(72.,29.))*(.17+.28*cy(t*2.7));
   s+=vec3(.058,.54,.73)*water*(.1+.2*k)*fb(vec2(x*.014+t*.16,y*.089+t*.13));
 }else if(scene_id==9){
   float wind=fb(vec2(x*.011-t*.88,y*.084+.62*sin(t+x*.014)));
   float height=y-.231*x;
   float dunes=strip(height-217.-sin(x*.012+t)*7.,14.)+strip(height-266.,28.)+.61*strip(y-246.,22.);
   float far=smoothstep(288.,378.,x)*(1.-smoothstep(169.,224.,y));
   float glint=strip(x-y*.53-280.-mod(t*128.,400.),13.);
   c*=1.-vec3(.18,.105,.04)*far*(.47+.18*wave);
   s+=vec3(1.,.72,.46)*dunes*max(.0,wind-.23)*(.33+.22*h+.18*k);
   // Each crystal is clipped to its two sloping edges. No glints in the sky.
   float face=0.;
   for(int i=0;i<3;i++){
     vec2 tip=i==0?vec2(428.,66.):(i==1?vec2(388.,122.):vec2(528.,137.));
     vec2 u=p-tip;
     face=max(face,smoothstep(.0,6.,u.y)*smoothstep(.0,4.,u.x-u.y*.47)*(1.-smoothstep(.0,5.,u.x-u.y*1.14)));
   }
   float ice=smoothstep(.03,.135,c.b-c.r)*smoothstep(.41,.78,lum);
   s+=vec3(.63,.9,1.)*ice*(glint*far*face*.31+.17*plume(p,vec2(163.,181.),vec2(70.,47.))*(.1+wave+h));
   s+=radiant(p-vec2(140.,211.),vec3(.39,.89,1.),24.)*(.06+.13*h+.31*k);
 }else if(scene_id==10){
   float smoke=fb(vec2(x*.022+t*.23,y*.045+.28*t));
   float intensity=.65+.23*cy(4.5*t)+.18*h+.7*k;
   float stage=smoothstep(338.,371.,x)*(1.-smoothstep(600.,622.,x));
   float mist=stage*strip(y-206.+sin(x*.064+t)*6.,37.)*smoke;
   c*=1.-mist*vec3(.26,.35,.08);
   s+=vec3(.68,.11,1.)*mist*(.53+.47*h+.39*k);
   for(int i=0;i<5;i++){
      float j=float(i);
      vec2 o=vec2(438.+j*25.,109.-j*10.4);
      float a=-.2+.62*sin(t*1.91+j*.72);
      vec3 rgb=mix(vec3(.23,.64,1.),vec3(1.,.12,.8),cy(2.1*t+j*.53));
      s+=rgb*stage*intensity*(wedge(p,o,a,.131)*(.37+.39*smoke)+hot(p-o,6.)*.73);
   }
   s+=radiant(p-vec2(542.,112.),vec3(1.,.015,.62),15.)*(.2+.38*wave+.69*k);
   for(int i=0;i<5;i++){
     float j=float(i);
     vec2 o=vec2(458.+j*21.,292.+j*2.);
     s+=radiant(p-o,mix(vec3(.79,.033,1.),vec3(.1,.88,1.),j*.25),9.)*(.94*pow(cy(t*7.-j*1.33),4.)+k);
   }
 }else{
   vec2 m=p-vec2(191.,35.);
   float fog=fb(vec2(x*.017+t*.26,y*.031-t*.13));
   float rim=smoothstep(119.,225.,abs(x-320.));
   float moon=plume(m,vec2(0.),vec2(75.,63.));
   c*=1.-.33*moon*(1.-fog);
   s+=radiant(m,vec3(.74,.37,1.),37.)*(.18+.16*wave+.31*h+.55*k)*smoothstep(.04,.44,lum);
   s+=vec3(.48,.16,.89)*strip(y-245.+sin(x*.018+t)*12.,58.)*rim*fog*(.28+.17*h+.23*k);
   float moonray=strip(x-.45*y-173.+3.*sin(t),14.)+.41*strip(x-.45*y-210.,29.);
   s+=vec3(.68,.46,1.)*moonray*rim*(.12+.14*fog)*smoothstep(0.,77.,y);
   s+=radiant(p-vec2(306.,98.),vec3(.67,.26,1.),11.)*(.051+.114*h+.47*k);
 }
 COLOR=vec4(mix(raw.rgb,clamp(c+s,vec3(0.),vec3(1.)),amount),raw.a);
}
