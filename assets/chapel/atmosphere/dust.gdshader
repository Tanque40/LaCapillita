shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled;

varying float light;

void vertex() {
	vec3 center = MODEL_MATRIX[3].xyz;
	float phase = dot(center, vec3(15.7, 6.2, 8.1));
	float t = TIME * (0.48 + 0.13 * sin(phase)) + phase;
	center += vec3(0.045 * sin(t), 0.075 * sin(t * 0.74), 0.085 * cos(t * 0.62));
	light = (0.48 + 0.46 * sin(1.8 * t)) * smoothstep(0.9, 2.6, distance(CAMERA_POSITION_WORLD, center));
	vec4 eye = VIEW_MATRIX * vec4(center, 1.0);
	eye.xy += VERTEX.xy * (0.028 + 0.012 * cos(phase));
	POSITION = PROJECTION_MATRIX * eye;
}

void fragment() {
	ALBEDO = vec3(1.0, 0.68, 0.25);
	ALPHA = light * (1.0 - smoothstep(0.18, 0.5, length(UV - 0.5)));
}
