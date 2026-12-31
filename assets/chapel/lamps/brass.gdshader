shader_type spatial;
render_mode cull_disabled, specular_disabled;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	// Reflejo del fuego sobre los filos del latón, más débil arriba de la copa.
	float warmth = 1.0 / (1.0 + 3.2 * dot(local, local));
	float edge = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.0);
	ALBEDO = COLOR.rgb * 0.73;
	EMISSION = COLOR.rgb * vec3(1.0, 0.8, 0.53) * (0.12 + 0.48 * edge) * warmth;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = sqrt(ALBEDO);
	EMISSION = sqrt(EMISSION);
#endif
}
