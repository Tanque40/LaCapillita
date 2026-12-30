class_name Candle extends Area3D
## La identidad de cada veladora es fija, independientemente del orden de encendido.
signal lit(index: int)

@export var index: int
@export var requires_shot: bool = false
@export var painted_material: Material
@export var glowing_glass: Material

var is_lit: bool = false

@onready var _glass: MeshInstance3D = $Votive/Glass
@onready var _fire: Node3D = $Fire


func _ready() -> void:
	_glass.material_override = painted_material
	($Votive/Ornaments as MeshInstance3D).material_override = painted_material


func ignite() -> void:
	if is_lit:
		return
	is_lit = true
	show_flame(true)
	lit.emit(index)


## La precarga gráfica en Web puede mostrar el fuego sin activar el objetivo.
func show_flame(active: bool) -> void:
	_glass.material_override = glowing_glass if active else painted_material
	_fire.visible = active
