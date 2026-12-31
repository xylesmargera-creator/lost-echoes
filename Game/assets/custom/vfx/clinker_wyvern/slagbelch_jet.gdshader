shader_type canvas_item;
render_mode unshaded;

// The cast's BackBufferCopy captures the current arena behind this effect.
uniform sampler2D arena : hint_screen_texture, repeat_disable, filter_linear;
uniform vec4 region;
uniform vec2 nozzle;
uniform vec2 grille;
uniform vec2 relay;
uniform vec2 contact;
uniform float bridge_y;
uniform float power;
uniform float charge_time;
uniform bool releasing;
uniform float flight = 0.18;
uniform float age;
uniform float last_hit = -100.0;
uniform float stop_time = 10000.0;

const vec3 gold=vec3(1,0.51,0.06);
const vec3 ember=vec3(1,0.22,0.022);
float hash(vec2 p) {
	vec3 a=fract(vec3(p.xyx)*vec3(0.1031,0.1030,0.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float flow_noise(vec2 p) {
	vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.0),f.x),f.y);
}
float sq(float x) { return x*x; }
float gauss(vec2 r) { return exp(-dot(r,r)); }
vec3 illuminate(vec3 base,vec3 color,float intensity) {
	return 1.0-(1.0-base)*exp(-color*intensity);
}
float ss(float a,float b,float x) { return smoothstep(a,b,x); }

vec3 charge(vec3 c, vec2 p) {
	float a = ss(-1.0, 0.53, charge_time);
	vec2 r = p - nozzle;
	c = illuminate(c, vec3(1.0,0.28,0.01), 1.6 * gauss((p-grille)/vec2(34.0,32.0)) * a);
	if (charge_time < 0.0) return c;
	float f = ss(0.0, 0.86, charge_time);
	c = illuminate(c, ember, gauss((p-relay)/32.0) * 1.55);
	c = illuminate(c, vec3(1.0,0.27,0.01), gauss(r/44.0) * 1.45*f);
	c = illuminate(c, vec3(1.0,0.74,0.3), gauss(r/10.0) * 4.0*f);
	return illuminate(c, gold, gauss(r/vec2(51.0,1.4)) * f*f*0.83);
}

