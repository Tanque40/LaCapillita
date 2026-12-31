shader_type spatial;
render_mode unshaded, depth_draw_never;
void fragment() {
	vec2 p = UV - vec2(0.5, 0.28);
	float grit = fract(sin(dot(floor(UV * 37.0), vec2(42.3, 15.1))) * 1293.1);
	p.x += sin(12.0 * UV.y) * 0.04;
	float d = length(p * vec2(2.4 + 3.0 * UV.y, p.y < 0.0 ? 3.8 : 1.55));
	ALBEDO = vec3(0.043, 0.012, 0.011);
	ALPHA = (1.0 - smoothstep(0.08, 0.99, d)) * (0.31 + 0.4 * grit);
}
