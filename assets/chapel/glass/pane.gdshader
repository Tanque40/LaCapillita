shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D pane : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 mapping;

void vertex() {
	UV = (VERTEX.xy - mapping.xy) / mapping.zw + vec2(0.5);
}

void fragment() {
	// Ondas fijas en el vidrio soplado y luz más tenue junto al marco.
	vec2 p = UV * vec2(95.0, 112.0);
	float ripple = sin(p.x + 1.9 * sin(p.y)) * sin(0.51 * p.y + sin(p.x));
	float light = 1.51 - 1.52 * dot(UV - 0.5, UV - 0.5) + 0.13 * ripple;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	light = sqrt(light);
#endif
	ALBEDO = texture(pane, UV).rgb * light;
}
