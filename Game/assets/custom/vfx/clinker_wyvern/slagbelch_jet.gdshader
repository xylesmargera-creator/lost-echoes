shader_type canvas_item;
render_mode unshaded;

uniform vec2 viewport_size = vec2(1280.0, 720.0);
uniform vec2 nozzle;
uniform vec2 contact;
uniform float age;
uniform float impact_age = 1.0;
uniform float strength = 1.0;
uniform float leading_edge;
uniform float trailing_edge;

float grain(vec2 cell) {
	return fract(sin(dot(cell, vec2(75.27, 49.61))) * 17563.224);
}

float cut_noise(vec2 position) {
	vec2 cell = floor(position);
	vec2 weight = fract(position);
	weight = weight * weight * (3.0 - 2.0 * weight);
	float low = mix(grain(cell), grain(cell + vec2(1.0, 0.0)), weight.x);
	float high = mix(grain(cell + vec2(0.0, 1.0)), grain(cell + vec2(1.0, 1.0)), weight.x);
	return mix(low, high, weight.y);
}

void fragment() {
	vec2 lane = contact - nozzle;
	float distance_to_target = max(length(lane), 1.0);
	vec2 forward = lane / distance_to_target;
	vec2 side = vec2(-forward.y, forward.x);
	vec2 offset = UV * viewport_size - nozzle;
	float distance_along = dot(offset, forward);
	float position = clamp(distance_along / distance_to_target, 0.0, 1.0);
	float visual_scale = viewport_size.y / 720.0;
	float traveling = distance_along / visual_scale - age * 940.0;
	float pass = max(0.0, sin((position - age / 0.18) * 6.283185));
	float edge_break = cut_noise(vec2(traveling * 0.058, 2.4)) - 0.5;
	float sideways = dot(offset, side) / visual_scale;
	float nozzle_flare = smoothstep(0.0, 0.17, position);
	float half_width = mix(7.0, 32.0, nozzle_flare) + (edge_break * 2.8 + pass * 1.2) * nozzle_flare;
	float edge = abs(sideways) / half_width;
	float front = 1.0 - smoothstep(-0.015, 0.037, position - leading_edge);
	float tail = smoothstep(-0.012, 0.035, position - trailing_edge);
	// Spread the last part of the jet into the spray, with a rounded, turbulent nose.
	float lip = (11.0 + edge_break * 5.0 - 26.0 * pow(edge, 1.7)) * visual_scale;
	float contact_fade = 1.0 - smoothstep(-34.0 * visual_scale, 0.0,
		distance_along - distance_to_target - lip);
	float ends = smoothstep(-2.0, 3.0, distance_along) * contact_fade;
	float opacity = (1.0 - smoothstep(0.86, 1.06, edge)) * front * tail * ends * strength;
	float flow = cut_noise(vec2(traveling * 0.028, sideways * 0.12));
	float heat = (1.0 - edge) * 0.84 + flow * 0.31 + pass * 0.14;
	vec3 color = vec3(0.64, 0.095, 0.025);
	if (heat > 0.22) { color = vec3(0.91, 0.22, 0.035); }
	if (heat > 0.48) { color = vec3(1.0, 0.43, 0.055); }
	if (heat > 0.65) { color = vec3(1.0, 0.66, 0.12); }
	if (heat > 0.87) { color = vec3(1.0, 0.86, 0.34); }
	if (heat > 1.03) { color = vec3(1.0, 0.95, 0.64); }
	// A compact boiling footprint bridges the jet to its detached molten droplets.
	float impulse = 1.0 - smoothstep(0.025, 0.18, impact_age);
	float active = smoothstep(0.88, 1.0, leading_edge) * strength;
	vec2 local = vec2((distance_along - distance_to_target) / visual_scale + 8.0, sideways);
	vec2 contact_size = mix(vec2(20.0, 24.0), vec2(33.0, 39.0), impulse);
	float turbulence = cut_noise(local * 0.083 + vec2(age * 11.0, -age * 5.0));
	float contact_edge = length(local / contact_size) + turbulence * 0.29 - 0.11;
	float footprint = (1.0 - smoothstep(0.58, 1.10, contact_edge)) * active * mix(0.44, 0.92, impulse);
	float incandescence = (1.0 - contact_edge) * 0.59 + turbulence * 0.44 + impulse * 0.11;
	vec3 contact_color = mix(vec3(0.73, 0.13, 0.026), vec3(1.0, 0.53, 0.12), smoothstep(0.11, 0.62, incandescence));
	contact_color = mix(contact_color, vec3(1.0, 0.83, 0.36), smoothstep(0.59, 0.87, incandescence));
	float alpha = opacity * (1.0 - footprint) + footprint;
	vec3 combined = (color * opacity * (1.0 - footprint) + contact_color * footprint) / max(0.001, alpha);
	COLOR = vec4(combined, alpha);
}
