shader_type canvas_item;

uniform float scan = 1.15;

void fragment() {
	vec4 sprite = COLOR;
	vec2 cell = floor(UV * vec2(108.0, 148.0));
	float fleck = fract(sin(dot(cell, vec2(41.173, 17.415))) * 43758.5453);
	float height = UV.y + (fleck - 0.5) * 0.11 + 0.013 * sin(UV.x * 36.0);
	float edge = height - scan;
	float show_sprite = 1.0 - smoothstep(-0.027, 0.026, edge);
	float rim = 1.0 - smoothstep(0.0, 0.046, abs(edge));
	vec3 violet = vec3(0.65, 0.22, 1.0);
	vec3 gold = vec3(1.0, 0.79, 0.29);
	vec3 light = mix(violet, gold, smoothstep(0.36, 0.87, fleck));
	COLOR = vec4(mix(sprite.rgb, light, 0.88 * rim), sprite.a * show_sprite);
}
