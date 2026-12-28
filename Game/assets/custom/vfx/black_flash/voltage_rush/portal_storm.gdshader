shader_type canvas_item;
render_mode unshaded, blend_add;

uniform float phase = 0.0;
uniform float scan = 1.12;
uniform bool arrival = false;

const vec3 VIOLET = vec3(0.35, 0.08, 0.76);
const vec3 LILAC = vec3(0.68, 0.43, 1.0);
const vec3 GOLD = vec3(1.0, 0.52, 0.075);
const vec3 IVORY = vec3(1.0, 0.91, 0.69);

float random_cell(vec2 p) {
	vec3 h = fract(vec3(p.xyx) * 0.1031);
	h += dot(h, h.yzx + 33.33);
	return fract((h.x + h.y) * h.z);
}

float noise_field(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(random_cell(i), random_cell(i + vec2(1.0, 0.0)), u.x),
		mix(random_cell(i + vec2(0.0, 1.0)), random_cell(i + vec2(1.0)), u.x), u.y);
}

float gaussian(float distance, float width) {
	float t = distance / width;
	return exp(-t * t);
}

// Render the front and back edges at different intensities, with hot breaks walking around the rim.
vec3 plasma_ring(vec2 p, float y, float radius, float depth, float energy, float t, vec3 tint) {
	vec2 ellipse = vec2(p.x / radius, (p.y - y) / depth);
	float angle = atan(ellipse.y, ellipse.x + 0.00001);
	float plasma = noise_field(vec2(angle * 4.7 - t * 3.6, y * 4.0 + t * 1.7));
	float distance = length(ellipse) - (1.0 + (plasma - 0.5) * 0.065);
	float front = 1.0 - smoothstep(-0.78, 0.22, ellipse.y);
	float patches = mix(0.24, 1.0, smoothstep(0.26, 0.76, plasma));
	float rim = gaussian(distance, 0.030) * patches;
	float fringe = gaussian(distance, 0.155);
	return energy * ((0.18 + front * 0.20) * tint * fringe
		+ (0.32 + front * 0.42) * mix(tint, IVORY, plasma * 0.58) * rim);
}

// Multiple scales of filtered noise keep the strand irregular between its moving branch points.
float channel_center(float h, float t) {
	return 0.09 * sin(h * 8.6 - t * 4.1)
		+ 0.54 * (noise_field(vec2(h * 9.7 - t * 2.0, t * 3.3)) - 0.5)
		+ 0.18 * (noise_field(vec2(h * 29.0 + t * 0.8, 12.0 + t * 2.1)) - 0.5);
}

vec3 fork_light(float distance, float strength) {
	return strength * (gaussian(distance, 0.130) * VIOLET * 0.27
		+ gaussian(distance, 0.046) * GOLD * 0.49 + gaussian(distance, 0.016) * IVORY * 0.84);
}

void fragment() {
	vec2 p = (UV * vec2(440.0, 450.0) - vec2(220.0, 365.0)) / 110.0;
	p.y = -p.y;
	float t = phase * (arrival ? 1.65 : 3.1);
	float opening = smoothstep(0.015, 0.27, phase);
	float closing = smoothstep(arrival ? 0.67 : 0.79, 1.0, phase);
	float envelope = opening * (1.0 - closing);
	float height = mix(0.35, 2.70, smoothstep(0.045, 0.35, phase));
	float scan_height = (1.0 - clamp(scan, 0.0, 1.0)) * 2.23;
	float radius = mix(0.35, 1.08, opening) * mix(1.0, 0.60, closing);
	float vertical = smoothstep(-0.15, 0.20, p.y) * (1.0 - smoothstep(height - 0.24, height + 0.16, p.y));
	float endpoint = gaussian(p.y - scan_height, 0.28);
	float release = gaussian(phase - (arrival ? 0.24 : 0.82), arrival ? 0.12 : 0.10);
	float lateral = gaussian(p.x, radius * 0.86);
	float gas = noise_field(p * vec2(6.5, 3.4) + vec2(t * 0.8, -t * 2.1)) * 0.65
		+ noise_field(p * vec2(17.0, 13.0) + vec2(-t * 1.4, t * 1.2)) * 0.35;
	vec3 light = VIOLET * lateral * vertical * (0.11 + 0.23 * gas + endpoint * 0.17);
	light += LILAC * lateral * gaussian(p.y + 0.09, 0.22) * (0.15 + release * 0.18);

	float threads = noise_field(vec2(p.x * 32.0 + p.y * 1.3, t * 1.7));
	float strands = smoothstep(0.68, 0.96, threads) * vertical * gaussian(p.x, radius * 0.55);
	light += mix(LILAC, GOLD, gas) * strands * (0.14 + 0.42 * endpoint);

	float center = channel_center(p.y, t);
	float energy = vertical * (0.28 + 0.37 * endpoint + 0.44 * release);
	light += fork_light(p.x - center, energy);
	for (int i = 0; i < 4; i++) {
		float branch_id = float(i);
		float junction = height * (0.16 + 0.17 * branch_id);
		float travel = (p.y - junction) / (0.50 + branch_id * 0.065);
		float branch_alive = smoothstep(-0.07, 0.10, travel) * (1.0 - smoothstep(0.73, 1.03, travel));
		float side = mod(branch_id, 2.0) == 0.0 ? -1.0 : 1.0;
		float lateral_hook = side * radius * (travel * 0.88 + 0.22 * sin(travel * 4.0));
		float branch_center = channel_center(junction, t) + lateral_hook
			+ (noise_field(vec2(p.y * 22.0 + branch_id * 5.3, t * 3.6)) - 0.5) * 0.29 * max(0.0, travel);
		float pulse = noise_field(vec2(t * 3.7, branch_id * 4.13));
		light += fork_light((p.x - branch_center) * 1.42, energy * branch_alive * (0.32 + 0.56 * pulse));
	}

	light += plasma_ring(p, 0.014, radius * 1.05, 0.16, 0.86, t, GOLD);
	light += plasma_ring(p, 0.06, radius * 0.77, 0.12, 0.64, -t * 0.8, LILAC);
	float roof = smoothstep(0.25, 0.44, phase);
	light += plasma_ring(p, height, radius * 0.71, 0.122, roof * 0.73, -t, LILAC);
	light += plasma_ring(p, scan_height, radius * 0.90, 0.144, 0.88 + release * 0.33, t * 1.45, GOLD);
	light += plasma_ring(p, scan_height + 0.115, radius * 0.99, 0.145, 0.54, -t * 1.65, LILAC);
	light += (0.28 + 0.59 * release) * gaussian(p.x - center, 0.21) * gaussian(p.y - scan_height, 0.12) * IVORY;

	float frame_edge = 1.0 - smoothstep(0.40, 0.50, abs(UV.x - 0.5));
	COLOR = vec4(clamp(light, vec3(0.0), vec3(1.0)), envelope * frame_edge);
}
