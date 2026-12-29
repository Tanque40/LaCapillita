shader_type spatial;
render_mode cull_disabled, specular_disabled, shadows_disabled;

instance uniform float heat = 0.0;
varying vec3 local_point;

void vertex() {
	local_point = VERTEX;
	// Reservamos una franja junto al plano cercano para que el decorado no
	// atraviese el modelo. La prueba de profundidad entre sus piezas se conserva.
	POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION.z = mix(POSITION.z, POSITION.w, 0.80);
}

float grain(vec3 p) {
	vec3 a = fract(floor(p) * vec3(0.1031, 0.1197, 0.1378));
	a += dot(a, a.yzx + 33.33);
	return fract((a.x + a.y) * a.z);
}

void fragment() {
	// UV.x identifica metal, madera o tejido en la malla pintada en Blender.
	vec3 p = local_point * 435.0;
	float noise = grain(p);
	vec3 paint = COLOR.rgb * (0.82 + 0.32 * noise);
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	float key = 0.55 + 0.58 * max(0.0, dot(n, normalize(vec3(-0.5, 0.84, 0.3))));
	vec3 glint = vec3(0.0);
	if (UV.x < 0.375) {
		float streak = grain(p * vec3(1.1, 1.1, 0.09));
		float gleam = max(0.0, dot(reflect(-VIEW, n), normalize(vec3(-0.36, 0.68, -0.62))));
		glint = vec3(1.0, 0.84, 0.65) * (0.16 * pow(gleam, 14.0) + 0.09 * step(0.975, streak));
		paint *= 0.89 + 0.25 * streak;
	} else if (UV.x < 0.625) {
		float ring = 0.62 * floor(p.x) + 0.42 * floor(p.y) + 1.4 * sin(floor(p.z) * 0.07);
		paint *= 0.87 + 0.25 * sin(ring) + 0.27 * grain(p * vec3(1.0, 1.0, 0.12));
	} else {
		paint *= 0.76 + 0.31 * grain(p * 0.55);
	}
	ALBEDO = paint * 0.27;
	EMISSION = paint * key * 0.87 + glint + heat * vec3(1.0, 0.43, 0.09) * (paint + 0.055);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	// Cal y tinta. Curva de color validada en la comparación de T-032.
	ALBEDO = sqrt(max(ALBEDO, vec3(0.0)));
	EMISSION = sqrt(max(EMISSION, vec3(0.0)));
#endif
}
