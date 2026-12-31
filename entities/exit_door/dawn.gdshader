shader_type spatial;
render_mode unshaded, cull_disabled;

void fragment() {
	// El umbral se llena de luz. Los rayos grabados se pierden en el centro
	// para que la vista desde ambos extremos del pasillo oculte el exterior.
	vec2 p = (vec2(UV.x, 1.0 - UV.y) - vec2(0.5, 0.31)) * vec2(12.0, 7.0);
	float radius = length(p * vec2(1.0, 0.79));
	float angle = atan(p.y, p.x + 0.0001);
	float rays = pow(abs(sin(angle * 16.0)), 5.0) + 0.4 * pow(abs(sin(angle * 39.0)), 9.0);
	float glow = exp(-0.49 * radius * radius);
	float etching = rays * smoothstep(0.35, 1.35, radius) * exp(-0.53 * radius);
	vec3 gold = mix(vec3(0.76, 0.21, 0.055), vec3(1.0, 0.62, 0.16), exp(-0.18 * radius * radius));
	gold += vec3(0.41, 0.53, 0.82) * glow + vec3(0.32, 0.22, 0.09) * etching;
	// Muestra la trama sobre el plano de la puerta, fija al desplazarse.
	float grain = fract(52.982 * fract(dot(floor(p * 108.0), vec2(0.06711, 0.00584))));
	ALBEDO = gold + (grain - 0.5) * 0.043;
}
