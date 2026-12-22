shader_type spatial;
render_mode cull_disabled, specular_disabled;

instance uniform bool hit = false;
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
		EMISSION = vec3(4.5, 2.2, 0.16);
	}
	if (hit) {
		ALBEDO = vec3(1.0, 0.045, 0.02);
		EMISSION = vec3(0.55, 0.01, 0.0);
	}
}
