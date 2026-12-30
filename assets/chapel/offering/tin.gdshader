shader_type spatial;
render_mode specular_disabled;

uniform sampler2D painting : source_color, filter_linear_mipmap, repeat_disable;

float grain(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void fragment() {
	vec2 p = UV * vec2(700.0, 530.0);
	vec2 edge = min(UV, 1.0 - UV);
	float rim = 1.0 - smoothstep(0.0, 0.095, min(edge.x, edge.y));
	float grit = grain(floor(p));
	float wear = 0.5 * grit + 0.3 * grain(floor(p / 3.0)) + 0.2 * grain(floor(p / 12.0));
	vec3 color = texture(painting, UV + (grit - 0.5) * 0.0012).rgb;
	// Óxido bajo el esmalte, concentrado en los cantos.
	color = mix(color, vec3(0.28, 0.077, 0.024), smoothstep(0.91, 1.0, wear + 0.43 * rim));
	color *= (0.81 + 0.26 * wear) * (1.0 - 0.23 * rim);
	ALBEDO = color * 0.73;
	EMISSION = color * vec3(0.65, 0.51, 0.36);
	ROUGHNESS = 0.88;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO *= 0.52;
	EMISSION = color * vec3(0.87, 0.77, 0.71);
#endif
}
