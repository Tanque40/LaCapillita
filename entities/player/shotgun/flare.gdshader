shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
instance uniform float heat = 0.0;

void vertex() {
	vec4 center = MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0);
	center.xy += VERTEX.xy * (0.55 + heat * 0.45);
	POSITION = PROJECTION_MATRIX * center;
	POSITION.z = mix(POSITION.z, POSITION.w, 0.8);
}

void fragment() {
	vec2 p = (floor(UV * 52.0) + 0.5) / 26.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float rays = pow(abs(sin(a * 5.0 + heat * 2.0)), 8.0);
	float edge = 0.35 + 0.40 * rays + 0.13 * sin(13.0 * a);
	float flame = 1.0 - smoothstep(edge - 0.06, edge, r);
	ALBEDO = mix(vec3(1.4, 0.27, 0.025), vec3(2.5, 1.8, 0.72), 1.0 - smoothstep(0.12, 0.48, r));
	float intensity = heat * max(flame, 0.45 * (1.0 - smoothstep(0.1, 0.96, r)));
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	// El plano aditivo en reposo debe aportar cero incluso si se ignora el alfa.
	ALBEDO *= intensity;
	ALPHA = 1.0;
#else
	ALPHA = intensity;
#endif
}
