shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform vec2 fist_uv = vec2(0.82, 0.50);
uniform float reach_uv = 0.78;
uniform float age = 0.0;
uniform float thrust = 0.0;

void fragment() {
	float travel = (fist_uv.x - UV.x) / reach_uv;
	float tip = mix(0.19, 1.07, thrust);
	float extension = 1.0 - smoothstep(tip - 0.038, tip + 0.021, travel);
	float break_up = smoothstep(0.081, 0.157, age);
	float tail = smoothstep(break_up * 0.68 - 0.082, break_up * 0.78 - 0.011, travel);
	float flutter = sin(travel * 30.0 - age * 103.0) * sin(travel * 17.0 + age * 63.0);
	vec2 sample_uv = UV + vec2(0.0, flutter * 0.0065 * smoothstep(0.10, 0.54, travel));
	vec4 painted = texture(TEXTURE, sample_uv);
	float opacity = smoothstep(0.012, 0.98, painted.a) * extension * tail * (1.0 - smoothstep(0.133, 0.204, age));
	COLOR = vec4(painted.rgb, opacity);
}
