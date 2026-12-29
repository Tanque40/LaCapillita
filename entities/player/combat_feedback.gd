class_name CombatFeedback extends ColorRect
## La sacudida mueve la proyección, sin modificar el rayo ni el giro del jugador.
const KICK_SECONDS := 0.19
const HURT_SECONDS := 0.45
@export var camera: Camera3D
@export var light: OmniLight3D
@onready var _screen: ShaderMaterial = material as ShaderMaterial
var _kick := KICK_SECONDS
var _hurt := HURT_SECONDS


func _ready() -> void:
	set_physics_process(false)


func fire(_pellets: int) -> void:
	($Shot as AudioStreamPlayer).play()
	_kick = 0.0
	set_physics_process(true)
	_update_feedback()


func impact(body: bool) -> void:
	var sound: AudioStreamPlayer = $Flesh if body else $Masonry
	sound.play()


func hurt(_point: Vector3) -> void:
	_hurt = 0.0
	set_physics_process(true)
	_update_feedback()


func _physics_process(delta: float) -> void:
	_kick = minf(_kick + delta, KICK_SECONDS)
	_hurt = minf(_hurt + delta, HURT_SECONDS)
	_update_feedback()
	if _kick >= KICK_SECONDS and _hurt >= HURT_SECONDS:
		set_physics_process(false)


func _update_feedback() -> void:
	var fade := 1.0 - _kick / KICK_SECONDS
	camera.v_offset = 0.071 * fade * fade * cos(_kick * 43.0)
	camera.h_offset = 0.026 * fade * fade * sin(_kick * 57.0)
	var flash := 1.0 - smoothstep(0.012, 0.095, _kick)
	light.light_energy = 1.65 * flash
	_screen.set_shader_parameter(&"flash", flash)
	_screen.set_shader_parameter(&"injury", 1.0 - smoothstep(0.045, HURT_SECONDS, _hurt))
