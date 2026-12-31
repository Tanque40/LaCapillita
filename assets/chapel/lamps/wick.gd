extends OmniLight3D
## La posición desfasa las mechas. La intensidad oscila alrededor del valor de la escena.

@onready var _energy := light_energy
@onready var _phase := global_position.dot(Vector3(2.9, 0.67, 4.31))
var _elapsed := 0.0


func _physics_process(delta: float) -> void:
	_elapsed += delta
	var sway := 0.62 * sin(_elapsed * 6.3 + _phase) + 0.38 * sin(_elapsed * 11.7 + _phase)
	light_energy = _energy * (1.0 + 0.065 * sway)
