shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

instance uniform vec3 pull = vec3(0.0);
varying vec2 lean;

void vertex() {
	lean = vec2(dot(pull, INV_VIEW_MATRIX[0].xyz), dot(pull, INV_VIEW_MATRIX[2].xyz));
	// Reservar espacio al resplandor sin agrandar la mecha ni la aureola.
	VERTEX.xy *= 1.75;
	// Al orientar el plano a cámara se pierde la escala del vaso del coro.
	// Conservar la separación de 0.12 alturas del plano hasta la mecha.
	VERTEX.y -= (length(MODEL_MATRIX[1].xyz) - 1.0) * 0.12 * 0.65;
	UV = (UV - 0.5) * 1.75 + 0.5;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]
	);
}

void fragment() {
	vec2 p = UV - vec2(0.5, 0.55);
	float flicker = 0.6 * sin(TIME * 7.0) + 0.4 * sin(TIME * 13.0);
	float h = clamp((0.62 - UV.y) * (4.0 + flicker * 0.24 + 1.3 * abs(lean.y)), 0.0, 1.0);
	float bend = h * (0.34 + 0.66 * h) * lean.x;
	float x = p.x - 0.236 * bend - h * h * 0.022 * flicker;
	float width = 0.125 * sqrt(h) * (1.0 - h);
	float edge = width - abs(x);
	float flame = smoothstep(0.0, 0.007, edge);
	float core = smoothstep(0.012, 0.03, edge);
	float halo = pow(max(0.0, 1.0 - length(p - vec2(0.071 * lean.x, 0.0)) * 2.25), 3.0);
	ALBEDO = vec3(1.0, 0.31, 0.035) * halo * (0.95 + 0.1 * flicker)
		+ vec3(2.4, 0.85, 0.06) * flame + vec3(1.5, 2.2, 1.1) * core;
	// Aureola punteada de la estampa, ligada al estado de la mecha.
	vec2 offset = UV - vec2(0.5 + 0.056 * lean.x, 0.49);
	float radius = length(offset);
	float glow = pow(max(0.0, 1.0 - radius * 1.22), 2.7);
	ALBEDO += vec3(0.76, 0.33, 0.055) * glow * (1.0 + 0.13 * flicker);
	float angle = atan(offset.y, offset.x);
	float ring = 1.0 - smoothstep(0.002, 0.007, abs(radius - 0.238));
	float beads = pow(abs(cos(angle * 18.0)), 14.0);
	float spark = 0.0;
	for (int i = 0; i < 12; i++) {
		float id = float(i);
		float t = fract(TIME * 0.29 + id * 0.38197);
		vec2 mote = vec2(0.36 * sin(id * 36.5 + t), 0.21 - 0.6 * t);
		spark += (1.0 - smoothstep(0.002, 0.015, length(offset - mote))) * sin(t * 3.14159);
	}
	ALBEDO += vec3(1.6, 0.75, 0.08) * (ring * (0.7 + beads) + spark);
	ALPHA = 1.0;
}
