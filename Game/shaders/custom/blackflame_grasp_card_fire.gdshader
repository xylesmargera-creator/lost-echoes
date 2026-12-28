shader_type canvas_item;
render_mode unshaded;

uniform float progress : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise2(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), f.x),
		mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = UV;
	float scroll = 4.2 * progress;
	float billow = noise2(vec2(p.x * 7.1, p.y * 4.4 + scroll));
	float curls = noise2(vec2(p.x * 17.0 + billow * 1.7, p.y * 7.4 + scroll * 1.6));
	float smoke = noise2(vec2(p.x * 3.6 + curls * .65, p.y * 5.8 + scroll * .7));
	float rise = smoothstep(0.0, .57, progress);
	float front = 1.10 - 1.30 * rise + (billow - .5) * .33 + (curls - .5) * .13;
	float depth = p.y - front;
	float engulf = smoothstep(-.012, .047, depth);
	float start = smoothstep(0.0, .055, progress);
	float fade = 1.0 - smoothstep(.58, 1.0, progress);

	// Billows warp the veil's silhouette. The palette is neutral ash and
	// charcoal, with small pale sparks near the rising flame front.
	vec2 ripple = vec2(curls - .5, smoke - .5) * .11;
	vec2 from_edge = vec2(.51, .52) - abs(p - .5 + ripple);
	float outline = smoothstep(0.0, .13, from_edge.x) * smoothstep(0.0, .10, from_edge.y);
	float tip = (1.0 - smoothstep(.008, .083, abs(depth))) * smoothstep(.36, .68, billow);
	float fold = smoothstep(.62, .88, curls) * smoothstep(.38, .77, smoke);
	vec3 soot = mix(vec3(.012, .014, .019), vec3(.20, .21, .23), fold);
	vec3 color = mix(soot, vec3(.66, .67, .69), tip * .62);
	vec2 soot_cell = vec2(p.x * 24.0, p.y * 21.0 + scroll * 2.2);
	float ash = (1.0 - smoothstep(.035, .105, length(fract(soot_cell) - .5)))
		* step(.86, hash(floor(soot_cell)));
	float ash_alpha = ash * smoothstep(-.15, .10, depth) * .6;
	color = mix(color, vec3(.76, .77, .79), ash);
	COLOR = vec4(color, max(engulf * .96, ash_alpha) * outline * start * fade);
}
