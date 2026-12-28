shader_type canvas_item;
render_mode unshaded, blend_add;

uniform bool corrupted = false;

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float radius = length(p);
	float angle = atan(p.y, p.x);
	float shimmer = 0.60 + 0.40 * sin(TIME * 2.2 + angle * 3.0);
	float ring = exp(-pow((radius - 0.67) * 9.0, 2.0));
	float glow = exp(-pow((radius - 0.72) * 4.8, 2.0));
	vec3 light = mix(vec3(0.40, 0.47, 1.0), vec3(0.28, 0.90, 1.0), shimmer);
	if (corrupted) light = mix(vec3(0.65, 0.12, 1.0), vec3(1.0, 0.42, 0.98), shimmer);
	COLOR = vec4(light, (ring * 0.24 + glow * 0.16) * (0.6 + shimmer * 0.4));
}
