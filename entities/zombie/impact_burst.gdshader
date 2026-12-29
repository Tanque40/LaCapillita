shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

// Una sola tanda de cuadrados de tinta, chispas y dos halos. El tamaño y la
// posición vienen del MultiMesh. El canal rojo identifica cada tipo de trazo.
varying vec4 ink;
void vertex() {
	ink = COLOR;
	mat4 face = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * face;
	VERTEX.xy *= vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
}

void fragment() {
	vec2 p = abs(UV * 2.0 - 1.0);
	if (ink.r < 0.3) {
		vec2 cell = floor(UV * 5.0) - 2.0;
		cell.x += sign(ink.b - 0.5) * cell.y * 0.45;
		float rim = length(cell * vec2(1.3, 1.0));
		ALBEDO = mix(vec3(0.049, 0.001, 0.006), vec3(0.43, 0.004, 0.021), ink.g);
		ALBEDO *= 1.0 - 0.35 * step(1.6, rim);
		ALPHA = ink.a * step(rim, 2.35);
	} else if (ink.r < 0.8) {
		ALBEDO = vec3(3.2, 1.37, 0.078);
		ALPHA = ink.a * step(p.x + p.y, 1.04);
	} else {
		float d = length(p);
		float star = max(0.0, 1.0 - min(p.x * 14.0, p.y * 30.0)) * (1.0 - d);
		ALBEDO = mix(vec3(1.75, 0.55, 0.01), vec3(6.0, 4.1, 0.42), 1.0 - smoothstep(0.0, 0.26, d));
		ALPHA = ink.a * clamp(1.55 * pow(max(0.0, 1.0 - d), 3.0) + star, 0.0, 1.0);
	}
}