vec3 melt(vec2 p, vec2 screen_uv, vec2 uv_step) {
	vec2 basis = contact - nozzle;
	float d = max(length(basis), 1.0);
	vec2 ax = basis/d;
	vec2 r = p - nozzle;
	float x = dot(r, ax);
	float y = dot(r, vec2(-ax.y, ax.x));
	float u = x/d;
	float t = age;
	float front = d * (t/flight);
	float rear = d * ((t-stop_time)/0.195);
	// Initial pressure travels with the head. Each actual hit triggers a new
	// surge down the lane without depending on a fixed attack duration.
	float since_hit = age - last_hit;
	float wave = exp(-sq((t - u*flight)/0.05))
			   + exp(-sq((since_hit - u*0.33)/0.055));
	float hot = exp(-sq(since_hit/0.11));
	float shock = exp(-sq(since_hit/0.048));
	float core = ss(-0.012,0.035,t) * (1.0-ss(stop_time,stop_time+0.052,t));
	float spray = ss(flight-0.03,flight+0.02,t) * (1.0-ss(stop_time+0.12,stop_time+0.31,t));
	float transit=ss(-40.0,40.0,front-x)*(1.0-ss(-30.0,45.0,rear-x))*ss(-50.0,0.0,x)*(1.0-ss(d,d+28.0,x));
	float flow=t*(790.0+130.0*power);
	float heat=transit*exp(-sq(y/65.0));
	vec2 samplep=p;
	float air=ss(20.0,59.0,abs(y))*heat;
	samplep+=vec2(flow_noise(vec2(p.x*0.037,p.y*0.031+t*3.0)),flow_noise(vec2(p.x*0.043,p.y*0.055+t*4.0)))-0.5;
	samplep=mix(p,samplep,air*6.0);
	vec3 c = textureLod(arena, screen_uv + (samplep-p)*uv_step, 0.0).rgb;
	c = illuminate(c, vec3(1.0,0.28,0.01), gauss((p-grille)/vec2(34.0,32.0)) * 1.6 * (1.0-ss(0.0,0.22,t)));
	c=illuminate(c,ember,heat*0.56);
	c=illuminate(c,ember,gauss(r/vec2(63.0,46.0))*core*(0.87+0.35*wave));
	c=illuminate(c,vec3(1,0.3,0.03),gauss((p-contact)/vec2(69,51))*(spray*0.33+1.12*hot));
	// Wide, dim moving reflection on the upper surface of the foundry walkway.
	vec2 floorVec=p-vec2(p.x,bridge_y);
	float footprint=exp(-sq(floorVec.y/10.0))*(0.5+0.55*flow_noise(vec2(p.x*0.014,p.y*0.4)));
	float reflectWave=transit*(0.5+0.4*wave)+exp(-sq((p.x-contact.x)/95.0))*(0.6*hot+0.72*spray);
	c=illuminate(c,vec3(1,0.24,0.013),footprint*reflectWave);
	float flare=ss(0.0,73.0,x);
	float rise=ss(-28.0,15.0,front-x), die=ss(-38.0,40.0,x-rear);
	if (x>=-2.0 && x<=d+55.0 && abs(y)<106.0 && rise*die>0.001) {
		float s=x-flow;
		float offset=4.0*sin(s*0.039+t*3.0)+3.1*sin(s*0.083-t*4.5);
		float tilt=2.7*sin(s*0.023+t*7.0)+2.2*sin(s*0.050-t*5.0);
		float pull=4.0*sin(x*0.024-t*12.0)+4.0*cos(x*0.014+t*15.0);
		float v=y+flare*tilt;
		vec2 st=vec2(s*0.012, (v+offset*0.57)*0.053);
		float body=flow_noise(st+vec2(0.31,3.8));
		float vein=flow_noise(st*vec2(1.7,1.88)+vec2(0.5*t,body*0.94));
		float fleck=flow_noise(st*vec2(3.0,4.0)+vec2(t*0.3,vein));
		float n=(body-0.50)*0.61+(vein-0.50)*0.29+(fleck-0.5)*0.1;
		float w=8.0+flare*(18.0+u*4.2+power*6.4+wave*7.7+pull*0.23+7.5*ss(0.86,1.0,u));
		float thickness=1.0-abs(v)/w+n*1.30*flare;
		// Erode the closing stream from within as the pressure falls.
		float headDist=front-x-(abs(v)*0.84)-22.0*(1.0-vein)+12.0;
		float tailDist=x-rear-abs(v)*1.34+(body-0.5)*72.0+(fleck-0.5)*22.0;
		float alpha=ss(-0.045,0.016,thickness)*ss(-1.0,1.0,x)*ss(-4.0,2.0,headDist)*ss(-6.0,1.0,tailDist);
		alpha*=1.0-ss(d-11.0,d+16.0,x+abs(v)*0.44-10.0*n);
		float shear=(1.0-ss(0.0,65.0,tailDist));
		alpha*=ss(0.02,0.085,body+vein*0.31-shear*0.41);
		float edgeTemp=ss(-0.02,0.47,thickness);
		float k=thickness*0.69+vein*0.36+fleck*0.125+wave*0.155+power*0.055-0.275;
		float crack=abs(flow_noise(st*vec2(1.46,1.9)+vec2(2.2,vein*1.38+body*0.54))-0.50);
		k+=0.18*(1.0-ss(0.008,0.11,crack))*edgeTemp;
		k-=0.17*ss(0.24,0.45,crack);
		float white=ss(0.72,0.985,k);
		// Bands of cooling slag, liquid orange and white metal, biased toward the core.
		vec3 col=mix(vec3(0.47,0.044,0.017),vec3(0.86,0.114,0.028),ss(-0.14,-0.07,k));
		col=mix(col,vec3(1.0,0.254,0.019),ss(0.048,0.107,k));
		col=mix(col,vec3(1.0,0.495,0.044),ss(0.224,0.28,k));
		col=mix(col,vec3(1.0,0.754,0.095),ss(0.414,0.469,k));
		col=mix(col,vec3(1.0,0.925,0.44),ss(0.58,0.65,k));
		col=mix(col,vec3(1.0,1.0,0.89),white);
		// Floating flecks of dark crust in the colder folds.
		float crust=ss(0.632,0.686,vein*0.76+fleck*0.24)*ss(0.10,0.18,thickness)*(1.0-ss(0.41,0.70,thickness));
		col=mix(col,vec3(0.46,0.057,0.024),crust*0.87);
		float seam=ss(0.28,0.50,k)*(1.0-ss(0.50,0.72,k))*ss(0.65,0.73,body*0.47+fleck*0.53);
		col=mix(col,vec3(1.0,0.95,0.49),seam*0.82);
		c=mix(c,col,alpha);
		float gloss=exp(-sq((v+offset*0.5)/(w*0.5)))*alpha;
		c=illuminate(c,vec3(1.0,0.63,0.18),gloss*mix(0.10,0.30,power));
		// Detached stretched rivulets and fragments of cooling crust.
		float j=abs(y)-w-5.0;
		float extra=ss(3.0,10.0,j)*(1.0-ss(11.0,23.0+power*5.0,j));
		float shred=ss(0.648,0.699,vein*0.55+body*0.3+fleck*0.15)*extra*transit*flare;
		c=mix(c,mix(vec3(0.76,0.086,0.011),vec3(1.0,0.67,0.095),ss(0.62,0.95,vein)),shred);
	}
	vec2 q=p-contact;
	float dist=length(q);
	float pool=flow_noise(q*0.056+vec2(t*6.0,-t*3.0));
	float bearing=atan(q.y,q.x+0.0001);
	float splash=sq(0.5+0.5*sin(bearing*8.0+t*7.0+3.0*pool));
	float spot=dist/(13.0+hot*(14.0+splash*26.0)+power*4.0)+0.52*(pool-0.5);
	float head=(1.0-ss(0.68,1.2,spot))*spray;
	c=mix(c,mix(vec3(0.94,0.24,0.013),vec3(1.0,0.94,0.52),ss(0.06,0.90,0.93-spot+0.43*pool+hot*0.21)),head);
	c=illuminate(c,vec3(1.0,0.68,0.22),gauss(q/vec2(28.0,21.0))*shock*1.72);
	c=illuminate(c,gold,gauss(q/vec2(48.0,3.0))*shock*0.29);
	c=illuminate(c,gold,gauss(r/vec2(25.0,12.0))*core*(1.3+wave));
	return c;
}

void fragment() {
	vec2 p = region.xy + UV * region.zw;
	vec2 uv_step = SCREEN_PIXEL_SIZE / max(fwidth(p), vec2(0.001));
	vec3 color;
	if (releasing) {
		color = melt(p, SCREEN_UV, uv_step);
	} else {
		color = charge(textureLod(arena, SCREEN_UV, 0.0).rgb, p);
	}
	COLOR = vec4(color, 1.0);
}
