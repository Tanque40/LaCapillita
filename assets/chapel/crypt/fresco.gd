extends MeshInstance3D
## El material es local a cada capilla, incluida la que se crea al reiniciar.

@onready var _paint: ShaderMaterial = material_override as ShaderMaterial
@onready var _bounce: OmniLight3D = $Bounce


func reveal() -> void:
	var glow := create_tween().set_parallel()
	glow.tween_property(_paint, "shader_parameter/reveal", 1.0, 1.25)
	glow.tween_property(_bounce, "light_energy", 1.25, 0.85).set_trans(Tween.TRANS_SINE)
