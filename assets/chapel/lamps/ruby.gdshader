shader_type spatial;
render_mode unshaded, depth_draw_never;

varying vec3 glass;

void vertex() {
	glass = VERTEX;
}

void fragment() {
	// Soplado acanalado. La panza deja ver la llama y los bordes retienen el vino.
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rib = cos(12.0 * atan(glass.x, glass.z));
	float glint = smoothstep(0.96, 0.999, dot(NORMAL, normalize(vec3(-0.61, 0.12, 0.78))));
	float lit = smoothstep(0.04, 0.99, facing) * (1.0 - smoothstep(0.0, 0.2, abs(glass.y)));
	ALBEDO = mix(vec3(0.052, 0.0006, 0.008), vec3(0.68, 0.006, 0.021), lit * (0.9 + 0.1 * rib));
	ALBEDO += vec3(0.88, 0.32, 0.12) * glint * 0.64;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = sqrt(ALBEDO);
#endif
	ALPHA = 0.97 - 0.09 * lit + 0.03 * rib;
}
