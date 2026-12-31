class_name CryptKnocks extends Area3D
## El jugador activa una sola escucha al quedarse junto a la tumba.
## El temporizador sirve tanto para la primera espera como para la siguiente.

@export var initial_delay := 2.4
@onready var wait_timer: Timer = $Wait
@onready var sound: AudioStreamPlayer3D = $Underground

var silenced := false
var _near := false
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	body_entered.connect(_enter)
	body_exited.connect(_leave)
	wait_timer.timeout.connect(_play)
	sound.finished.connect(_repeat_later)


func _enter(body: Node3D) -> void:
	if silenced or _near or not body is Player:
		return
	_near = true
	wait_timer.start(initial_delay)


func _leave(body: Node3D) -> void:
	if body is Player:
		_cancel()


func _play() -> void:
	if _near and not silenced:
		sound.pitch_scale = _rng.randf_range(0.94, 1.05)
		sound.play()


func _repeat_later() -> void:
	if _near and not silenced:
		wait_timer.start(_rng.randf_range(10.0, 18.0))


func _cancel() -> void:
	_near = false
	wait_timer.stop()
	sound.stop()


func silence() -> void:
	silenced = true
	_cancel()
