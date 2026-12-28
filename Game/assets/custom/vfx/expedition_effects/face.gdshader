shader_type canvas_item;
render_mode unshaded;
uniform float time_s;
uniform bool dark;
uniform float side;
uniform float lit;
uniform float pick;

float bell(float x){return exp(-x*x);}
void fragment(){
 float t=time_s;
 float h=t-.9;
 vec2 u=UV-.5;
 float m=1.-u.y*.15*side;
 u.y*=1.+u.x*side*.17;
 u.x*=m;
 float crack=dark ? .029*(bell((h-.323)*34.)-.82*bell((h-.45)*32.)+.67*bell((h-.586)*44.)):0.;
 u.x+=crack*sin(floor(9.*u.y)*21.);
 vec2 uv=clamp(u+.5,vec2(.001),vec2(.999));

 vec4 ink=texture(TEXTURE,uv);
 vec3 light=dark ? vec3(.77,.24,1.):vec3(1.,.66,.19);
 float band=uv.x*.81+uv.y*.37;
 float edge=smoothstep(.39,.474,max(abs(u.x),abs(u.y)));
 float spec=bell((band-(h-.158)*1.6)*9.3);
 vec3 col=mix(ink.rgb,dot(ink.rgb,vec3(.222,.722,.056))*light,.62*lit);
 col+=light*(edge*.51+.33)*lit+vec3(.83,.88,1.)*bell(h*28.)*.54;
 col+=mix(light,vec3(1.),.66)*spec*(.17+.28*edge);
 col+=light*edge*(.24*abs(side));
 col+=vec3(1.,.8,.4)*pick;
 float mask=step(abs(u.x),.5)*step(abs(u.y),.5);
 COLOR=vec4(col,ink.a*mask*COLOR.a);
}
