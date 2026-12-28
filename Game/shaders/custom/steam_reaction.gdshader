shader_type canvas_item;
render_mode unshaded;
uniform float age = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(27.137, 95.266))) * 22691.251);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float wisp(vec2 p, float outlet, float phase, float drift) {
	float height = max(0.0, p.y);
	float travel = age * 1.5 - height;
	float winding = height * (drift + 0.15 * sin(height * 8.0 - age * 7.0 + phase));
	float width = 0.022 + 0.065 * height;
	float edge = abs(p.x - outlet - winding) / width;
	float breakup = noise2(vec2(p.x * 17.0 + phase, travel * 14.0));
	float shape = 1.0 - smoothstep(0.03, 1.0, edge + 0.54 * (0.5 - breakup));
	float head = smoothstep(-0.02, 0.16, travel);
	float taper = smoothstep(0.0, 0.08, p.y) * (1.0 - smoothstep(0.42, 0.74, height));
	return shape * head * taper * mix(0.49, 1.0, breakup);
}

void fragment() {
	vec2 p = vec2(UV.x - 0.5, 0.93 - UV.y);
	float jets = wisp(p, -0.13, 1.7, -0.09) * 0.53
		+ wisp(p, 0.09, 3.1, 0.11) * 0.48
		+ wisp(p, -0.015, 0.2, 0.02) * 0.37;
	float pressure = smoothstep(0.0, 0.10, age) * (1.0 - smoothstep(0.23, 1.05, age));
	COLOR = vec4(vec3(0.97, 0.965, 0.94), jets * pressure);
}
