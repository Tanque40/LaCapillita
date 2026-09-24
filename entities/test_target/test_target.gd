extends StaticBody3D
## Blanco del sandbox. Existe SOLO para poder verificar el arma a mano antes de
## que exista el zombi. **T-006 lo reemplaza y este archivo se borra.**
##
## Se pone más rojo conforme pierde vida y desaparece al morir.

@onready var _health: Health = $Health
@onready var _mesh: MeshInstance3D = $MeshInstance3D


func _ready() -> void:
	_health.health_changed.connect(_on_health_changed)
	_health.died.connect(_on_died)
	# Health no emite en su _ready a propósito (el _ready del hijo corre antes
	# que el del padre y la señal se perdería), así que el color inicial se pide
	# a mano. Esto es justo el caso que documenta components/health/health.gd.
	_on_health_changed(_health.current, _health.max_health)


func _on_health_changed(current_health: int, maximum: int) -> void:
	var ratio: float = float(current_health) / float(maximum)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, ratio * 0.9, ratio * 0.9)
	_mesh.material_override = material


func _on_died() -> void:
	hide()
	set_collision_layer_value(1, false)
