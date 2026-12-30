shader_type spatial;
render_mode specular_disabled;

// El canal rojo del dibujo mide cuánta cal queda entre los trazos.
uniform sampler2D drawing : filter_linear_mipmap, repeat_disable;
uniform float reveal : hint_range(0.0, 1.0) = 0.0;

float grain(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 a = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(grain(a), grain(a + vec2(1, 0)), f.x),
			mix(grain(a + vec2(0, 1)), grain(a + vec2(1)), f.x), f.y);
}

void fragment() {
	vec2 p = floor(UV * vec2(130.0, 228.0));
	float grit = grain(p);
	float wear = noise(p / 28.0) * 0.48 + noise(p / 8.0) * 0.29
			+ noise(p / 3.0) * 0.15 + grit * 0.08;
	vec2 edge = min(UV, 1.0 - UV) * vec2(1.0, 1.75);
	float crust = wear + 0.33 * (1.0 - smoothstep(0.0, 0.16, min(edge.x, edge.y)));
	float flake = smoothstep(0.70, 0.74, crust);
	float ink = texture(drawing, UV + (grit - 0.5) * 0.004).r;
	float pigment = 1.0 - ink * ink;
	// Luz rasante que sube desde la tumba. El desgaste permanece fijo.
	float distance_to_flame = length((UV - vec2(0.37, 0.73)) * vec2(0.67, 1.0));
	float light = smoothstep(0.0, 0.68, 1.45 * reveal - distance_to_flame * 0.82);
	vec3 lime = vec3(0.81, 0.56, 0.32);
	vec3 oxide = vec3(0.135, 0.004, 0.009);
	vec3 base = mix(lime, oxide, pigment * (0.09 + 0.91 * light));
	base = mix(base, vec3(0.95, 0.74, 0.52), flake);
	base *= 1.0 - 0.53 * smoothstep(0.86, 0.9, crust);
	base *= 0.42 + 0.58 * smoothstep(0.0, 0.135, min(edge.x, edge.y));
	base *= (0.72 + 0.28 * grit) * (0.77 + 0.46 * wear);
	base *= 1.0 - 0.52 * smoothstep(0.64, 0.88, UV.y + 0.12 * (wear - 0.5));
	ALBEDO = base * (0.56 + 0.44 * light);
	EMISSION = base * vec3(0.70, 0.53, 0.35) * light * (1.0 - distance_to_flame * 0.6);
	ROUGHNESS = 1.0;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = sqrt(ALBEDO);
	EMISSION = sqrt(EMISSION);
#endif
}
