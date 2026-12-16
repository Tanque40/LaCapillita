shader_type spatial;
render_mode unshaded, cull_disabled;

void fragment() {
	vec2 p = (vec2(UV.x, 1.0 - UV.y) - vec2(0.5, 0.35)) * vec2(12.0, 7.0);
	float distance_to_sun = length(p);
	vec3 sky = mix(vec3(1.0, 0.54, 0.18), vec3(0.32, 0.075, 0.12), smoothstep(0.0, 3.4, p.y));
	float rays = pow(abs(sin(atan(p.y, p.x) * 16.0)), 6.0);
	sky += vec3(1.0, 0.84, 0.48) * (1.2 + 0.15 * rays) * exp(-1.65 * distance_to_sun);
	sky = mix(sky, vec3(2.0, 1.9, 1.23), 1.0 - smoothstep(0.45, 0.46, distance_to_sun));
	for (int i = 0; i < 4; i++) {
		float layer = float(i);
		float x = p.x * (1.2 + layer * 0.42) + layer * 13.0;
		float h = -0.45 + 0.18 * min(abs(p.x), 3.0) - layer * 0.36;
		h += 0.13 * sin(2.4 * x) + 0.07 * sin(5.8 * x) + 0.02 * sin(14.0 * x);
		vec3 hill = mix(vec3(0.82, 0.25, 0.075), vec3(0.085, 0.019, 0.047), layer / 3.0);
		sky = mix(sky, hill, 1.0 - smoothstep(h, h + 0.01, p.y));
	}
	ALBEDO = sky;
}
