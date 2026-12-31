class_name WaxSeal extends Area3D
## El sello ya viene dividido en diez gajos y un corazón, cada uno con su pivote.
signal broken

const GRAVITY := 9.8

var is_broken := false

@onready var _model: Node3D = $Model
@onready var _flecks: CPUParticles3D = $Flecks
@onready var _flash: OmniLight3D = $Flash


func _ready() -> void:
	for piece: MeshInstance3D in _model.get_children():
		piece.material_override = preload("res://entities/wax_seal/wax.tres")
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func shatter() -> void:
	if is_broken:
		return
	is_broken = true
	collision_layer = 0
	broken.emit()
	_flecks.restart()
	_flash.light_energy = 3.4
	_flash.show()
	var burst := create_tween().set_parallel()
	burst.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	burst.tween_property(_flash, "light_energy", 0.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var rng := RandomNumberGenerator.new()
	for piece: MeshInstance3D in _model.get_children():
		var origin := piece.position
		var radial := Vector3(origin.x, origin.y, 0.0).normalized()
		var velocity := radial * rng.randf_range(0.9, 1.9)
		velocity += Vector3(rng.randf_range(-0.42, 0.42), 1.35, rng.randf_range(1.3, 2.5))
		var spin := Vector3(rng.randf_range(3.0, 8.0), rng.randf_range(-7.0, 7.0), radial.x * 6.0)
		# Retirar cada fragmento al alcanzar el zócalo del retablo.
		var height := piece.global_position.y - 0.24
		var duration := (velocity.y + sqrt(velocity.y * velocity.y + 2.0 * GRAVITY * height)) / GRAVITY
		burst.tween_method(_fall.bind(piece, origin, velocity, spin), 0.0, duration, duration)
		burst.tween_property(piece, "scale", Vector3.ZERO, 0.18).set_delay(duration - 0.18)
	burst.finished.connect(hide)


func _fall(t: float, piece: MeshInstance3D, origin: Vector3, velocity: Vector3, spin: Vector3) -> void:
	piece.position = origin + velocity * t + Vector3.DOWN * (0.5 * GRAVITY * t * t)
	piece.rotation = spin * t
