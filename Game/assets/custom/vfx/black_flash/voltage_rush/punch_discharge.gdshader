shader_type canvas_item;
render_mode unshaded, blend_add;

uniform float age = 0.0;
uniform float thrust = 0.0;
uniform float bend = 1.0;
uniform bool fore_shock = false;

const vec3 VIOLET = vec3(0.35, 0.07, 0.93);
const vec3 LILAC = vec3(0.67, 0.34, 1.0);
const vec3 GOLD = vec3(1.0, 0.61, 0.09);
const vec3 IVORY = vec3(1.0, 0.95, 0.70);

float random_cell(float x) {
	return fract(sin(x * 91.271 + 31.731) * 43758.5453);
}

float angular_noise(float x) {
	float i = floor(x);
	return mix(random_cell(i), random_cell(i + 1.0), fract(x));
}

float profile(float distance, float width) {
	float normalized = distance / width;
	return exp(-normalized * normalized);
}

float channel(float x, float time) {
	float form = (angular_noise(x * 12.3 - time * 8.0 + bend * 29.0) - 0.5) * 0.27;
	float filament = (angular_noise(x * 35.1 - time * 19.0 + 26.0) - 0.5) * 0.10;
	return smoothstep(0.0, 0.30, x) * (form + filament + bend * x * 0.13);
}

vec3 arc_light(float distance, float thickness, vec3 tint) {
	return profile(distance, thickness * 5.2) * VIOLET * 0.31
		+ profile(distance, thickness * 1.9) * tint * 0.54
		+ profile(distance, thickness) * IVORY * 0.91;
}

void fragment() {
	if (fore_shock) {
		// The separate foreground rect is centered on the knuckles at contact.
		vec2 local = (UV - vec2(0.5)) * vec2(176.0, 202.0);
		float expansion = smoothstep(0.009, 0.091, age);
		vec2 radius = mix(vec2(14.0, 17.0), vec2(51.0, 78.0), expansion);
		vec2 pressure_pos = local / radius;
		float outside = smoothstep(0.27, 0.78, abs(pressure_pos.y));
		float alive = smoothstep(0.008, 0.031, age) * (1.0 - smoothstep(0.073, 0.146, age));
		float border = abs(length(pressure_pos) - 1.0);
		float broken = 0.51 + 0.49 * angular_noise(local.x * 0.08 + local.y * 0.065 - age * 176.0);
		vec3 light = VIOLET * profile(border, 0.21) * 0.67 + GOLD * profile(border, 0.073) * 0.92;
		float edge = 1.0 - smoothstep(0.42, 0.50, abs(UV.y - 0.5));
		COLOR = vec4(clamp(light * outside * alive * broken, vec3(0.0), vec3(1.0)), edge);
	} else {
		vec2 pixel = UV * vec2(245.0, 202.0) - vec2(209.0, 101.0);
		float x = -pixel.x / 168.0;
		float y = pixel.y / 76.0;
		float time = age * 8.0;
		float front = mix(0.23, 1.045, thrust);
		float leave = smoothstep(0.046, 0.112, age);
		float trail_open = smoothstep(-0.02 + leave * 0.65, 0.042 + leave * 0.68, x);
		float front_open = 1.0 - smoothstep(front - 0.045, front + 0.026, x);
		float live = (1.0 - smoothstep(0.067, 0.129, age)) * trail_open * front_open;
		float axis = channel(x, time);
		float trunk = y - axis;
		float tip = profile(x - front + 0.095, 0.115) * live;
		float thickness = mix(0.060, 0.031, smoothstep(0.08, 1.0, x));

		// This narrow flash starts against the fist, then the brighter tip follows the leading edge.
		float muzzle = 1.0 - smoothstep(0.021, 0.068, age);
		vec3 light = IVORY * profile(x, 0.094) * profile(y, 0.142) * muzzle;
		light += GOLD * profile(x, 0.17) * profile(y, 0.25) * muzzle * 0.53;
		light += VIOLET * profile(x - 0.12, 0.21) * profile(y, 0.39) * muzzle * 0.40;
		light += live * arc_light(trunk, thickness, GOLD) * (0.25 + 0.23 * tip);
		light += tip * profile(trunk, 0.11) * GOLD * 0.53;
		// Successive forks split beyond the contact and linger as the central channel breaks up.
		float residue = smoothstep(0.027, 0.065, age) * (1.0 - smoothstep(0.091, 0.184, age));
		for (int i = 0; i < 4; i++) {
			float branch_id = float(i);
			float split = 0.27 + branch_id * 0.125;
			float length = 0.68 - branch_id * 0.075;
			float along = (x - split) / length;
			float side = mod(branch_id, 2.0) == 0.0 ? bend : -bend;
			float fan = side * along * (0.34 + 0.15 * mod(branch_id, 3.0));
			float jitter = (angular_noise(x * (19.0 + branch_id * 3.0) - time * 16.0 + branch_id * 17.0) - 0.5)
				* smoothstep(0.0, 0.67, along) * 0.23;
			float strand = y - channel(split, time) - fan - jitter;
			float open = smoothstep(-0.045, 0.12, along) * (1.0 - smoothstep(0.66, 1.03, along)) * front_open;
			float fire = (live * 0.76 + residue * (0.65 + 0.21 * sin(x * 49.0 - time * 28.0 + branch_id))) * open;
			light += arc_light(strand, mix(0.027, 0.011, clamp(along, 0.0, 1.0)), i == 1 ? GOLD : LILAC) * fire;
		}

		float tail = residue * (0.43 + 0.30 * sin(x * 32.4 - time * 31.0))
			* smoothstep(0.28, 0.54, x) * (1.0 - smoothstep(0.81, 1.11, x));
		light += LILAC * profile(trunk, 0.075) * tail * 0.61;
		float edge = (1.0 - smoothstep(0.40, 0.50, abs(UV.y - 0.5))) * (1.0 - smoothstep(0.89, 1.0, UV.x));
		COLOR = vec4(clamp(light, vec3(0.0), vec3(1.0)), edge);
	}
}
