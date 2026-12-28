shader_type canvas_item;
render_mode unshaded;

uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform float water_time = 0.0;
uniform float formation = 1.0;
uniform float rupture = 0.0;
uniform float impact = 0.0;

// Short, soft bands are used for reflected shapes and moving interference seams.
float band(float x, float width) {
	return 1.0 - smoothstep(0.0, width, abs(x));
}

// Small transparent bubbles travel upward at independent speeds and depths.
vec2 rising_air(vec2 p, float t) {
	float outline = 0.0;
	float glint = 0.0;
	for (int i = 0; i < 10; i++) {
		float seed = float(i);
		float phase = fract(t * (0.20 + 0.115 * fract(seed * 0.326)) + seed * 0.618);
		float y = mix(0.82, -0.83, phase);
		float x = (fract(seed * 0.713 + 0.24) - 0.5) * 1.42 * sqrt(1.0 - y*y);
		x += 0.043 * sin(t * 1.85 + seed * 2.4 - phase * 4.5);
		float bubble_size = mix(0.0105, 0.025, fract(seed * 0.378 + 0.21));
		vec2 local = (p - vec2(x,y)) / bubble_size;
		float distance_from_bubble = length(local);
		float age = smoothstep(0.0, 0.16, phase) * (1.0 - smoothstep(0.78, 1.0, phase));
		float lit_side = clamp(0.66 - 0.30 * local.x - 0.25 * local.y, 0.15, 1.0);
		outline = max(outline, age * band(distance_from_bubble - 0.75, 0.39) * lit_side);
		glint = max(glint, age * (1.0 - smoothstep(0.12, 0.53, length(local + vec2(0.31,0.40)))));
	}
	return vec2(outline, glint);
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.8;
	float t = water_time;
	float angle = atan(p.y, p.x + 0.00001);
	float impact_wave = band(1.0 - impact - 0.43 * cos(angle - 0.24), 0.21) * impact;
	float wave = impact_wave * 0.012 * cos(12.0 * angle - 15.0 * impact);
	float radius = (0.50 + 0.50 * formation) * (1.0 + wave + rupture * 0.045);
	float distance_from_center = length(p);
	float r = distance_from_center / radius;
	float fill = 1.0 - smoothstep(0.978, 1.012, r);
	float distance_from_surface = distance_from_center - radius;
	float illumination = 0.66 + 0.34 * pow(0.5 + 0.5 * cos(angle + 2.2), 1.6);
	// A soft halo follows the shell, reaches zero before the quad boundary
	// and fades with the bubble's formation and rupture.
	float halo = 0.19 * (1.0 - smoothstep(0.0, 0.225, distance_from_surface));
	halo += 0.10 * (1.0 - smoothstep(0.005, 0.068, distance_from_surface));
	halo *= smoothstep(-0.085, 0.006, distance_from_surface) * illumination;
	float life = smoothstep(0.0, 0.55, formation);
	float halo_alpha = halo * life * (1.0 - rupture) * (1.0 - rupture);
	vec3 halo_color = mix(vec3(0.14, 0.60, 0.94), vec3(0.49, 0.95, 1.0), illumination);
	if (fill <= 0.0) {
		if (halo_alpha <= 0.0) {
			discard;
		}
		COLOR = vec4(halo_color, halo_alpha);
	} else {
		vec2 sphere = p / radius;
		float depth = sqrt(max(1.0 - dot(sphere, sphere), 0.0));
		vec2 flow = vec2(
			sin(8.0 * sphere.y + 2.8 * sphere.x + t * 2.4) + 0.48 * sin(13.0 * sphere.x - 7.0 * sphere.y - t * 2.7),
			sin(6.7 * sphere.x - 4.1 * sphere.y - t * 2.1) + 0.35 * cos(19.0 * sphere.y + t * 3.2)
		);
		vec3 normal = normalize(vec3(sphere + 0.043 * flow, max(depth, 0.025)));
		float fresnel = pow(1.0 - normal.z, 2.15);
		// The outer shoulder of the bubble lenses the scenery much more than its center.
		float shoulder = smoothstep(0.16, 0.98, r);
		vec2 bend = (-normal.xy * (1.3 + shoulder * 12.5) + flow * (0.64 + shoulder * 1.8)) * formation;
		bend += vec2(-1.0, 0.29) * impact_wave * 5.0 * shoulder;
		// Feather the displacement itself at the lip to avoid a torn-looking edge.
		bend *= mix(1.0, 0.56, smoothstep(0.94, 1.01, r));
		vec3 refracted = texture(scene, SCREEN_UV + bend * SCREEN_PIXEL_SIZE).rgb;

		// Light reflected on the near hemisphere, and pale jade light through the far edge.
		float upper = clamp(dot(normal.xy, vec2(-0.56, -0.83)), 0.0, 1.0);
		float lower = clamp(dot(normal.xy, vec2(0.63, 0.77)), 0.0, 1.0);
		float quiver = 0.5 + 0.5 * sin(4.0 * angle + 2.0 * t + sin(9.0 * angle - t));
		vec3 water = mix(vec3(0.016, 0.25, 0.40), vec3(0.20, 0.75, 0.73), lower * 0.72);
		vec3 color = mix(refracted * vec3(0.91, 1.02, 1.04), water,
			0.04 + 0.14 * shoulder + fresnel * (0.18 + 0.13 * quiver));

		vec3 reflected_light = normalize(vec3(-0.64, -0.68, 0.45));
		float reflection = dot(normal, reflected_light);
		float broad = smoothstep(0.79, 0.985, reflection) * (0.17 + 0.13 * quiver);
		float specular = smoothstep(0.956, 0.997, reflection) * (0.24 + 0.38 * upper);
		float crest = band(r - (0.957 + 0.012 * flow.y), 0.033) * pow(upper, 3.8);
		float foot = band(r - (0.926 + 0.018 * flow.x), 0.055) * pow(lower, 3.3);
		color = mix(color, vec3(0.66, 0.95, 1.0), broad + crest * 0.30);
		color = mix(color, vec3(0.88, 1.0, 0.98), specular * 0.62 + foot * 0.32);

		// Interference slides along the sphere's surface. The center stays open around Mai.
		float longitude = asin(clamp(sphere.x / max(0.20, sqrt(max(1.0 - sphere.y * sphere.y, 0.0))), -1.0, 1.0));
		float latitude = asin(clamp(sphere.y, -1.0, 1.0));
		float fold = sin(12.0 * latitude + 4.8 * longitude + 1.8 * t + flow.x * 0.73);
		fold += 0.63 * sin(8.0 * longitude - 7.0 * latitude - t * 2.1 + flow.y * 0.82);
		float interference = smoothstep(0.89, 1.51, fold) * smoothstep(0.37, 0.94, r) * (0.26 + 0.35 * depth);
		color = mix(color, vec3(0.43, 0.91, 0.91), interference * (0.8 - upper * 0.28));
		color += vec3(0.19, 0.47, 0.48) * impact_wave * band(r - 0.85, 0.18);

		float broken = band(cos(7.0 * angle + 0.49 * flow.x) + 0.32 * sin(19.0 * angle), 1.12);
		float dissolve = (1.0 - rupture) * (1.0 - smoothstep(0.12, 0.83, rupture) * broken);
		dissolve *= 1.0 - smoothstep(0.14, 0.6, rupture) * (1.0 - smoothstep(0.48, 0.9, r));
		vec2 bubbles = rising_air(sphere, t);
		float inside = (1.0 - smoothstep(0.87, 0.97, r)) * (1.0 - rupture);
		color = mix(color, vec3(0.50, 0.85, 0.98), bubbles.x * 0.57 * inside);
		color = mix(color, vec3(0.88, 0.99, 1.0), bubbles.y * 0.78 * inside);
		float surface_alpha = fill * life * dissolve;
		float halo_behind = halo_alpha * (1.0 - surface_alpha);
		float alpha = surface_alpha + halo_behind;
		COLOR = vec4((color * surface_alpha + halo_color * halo_behind) / max(alpha, 0.0001), alpha);
	}
}
