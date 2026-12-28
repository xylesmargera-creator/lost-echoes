shader_type canvas_item;
uniform int pose;
uniform float time;
uniform float decay;
void fragment(){
 vec2 p=UV*vec2(1752.,2336.);
 vec4 c=COLOR;
 if(pose==2){
  // The cut follows the facets on the rear edge so the thumb is left intact.
  float y=abs(p.y-836.);
  float left=1309.+min(y,85.)*2.15+max(0.,y-85.)*.74;
  float hole=(1.-smoothstep(102.,153.,y))*smoothstep(left-16.,left,p.x);
  c.a*=1.-hole;
  if(p.x>1338.)c.a*=1.-smoothstep(1338.,1532.,p.x)*(1.-smoothstep(76.,280.,y));
 }else if(pose==3){
  float y=abs(p.y-838.);
  float front=1377.+min(y,100.)*.21;
  c.a*=1.-smoothstep(1350.,1376.,p.x)*smoothstep(15.,56.,y)*(1.-smoothstep(85.,204.,y));
  c.a*=1.-smoothstep(front-12.,front,p.x)*(1.-smoothstep(124.,217.,y));
  float field=smoothstep(1040.,1140.,p.x);
  float lilac=smoothstep(.04,.19,c.b-c.g)*smoothstep(-.05,.08,c.b-c.r);
  c.a*=1.-decay*field*max(lilac*.76,smoothstep(1369.,1420.,p.x));
 }
 COLOR=c;
}
