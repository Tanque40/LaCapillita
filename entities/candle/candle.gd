class_name Candle extends Area3D
## La identidad de cada veladora es fija, independientemente del orden de encendido.
signal lit(index: int)

@export var index: int
@export var requires_shot: bool = false
@export var painted_material: Material
@export var glowing_glass: Material

var is_protected := true
var is_lit: bool = false

@onready var _glass: MeshInstance3D = $Votive/Glass
@onready var _fire: Node3D = $Fire


func _ready() -> void:
	_glass.material_override = painted_material
	($Votive/Ornaments as MeshInstance3D).material_override = painted_material


## Dirección en el mundo. Cada llama conserva su mecha fija aunque la
## veladora esté girada o suspendida sobre el coro.
func lean_toward(point: Vector3, amount: float) -> void:
	var direction := point - _fire.global_position
	direction.y = 0.0
	($Fire/Flame as MeshInstance3D).set_instance_shader_parameter(&"pull", direction.normalized() * amount)


func ignite() -> void:
	if is_protected or is_lit:
		return
	is_lit = true
	show_flame(true)
	lit.emit(index)


## La precarga gráfica en Web puede mostrar el fuego sin activar el objetivo.
func show_flame(active: bool) -> void:
	_glass.material_override = glowing_glass if active else painted_material
	_fire.visible = active
