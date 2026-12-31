shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
varying float phase;

void vertex() {
	phase = dot(MODEL_MATRIX[3].xyz, vec3(2.9, 0.67, 4.31));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]
	);
}

void fragment() {
	// Una mecha ordinaria, sin el anillo ni las chispas de las veladoras.
	vec2 p = UV - vec2(0.5, 0.56);
	float sway = 0.62 * sin(TIME * 6.3 + phase) + 0.38 * sin(TIME * 11.7 + phase);
	float h = clamp(-p.y / (0.22 + 0.028 * sway), 0.0, 1.0);
	float d = abs(p.x - 0.049 * sway * h * h);
	float f = 0.129 * sqrt(h) * (1.0 - h) - d;
	float glow = pow(max(0.0, 1.0 - length(p + vec2(0, 0.07)) * 2.1), 3.2);
	ALBEDO = vec3(0.94, 0.32, 0.035) * glow * (1.0 + 0.09 * sway)
		+ vec3(1.8, 0.73, 0.10) * smoothstep(0.0, 0.009, f)
		+ vec3(1.0, 1.2, 0.65) * smoothstep(0.014, 0.037, f);
	ALPHA = 1.0;
}
