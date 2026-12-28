shader_type canvas_item;
render_mode unshaded;
#include "res://shaders/custom/nether_workshop/light.gdshaderinc"

uniform sampler2D scene_color : hint_screen_texture, filter_linear, repeat_disable;
uniform float elapsed;
uniform float opacity;
uniform float radius_px;
uniform float half_span;

// Optical distances are given in 720p reference pixels. The pulse follows graph zoom.
// +x is the tangent of the clock. Positive y is inward from the true outer edge.
float sector(float a,float n){return (fract(a*n/tau+0.5)-0.5)*tau/n;}
float edge(float d,float w){return 1.0-smoothstep(w-0.48,w+0.55,abs(d));}
const vec3 silk=vec3(1.0,0.837,0.54);
const vec3 moon=vec3(0.57,0.67,1.0);
const vec3 prism=vec3(0.75,0.52,1.0);
vec3 nova(vec2 q,vec3 bg,vec2 coord,vec2 step_uv) {
    float R=radius_px,e=elapsed;
    if(e<=0.0||e>3.45||R<1.0)return bg;

    float r=length(q),a=r<0.001?0.0:atan(q.y,q.x),b=R-r;
    if(b< -80.0 && e>0.5)return bg;
    float start=ramp(0.0,0.062,e);
    float birth=start*ramp(0.6,0.11,e);
    float clearing=ramp(2.68,3.43,e);
    float bloom=ramp(2.48,2.7,e)*ramp(3.2,2.7,e);
    float grow=ramp(0.04,0.44,e);
    float theta=a-(e*0.42+0.21*grow);
    float other=a+e*0.29;
    float k=clamp(R/322.0,0.18,1.08);
    vec3 c=bg;
    vec3 shine=vec3(0.0);
    float skirt=ramp(-0.72,0.7,b);
    float blaze=pow(max(0.0,cos(3.0*a-e*5.7)),13.0);
    float ripple=pow(max(0.0,cos(5.0*a+e*5.1)),9.0);
    vec3 lip=mix(silk,vec3(1.0,1.0,1.0),blaze);
    float tour=fbm(dir(a)*7.0+dir(e*0.66));
    float intensity=(0.60+0.19*tour+0.36*blaze+0.27*bloom);
    float veil=opacity*start;
    float dim=1.0-ramp(0.14,0.83,clearing)*dustNoise(dir(a)*72.0)*1.6;
    float broken=sat(dim)*veil;
    // The broken mirror reflects the actual nether and islands under the glass.
    if(b>0.0&&b<152.0*k && r>2.0){
        float fade=ramp(144.0*k,34.0*k,b)*grow*skirt*veil;
        vec2 facet=cell((q+vec2(12.0,-8.0))/(43.0*k));
        float delta=facet.y-0.5;
        float seam=facet.x*43.0*k;
        float flake=pow(facet.y,3.0);
        vec2 push=dir(a+delta*3.0)*(3.0+flake*9.0)*k;
        vec3 bend=vec3(texture(scene_color,coord+push*0.68*step_uv).r,texture(scene_color,coord+push*step_uv).g,texture(scene_color,coord+push*1.4*step_uv).b);
        float shear=gaus(b-11.0*k,37.0*k)*fade;
        c=mix(c,bend,0.76*shear);
        vec3 glass=mix(moon,silk,facet.y);
        float fine=edge(seam,0.46)*(0.20+0.49*flake);
        float fillet=gaus(seam,1.28)*ramp(0.83,0.99,facet.y);
        float shine1=0.24+0.76*pow(0.5+0.5*sin(a*8.0+3.0*facet.y-e*5.0),4.0);
        shine+=glass*(fine+fillet+0.092*flake+0.21*flake*shine1)*fade*(0.31+0.58*shine1)*ramp(137.0*k,43.0*k,b);
        shine+=prism*0.077*shear;
        shine+=mix(moon,lip,tour)*(0.14+0.13*tour+0.19*blaze+0.11*bloom)*gaus(b,44.0*k)*fade;
    }
    // Pearl double edge with an etched bead nestled between the two threads.
    float f=b/k;
    float braid=0.5+0.5*cos(theta*216.0+f*0.56);
    float threads=edge(b-0.95*k,0.93)+0.73*edge(b-7.5*k,0.50)+0.57*edge(b-4.3*k,0.47)*braid;
    shine+=lip*(threads*skirt+heat(b-1.0,5.0*k)*0.53+0.14*gaus(b,15.0*k))*intensity*broken;
    shine+=moon*gaus(b,24.0*k)*(0.065+0.13*blaze)*veil;
    shine+=silk*pulse(b-0.5,1.55*k)*0.76*broken;
    float x=sector(theta,16.0)*322.0;
    float y=f-17.0;
    float v=abs(x);
    float bright=pow(0.5+0.5*cos(theta*4.0+e*3.1),4.0);
    if(grow>0.0&&abs(f)<98.0) {
        // A set of cut-glass blades, lit differently on each of four facets.
        float gem=v/8.0+abs(y)/17.0;
        float body=ramp(1.09,0.96,gem);
        float facets=(x<0.0? 0.23:0.70)+(y<0.0? 0.35:0.0);
        float rib=edge((gem-1.0)*7.0*k,0.58);
        float needle=edge(x*k,0.51)*ramp(47.0,26.0,f)*ramp(-2.0,5.0,f);
        vec3 cut=mix(prism,silk,ramp(-4.0,2.0,x));
        shine+=(cut*(body*facets+needle*0.63)+lip*rib*0.92)*grow*broken*(0.73+0.38*blaze);
        float inlay=edge((v/13.0+abs(f-19.0)/21.0-1.0)*11.0*k,0.55)*ramp(5.0,16.0,f);
        float wing=edge((f-8.0-14.0*pow(max(0.0,1.0-v/42.0),2.0))*k,0.56)*ramp(6.0,13.0,v);
        float spear=edge((f-20.0+v*0.41)*k,0.51)*ramp(32.0,19.0,v)*ramp(3.0,7.0,v);
        shine+=lip*(inlay*0.92+wing*0.88+spear*0.76)*grow*broken;
        float xs=sector(theta+pi/16.0,16.0)*322.0;
        float bead=abs(xs)+abs(f-10.0)*0.67;
        shine+=silk*(edge((bead-5.0)*k,0.64)+ramp(3.1,0.5,bead))*grow*broken;
        // Quieter counter-rotating tracery frees the interior to show the shattering islands.
        float x2=sector(other,12.0)*322.0;
        float v2=abs(x2);
        float tail=edge((f-43.0+0.004*v2*v2)*k,0.51)*ramp(57.0,32.0,v2)*ramp(4.0,15.0,v2);
        float sliver=edge((v2+abs(f-43.0)*0.61-7.0)*k,0.6);
        float point2=ramp(4.0,2.0,v2+abs(f-43.0)*0.47);
        shine+=mix(prism,moon,0.48)*(tail+sliver+point2)*(0.44+0.44*ripple)*broken*grow;
        float flare0=bright*grow*broken;
        shine+=silk*(spark(vec2(x,y),22.0)+gaus(length(vec2(x,y)),13.0)*0.55)*flare0;
        shine+=lip*(0.30*blaze+0.17*ripple)*gaus(f-9.0,21.0)*broken;
    }
    // Glints travel clockwise along the edge, with a final refraction at full radius.
    vec2 lens=q-dir(a-sector(a-e*1.9,3.0))*(R-2.0*k);
    shine+=(flare(rot(pi*0.5-a)*lens,31.0*k)*0.56+gaus(length(lens),14.0*k)*0.17)*silk*broken*grow;
    float crack=gaus(b-79.0*k*clearing,3.0*k)+0.23*gaus(b-71.0*k*clearing,13.0*k);
    shine+=moon*crack*bloom*(0.36+0.44*tour);
    shine+=veil*0.16*silk*gaus(b-17.0*k,66.0*k)*bloom;
    shine+=birth*(silk*flare(q,146.0)+moon*flare(rot(1.05)*q,93.0)+silk*gaus(r,64.0)*0.47);
    return lit(c,shine*0.92*mix(1.0,ramp(-80.0,-42.0,b),ramp(0.3,0.48,e)));
}

void fragment() {
    vec2 q = (UV - 0.5) * (2.0 * half_span);
    vec2 step_uv = SCREEN_PIXEL_SIZE / max(fwidth(q), vec2(0.0001));
    vec3 surface = texture(scene_color, SCREEN_UV).rgb;
    COLOR = vec4(clamp(nova(q, surface, SCREEN_UV, step_uv), vec3(0.0), vec3(1.0)), 1.0);
}
