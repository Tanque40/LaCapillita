shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform bool lit = false;

varying float height;

void vertex() {
	height = smoothstep(0.06, 0.36, VERTEX.y);
}

void fragment() {
	vec3 paint = COLOR.rgb;
	float gold = step(0.53, paint.r) * step(0.22, paint.g);
	ALBEDO = paint;
	EMISSION = paint * (0.48 + 1.05 * gold);
	if (lit) {
		EMISSION += vec3(0.163,0.003,0.011) * (0.25 + height + 0.06 * sin(TIME * 6.0));
	}
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	// Cal y tinta. Curva de color validada en la comparación de T-032.
	ALBEDO = sqrt(max(ALBEDO, vec3(0.0)));
	EMISSION = sqrt(max(EMISSION, vec3(0.0)));
#endif
}
