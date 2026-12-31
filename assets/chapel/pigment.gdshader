shader_type spatial;
render_mode cull_disabled, specular_disabled;

#include "res://assets/chapel/atmosphere/daylight.gdshaderinc"
varying vec3 local;
varying vec3 pos;
uniform float density = 56.0;
instance uniform bool use_mesh_normals = false;

void vertex() {
	face_normal = MODEL_NORMAL_MATRIX * NORMAL;
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	local = VERTEX;
}

void fragment() {
	// Las hojas del portón están espejadas. Usar la normal de la malla evita
	// que el sombreado a dos caras invierta la luz en una de ellas.
	if (use_mesh_normals) {
		NORMAL = normalize(mat3(VIEW_MATRIX) * face_normal);
	}
	vec3 cell = floor(local * density);
	float grit = fract(dot(fract(cell * 0.1031), fract(cell.yzx * 0.137)) * 71.17);
	vec3 paint = COLOR.rgb * (0.80 + 0.28 * grit);
	float gilt = step(0.84, COLOR.r) * step(0.32, COLOR.g) * (1.0 - step(0.45, COLOR.b));
	ALBEDO = paint * 0.75;
	ROUGHNESS = 1.0;
	EMISSION = paint * (0.004 + 0.016 * gilt + skylight(pos, normalize(face_normal)));
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	// Cal y tinta. Curva de color validada en la comparación de T-032.
	ALBEDO = sqrt(max(ALBEDO, vec3(0.0)));
	EMISSION = sqrt(max(EMISSION, vec3(0.0)));
#endif
}
