shader_type canvas_item;
render_mode unshaded;

// One batch of 47 splash drops per impact, then a short repeating stream
// of fragments. Every clock is fed by the pause-aware combat presentation.
uniform vec2 nozzle;
uniform vec2 contact;
uniform float bridge_y;
uniform float unit_size;
uniform float age;
uniform float power;
uniform float hits[5];
uniform float stop_time = 10000.0;
varying vec3 detail;
varying vec2 particle_uv;

float seed_value(float j) {
	return fract(sin(j*0.7737+12.671)*17072.98);
}

void vertex() {
	float i = float(INSTANCE_ID);
	float r = seed_value(i);
	float q = seed_value(i + 739.0);
	float z = seed_value(i + 179.0);
	vec2 pos;
	vec2 motion;
	float life;
	float opacity;
	float radius;
	float stretch;
	float heat = 0.0;
	if (INSTANCE_ID < 235) {
		int beat = INSTANCE_ID / 47;
		life = age - hits[beat] - 0.053*r*r;
		vec2 dir = vec2(cos(q*TAU), sin(q*TAU));
		vec2 v = dir*(160.0+365.0*z+70.0*power) + vec2(-52.0,-54.0);
		vec2 start = contact + dir*11.0;
		pos = start + v*life + vec2(0.0,702.0*life*life);
		motion = v + vec2(0.0,1404.0*life);
		radius = (1.03+6.9*r*r*r)*(1.0+0.10*power);
		stretch = 1.28+(0.43-r)*0.4;
		if (r < 0.49) {
			radius = 0.74+r*0.95;
			stretch = 4.0+z*3.0;
			heat = 0.75;
		}
		opacity = smoothstep(0.017,0.068,life)*(1.0-smoothstep(0.24,0.43+0.135*r,life));
		heat += 0.89-1.42*life;
		// Solve the first contact analytically, then dissipate the rebound.
		float floor_y = bridge_y - min(6.0,radius);
		if (pos.y > floor_y && motion.y > 0.0) {
			float impact_speed = sqrt(v.y*v.y+2808.0*max(floor_y-start.y,0.0));
			float rebound = life - (impact_speed-v.y)/1404.0;
			float kick = -0.255*impact_speed;
			pos.y = min(floor_y,floor_y+rebound*(kick+702.0*rebound));
			motion.y = pos.y < floor_y ? kick+1404.0*rebound : 0.0;
			stretch *= 1.0+smoothstep(0.07,0.20,rebound);
			radius *= 1.0-0.56*smoothstep(0.08,0.22,rebound);
			opacity *= 0.80;
		}
		// Fade above the shoulders to keep damage numbers readable.
		opacity *= smoothstep(-103.0,-49.0,pos.y-contact.y);
	} else {
		// Recycle only while the jaws are open. Let the final drops fly out.
		float spawn = (i-235.0)/99.0*2.07 + 0.018*r;
		spawn += 2.07*floor((min(age,stop_time)-spawn)/2.07);
		life = age-spawn;
		vec2 axis = contact-nozzle;
		float distance_to_target = max(length(axis),1.0);
		vec2 lane = axis/distance_to_target;
		vec2 side = vec2(-lane.y,lane.x);
		float speed = (890.0+550.0*z)*distance_to_target/438.0;
		vec2 v = lane*speed + side*(q>0.5 ? 1.0 : -1.0)*(97.0+147.0*r+26.0*power);
		pos = nozzle + v*life + vec2(0.0,223.0*life*life);
		motion = v + vec2(0.0,446.0*life);
		radius = 1.17+3.09*z*z*z;
		stretch = 1.64+q*1.52;
		if (r < 0.38) {
			radius = 0.60+z*0.76;
			stretch = 5.0+z*7.0;
		}
		heat = 1.12-life*1.6;
		opacity = smoothstep(0.033,0.074,life)*(1.0-smoothstep(0.16,0.33,life));
		opacity *= smoothstep(-12.0,79.0,dot(contact-pos,lane));
		if (spawn < 0.0 || pos.y > bridge_y) opacity = 0.0;
	}
	particle_uv = (UV*2.0-1.0)*2.05;
	detail = vec3(heat,opacity,radius);
	vec2 dir = motion/max(length(motion),0.001);
	vec2 offset = dir*particle_uv.x*stretch + vec2(-dir.y,dir.x)*particle_uv.y;
	VERTEX = opacity < 0.01 ? vec2(-50.0) : (pos + radius*offset)*unit_size;
}

void fragment() {
	vec2 uv = particle_uv;
	float heat = detail.x;
	float d = length(vec2(uv.x,uv.y*(1.0-uv.x*0.27)));
	float aa = 0.56/detail.z;
	float alpha = 1.0-smoothstep(0.88-aa,0.95+aa,d);
	float inner = 1.0-smoothstep(0.4,0.91,d);
	vec3 surface = mix(vec3(0.64,0.064,0.005),vec3(1.0,0.334,0.012),smoothstep(0.38,1.08,heat));
	vec3 core = mix(vec3(1.0,0.37,0.014),vec3(1.0,0.99,0.53),smoothstep(0.38,1.0,heat));
	vec3 color = mix(surface,core,inner);
	color = mix(color,vec3(1.0,1.0,0.76),0.7*(1.0-smoothstep(0.04,0.44,length(uv-vec2(0.31,-0.26)))));
	float glow = 0.34*exp(-d*d*0.51)*heat;
	COLOR = vec4(color,detail.y*min(1.0,alpha+glow));
}
