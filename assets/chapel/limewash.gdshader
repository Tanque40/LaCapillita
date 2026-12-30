shader_type spatial;
render_mode specular_disabled;

#include "res://assets/chapel/atmosphere/daylight.gdshaderinc"
uniform int finish : hint_enum("Lime","Tile","Wood","Glass","Stone");
varying vec3 pos;
varying vec3 axis;

void vertex() {
	face_normal = MODEL_NORMAL_MATRIX * NORMAL;
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	axis = abs(face_normal);
}

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(hash(cell), hash(cell + vec2(1, 0)), f.x),
		mix(hash(cell + vec2(0, 1)), hash(cell + vec2(1)), f.x), f.y);
}

void fragment() {
	vec2 uv = axis.y > 0.6 ? pos.xz : (axis.x > 0.6 ? pos.zy : pos.xy);
	vec2 p = floor(uv * 48.0) / 48.0;
	float grit = hash(p * 48.0);
	float patina = noise(p * 3.6);
	float age = 0.51 * noise(p * 1.2) + 0.25 * patina + 0.16 * noise(p * 11.0) + 0.08 * grit;
	vec3 base = vec3(0.55, 0.34, 0.23);
	if (finish == 0) {
		float paint = step(pos.y + (age - 0.5) * 0.23, 1.27);
		base = mix(vec3(0.72,0.5,0.34), vec3(0.36,0.045,0.036), paint);
		float chip = age - 0.09 * (1.0 - smoothstep(0.0, 0.85, pos.y));
		if (chip < 0.32) {
			vec2 brick = p * vec2(2.3, 5.6);
			brick.x += mod(floor(brick.y), 2.0) * 0.5;
			vec2 edge = fract(brick);
			float tile = hash(floor(brick));
			base = mix(vec3(0.19,0.052,0.03),vec3(0.66,0.16,0.061),tile);
			if (edge.y < 0.105 || edge.x < 0.05) {
				base = vec3(0.13,0.065,0.035);
			}
		} else if (chip < 0.354) {
			base = vec3(0.88,0.69,0.49);
		}
		base *= (0.55 + 0.68 * age) * (0.5 + 0.5 * smoothstep(0.0, 0.58, pos.y));
	} else if (finish == 1) {
		vec2 tile = uv * 2.0;
		vec2 edge = abs(fract(tile) - 0.5);
		base = mix(vec3(0.31,0.09,0.057),vec3(0.56,0.20,0.108),hash(floor(tile)));
		base *= 0.64 + age * 0.69;
		base *= mix(1.0,0.32,smoothstep(0.46,0.494,max(edge.x,edge.y)));
	} else if (finish == 2) {
		float grain = noise(p * vec2(1.3,24.0) + patina * 1.5);
		base = mix(vec3(0.076,0.018,0.019),vec3(0.32,0.088,0.034),grain);
		base *= fract(uv.y * 3.0) < 0.03 ? 0.51 : 1.0;
	} else if (finish == 3) {
		vec2 glass = abs(fract(vec2(p.x+p.y,p.x-p.y)*2.0)-0.5);
		float lead = smoothstep(0.433, 0.473, max(glass.x, glass.y));
		base = vec3(0.34, 0.11, 0.025);
		EMISSION = vec3(1.78, 0.68, 0.12) * mix(1.0, 0.1, lead) * (0.59 + patina * 0.72);
	} else {
		base = vec3(0.35,0.207,0.176) * (age + 0.5);
	}
	ALBEDO = base * (0.82 + grit * 0.28);
	ROUGHNESS = 1.0;
	if (finish != 3) {
		EMISSION = ALBEDO * skylight(pos, normalize(face_normal));
	}
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	// Cal y tinta. Curva de color validada en la comparación de T-032.
	ALBEDO = sqrt(max(ALBEDO, vec3(0.0)));
	EMISSION = sqrt(max(EMISSION, vec3(0.0)));
#endif
}
