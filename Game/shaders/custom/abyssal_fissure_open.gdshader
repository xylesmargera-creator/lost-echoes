shader_type canvas_item;
render_mode unshaded;

uniform float opening : hint_range(0.0, 1.0) = 0.0;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 art = texture(TEXTURE, UV);
	vec2 p = UV - vec2(0.50, 0.50);
	float tear = abs(p.y + 0.16 * p.x + 0.022 * sin(p.x * 26.0));
	float aperture = mix(-0.02, 0.79, opening);
	float revealed = 1.0 - smoothstep(aperture - 0.035, aperture + 0.017, tear);
	float growing_edge = (1.0 - smoothstep(0.0, 0.043, abs(tear - aperture)))
		* smoothstep(0.0, 0.12, opening) * (1.0 - smoothstep(0.40, 0.84, opening));
	float alpha = art.a < 0.03 ? 0.0 : (art.a > 0.97 ? 1.0 : art.a);
	COLOR = vec4(art.rgb + growing_edge * vec3(0.39, 0.13, 0.66), alpha * revealed) * tint;
}
