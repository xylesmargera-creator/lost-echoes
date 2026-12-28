shader_type canvas_item;
render_mode unshaded;

uniform sampler2D nether_texture : hint_screen_texture, filter_linear, repeat_disable;
uniform float pulse : hint_range(0.0, 1.0) = 0.0;

float band(float distance_to_band, float width) {
	float unit = distance_to_band / width;
	return exp(-unit * unit);
}

void fragment() {
	vec2 offset = UV - vec2(0.5);
	float distance_from_eye = length(offset);
	vec2 outward = offset / max(distance_from_eye, 0.001);
	float radius = mix(0.038, 0.455, 1.0 - pow(1.0 - pulse, 2.3));
	float angle = atan(offset.y, offset.x + 0.0001);
	float edge = distance_from_eye - radius + 0.009 * sin(angle * 9.0 + pulse * 8.0)
		+ 0.005 * sin(angle * 17.0 - pulse * 4.0);
	float envelope = smoothstep(0.0, 0.075, pulse) * (1.0 - smoothstep(0.23, 1.0, pulse));
	float front = band(edge, 0.026);
	float trail = band(edge + 0.037, 0.042) * 0.44;
	float border = 1.0 - smoothstep(0.45, 0.499, distance_from_eye);
	vec2 shift = outward * (front - trail) * 13.0 * SCREEN_PIXEL_SIZE * envelope;
	vec3 nether = texture(nether_texture, SCREEN_UV + shift).rgb;
	vec3 violet = vec3(0.53, 0.20, 0.85);
	float seam = band(edge, 0.009);
	COLOR = vec4(nether + violet * (seam * 0.52 + trail * 0.25),
		(front * 0.86 + trail * 0.45) * envelope * border);
}
