// Volumen en coordenadas de la capilla. Filtrar hacia el lado visible de cada cara.
uniform sampler3D daylight : filter_linear, repeat_disable;
uniform float window_gain = 1.0;
varying vec3 face_normal;

vec3 skylight(vec3 pos, vec3 normal) {
	vec3 uvw = (pos + 0.15 * normal - vec3(-11.0, 0.0, -14.5)) / vec3(22.0, 10.5, 31.0);
	vec4 sky = texture(daylight, uvw);
	float facing = max(0.0, dot(normal, sky.rgb * 2.0 - 1.0));
	float flux = 2.0 * sky.a * sky.a * (0.20 + 0.80 * facing);
	return window_gain * vec3(1.0, 0.52, 0.19) * (0.88 * flux / (0.55 + flux));
}
