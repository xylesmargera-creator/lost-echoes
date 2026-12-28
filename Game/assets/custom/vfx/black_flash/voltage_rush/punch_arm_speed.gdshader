shader_type canvas_item;
render_mode unshaded, blend_add;

uniform float age = 0.0;
uniform int alternate = 0;

float streak(float distance, float width) {
	float local = distance / width;
	return exp(-local * local);
}

void fragment() {
	float x = UV.x;
	float y = UV.y - 0.5;
	vec3 gold = vec3(1.0, 0.64, 0.15);
	vec3 violet = vec3(0.53, 0.13, 1.0);
	vec3 light = vec3(0.0);
	float spread_to_right = smoothstep(0.0, 0.097, age);
	float flash = 1.0 - smoothstep(0.079, 0.143, age);
	for (int i = 0; i < 7; i++) {
		float lane = float(i);
		float side = mod(lane + float(alternate), 2.0) == 0.0 ? 1.0 : -1.0;
		float reach = mix(0.78 - lane * 0.058, 0.99 - lane * 0.036, spread_to_right);
		float kink = sin(x * (29.0 + lane * 2.0) + age * 145.0 + lane * 5.2) * 0.032;
		float height = side * (0.061 + lane * 0.030) + kink * smoothstep(0.18, 0.55, x);
		float head = smoothstep(0.046 + lane * 0.021, 0.22 + lane * 0.022, x);
		float wake = (1.0 - smoothstep(reach * 0.67, reach, x)) * head;
		float packet = 0.40 + 0.60 * streak(x - mix(0.30, 0.87, spread_to_right) + lane * 0.038, 0.24);
		float distance = y - height;
		vec3 tint = i % 3 == 0 ? gold : violet;
		light += (tint * streak(distance, 0.064) * 0.23 + tint * streak(distance, 0.028) * 0.65
			+ vec3(1.0, 0.88, 0.65) * streak(distance, 0.013) * 0.45) * wake * packet;
	}
	float edge = 1.0 - smoothstep(0.38, 0.50, abs(y));
	COLOR = vec4(clamp(light, vec3(0.0), vec3(1.0)), flash * edge);
}
