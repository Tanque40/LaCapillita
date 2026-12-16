shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]
	);
}

void fragment() {
	vec2 p = UV - vec2(0.5, 0.55);
	float flicker = 0.6 * sin(TIME * 7.0) + 0.4 * sin(TIME * 13.0);
	float h = clamp((0.62 - UV.y) * (4.0 + flicker * 0.24), 0.0, 1.0);
	float x = p.x - h * h * 0.022 * flicker;
	float width = 0.125 * sqrt(h) * (1.0 - h);
	float edge = width - abs(x);
	float flame = smoothstep(0.0, 0.007, edge);
	float core = smoothstep(0.012, 0.03, edge);
	float halo = pow(max(0.0, 1.0 - length(p) * 2.25), 3.0);
	ALBEDO = vec3(1.0, 0.31, 0.035) * halo * (0.95 + 0.1 * flicker)
		+ vec3(2.4, 0.85, 0.06) * flame + vec3(1.5, 2.2, 1.1) * core;
	ALPHA = 1.0;
}
