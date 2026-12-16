shader_type spatial;
render_mode cull_disabled;

void fragment() {
	// Conservar el color pintado en Blender incluso en los rincones de la cripta.
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.64;
	EMISSION = COLOR.rgb * 0.42;
}
