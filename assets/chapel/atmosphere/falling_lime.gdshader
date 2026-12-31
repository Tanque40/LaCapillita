shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

// Un solo lote para las vigas. El reloj lo lleva la partida, también en pausa.
uniform float elapsed = 0.0;
varying float opacity;
varying float cloud;
varying vec3 tint;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	float seed = INSTANCE_CUSTOM.x;
	float phase = 6.28318 * seed;
	float mass = INSTANCE_CUSTOM.y;
	cloud = step(0.88, INSTANCE_CUSTOM.w);
	float t = max(0.0, elapsed - INSTANCE_CUSTOM.z * 0.47);
	float speed = mix(1.35, 3.8, mass) * (1.0 - cloud * 0.56);
	float fall = speed * (t - 0.24 * (1.0 - exp(-4.16 * t)));
	vec3 p = origin + vec3(
		t * (0.13 + 0.27 * cos(phase)) + 0.09 * sin(t * 4.0 + phase),
		-fall, t * 0.26 * sin(phase));
	float size = mix(0.024 + 0.04 * mass, 0.54 + 0.59 * t, cloud);
	vec4 eye = VIEW_MATRIX * vec4(p, 1.0);
	float spin = phase + t * (3.3 + seed * 7.0);
	vec2 axis = vec2(cos(spin), sin(spin));
	eye.xy += size * mat2(axis, vec2(-axis.y, axis.x)) * VERTEX.xy;
	POSITION = PROJECTION_MATRIX * eye;
	float fade = smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(1.08, 2.9, t));
	// No atravesar el piso del coro ni permanecer suspendido sobre el suelo.
	fade *= 1.0 - smoothstep(origin.z > 9.0 ? 2.8 : 5.05, origin.z > 9.0 ? 3.75 : 6.95, fall);
	opacity = fade * mix(0.93, 0.19, cloud) * smoothstep(0.6, 2.5, -eye.z);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	// La mezcla lineal de Forward+ ilumina más la neblina sobre la madera.
	opacity *= mix(0.68, 0.19, cloud);
#endif
	tint = mix(vec3(0.55, 0.34, 0.18), vec3(1.0, 0.8, 0.48), seed);
}

void fragment() {
	vec2 d = UV - 0.5;
	float flake = 1.0 - smoothstep(0.29, 0.48, abs(d.x) + abs(d.y * 1.28));
	float mist = pow(max(0.0, 1.0 - 4.0 * dot(d, d)), 2.0);
	mist *= 0.71 + 0.15 * sin(19.0 * d.y + 8.0 * d.x) + 0.14 * cos(30.0 * d.x - 12.0 * d.y);
	ALBEDO = tint;
	ALPHA = opacity * mix(flake, mist, cloud);
}
