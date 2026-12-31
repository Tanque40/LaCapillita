shader_type spatial;
render_mode unshaded, depth_draw_never;
void fragment() {
	float rim = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.0);
	float glint = smoothstep(0.976, 0.999, dot(NORMAL, normalize(vec3(-0.55, 0.16, 0.82))));
	ALBEDO = mix(vec3(0.39, 0.14, 0.032), vec3(1.0, 0.78, 0.39), rim + glint);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = sqrt(ALBEDO);
#endif
	ALPHA = 0.20 + 0.59 * rim + 0.47 * glint;
}
