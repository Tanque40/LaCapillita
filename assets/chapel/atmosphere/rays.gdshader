shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

uniform float window_gain = 1.0;

void fragment() {
	// Bordes difusos y vetas del vidrio. Atenuar el plano cuando se ve de canto.
	float u = UV.x;
	float edge = smoothstep(0.0, 0.23, min(u, 1.0 - u));
	float veins = 0.85 + 0.10 * sin(41.0 * u) + 0.05 * sin(106.0 * u);
	float haze = pow(1.0 - UV.y, 0.73) * smoothstep(0.0, 0.023, UV.y);
	float angle = smoothstep(0.04, 0.45, abs(dot(NORMAL, VIEW)));
	float strength = edge * veins * haze * angle * smoothstep(0.3, 1.8, length(VERTEX));
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = vec3(0.155, 0.101, 0.046);
#else
	ALBEDO = vec3(0.125, 0.052, 0.016);
#endif
	ALPHA = window_gain * 0.21 * strength;
}
