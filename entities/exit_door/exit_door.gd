class_name ExitDoor extends Node3D
## Las hojas giran hacia el exterior. El paso se libera al terminar el giro.
signal opened
signal crossed

@export var opening_seconds: float = 2.0

var is_open: bool = false
var _opening: bool = false

@onready var _left: Node3D = $Left
@onready var _right: Node3D = $Right
@onready var _barrier: CollisionShape3D = $Barrier/CollisionShape3D
@onready var _sunlight: OmniLight3D = $Sunlight
@onready var _sound: AudioStreamPlayer = $Chime


func _ready() -> void:
	($Threshold as Area3D).body_entered.connect(_on_body_entered)


func open() -> void:
	if _opening or is_open:
		return
	_opening = true
	_sound.play()
	var motion := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	motion.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	motion.tween_property(_left, "rotation:y", -PI / 2.0, opening_seconds)
	motion.tween_property(_right, "rotation:y", PI / 2.0, opening_seconds)
	motion.tween_property(_sunlight, "light_energy", 4.0, opening_seconds)
	motion.finished.connect(_finish_opening)


func stop_chime() -> void:
	_sound.stop()


func _finish_opening() -> void:
	_barrier.disabled = true
	is_open = true
	_opening = false
	opened.emit()


func _on_body_entered(body: Node3D) -> void:
	if is_open and body is Player:
		crossed.emit()
