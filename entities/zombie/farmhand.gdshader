shader_type spatial;
render_mode cull_disabled, specular_disabled;

instance uniform float pulse = 0.0;
instance uniform float life = 1.0;
instance uniform vec3 wound = vec3(0.0);
varying vec3 cell;

void vertex() {
	cell = VERTEX * 112.0;
}

void fragment() {
	vec3 pixel = floor(cell);
	float grain = fract(dot(fract(pixel * 0.1031), fract(pixel.yzx * 0.137)) * 71.17);
	vec3 paint = COLOR.rgb;
	ALBEDO = paint * (0.69 + 0.49 * grain);
	EMISSION = paint * 0.17;
	// Solo el centro de los ojos lleva este pigmento de oro claro.
	if (paint.r > 0.96 && paint.g > 0.72) {
		ALBEDO *= life;
		EMISSION = vec3(4.5, 2.2, 0.16) * life * (1.0 + 5.0 * pulse);
	} else if (pulse > 0.0) {
		// La cápsula sobresale respecto al pecho y los brazos.
		float radius = distance(pixel / 112.0, wound);
		float stain = pulse * (1.0 - smoothstep(0.19, 0.46, radius));
		ALBEDO *= mix(vec3(1.0), vec3(1.4, 0.13, 0.36), stain);
		EMISSION += vec3(0.17, 0.0, 0.019) * grain * stain;
	}
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	// Cal y tinta. Curva de color validada en la comparación de T-032.
	ALBEDO = sqrt(max(ALBEDO, vec3(0.0)));
	EMISSION = sqrt(max(EMISSION, vec3(0.0)));
#endif
}
