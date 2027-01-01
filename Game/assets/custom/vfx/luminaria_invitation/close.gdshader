shader_type canvas_item;
render_mode unshaded;
uniform float phase;
uniform vec2 focus;
void fragment(){
 float t=phase;
 vec2 p=(SCREEN_UV-focus)*vec2(1.7778,1.);
 float r=length(p);
 float a=atan(p.y,p.x+.00001);
 float v=smoothstep(2.04,2.48,t);
 float fall=smoothstep(2.55,2.9,t);
 float n=.019*sin(11.*a+t*7.)+.023*sin(5.*a-t*8.)+.015*sin(23.*a+t);
 float d=(r+n)-(1.16-1.38*v);
 float pulse=smoothstep(1.205,1.253,t)*(1.-smoothstep(1.25,1.42,t));
 float cover=smoothstep(-.09,.06,d);
 vec3 ink=vec3(.013,.001,.030)+vec3(.13,.027,.29)*exp(-abs(d)*15.);
 vec4 front=vec4(ink,cover*(1.-fall));
 front+=vec4(.76,.51,1.,.26)*pulse*vec4(1.,1.,1.,1.);
 COLOR=front;
}
