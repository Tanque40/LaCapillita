class_name ChapelAudio extends Node
## Las fuentes viven una sola partida. El primer paso de física llega después
## del clic de inicio en Web. El precalentamiento, en pausa, debe ser silencioso.

const STONE := [preload("res://assets/audio/chapel/tile1.wav"), preload("res://assets/audio/chapel/tile2.wav")]
const WOOD := [preload("res://assets/audio/chapel/boards1.wav"), preload("res://assets/audio/chapel/boards2.wav")]
const MOANS := [
	preload("res://assets/audio/chapel/moan1.wav"), preload("res://assets/audio/chapel/moan2.wav"),
	preload("res://assets/audio/chapel/moan3.wav"), preload("res://assets/audio/chapel/moan4.wav")
]
const VICTORY := preload("res://assets/audio/chapel/escape.wav")
const DEFEAT := preload("res://assets/audio/chapel/defeat.wav")

@export var player: Player
@export var zombies: Node3D
@onready var wind: AudioStreamPlayer = $Wind
@onready var step: AudioStreamPlayer = $Step
@onready var timber: AudioStreamPlayer3D = $Timber
@onready var bell: AudioStreamPlayer3D = $Bell
@onready var voice: AudioStreamPlayer3D = $Voice
@onready var result: AudioStreamPlayer = $Result

var _rng := RandomNumberGenerator.new()
var _distance := 0.0
var _foot := 0
var _speaker: Zombie
var _last_moan := -1
var _next_voice := 0.5
var _next_bell := 1.7
var _next_creak := 0.65
var _quiet := false


func _physics_process(delta: float) -> void:
	if not wind.playing:
		wind.play()
	wind.volume_db = move_toward(wind.volume_db, -20.5, delta * 36.0)
	if player.is_on_floor():
		var travel := player.get_position_delta()
		_distance += Vector2(travel.x, travel.z).length()
		if _distance >= ShotgunView.STRIDE * 0.5:
			_distance -= ShotgunView.STRIDE * 0.5
			# En la capilla sólo se gana altura al subir la torre y el coro.
			step.stream = WOOD[_foot] if player.position.y > 0.12 else STONE[_foot]
			step.pitch_scale = _rng.randf_range(0.91, 1.09)
			step.volume_db = _rng.randf_range(-15.5, -12.5)
			step.play()
			_foot = 1 - _foot
	_next_creak -= delta
	if _next_creak <= 0.0:
		timber.pitch_scale = _rng.randf_range(0.79, 1.12)
		timber.play()
		_next_creak = _rng.randf_range(8.0, 15.0)
	_next_bell -= delta
	if not _quiet and _next_bell <= 0.0:
		bell.play()
		_next_bell = _rng.randf_range(24.0, 39.0)
	_update_voice(delta)


func _update_voice(delta: float) -> void:
	# Un gemido a la vez. Sigue a su emisor incluso si otro se acerca más.
	if voice.playing:
		if is_instance_valid(_speaker) and _speaker.health.is_alive():
			voice.global_position = _speaker.global_position + Vector3.UP * 1.5
		else:
			voice.stop()
		return
	_next_voice -= delta
	if _next_voice > 0.0:
		return
	_next_voice = 0.25
	var nearest := 13.0
	_speaker = null
	for node: Node in zombies.get_children():
		var actor := node as Zombie
		if actor == null or not actor.health.is_alive():
			continue
		var distance := actor.global_position.distance_to(player.global_position)
		if distance < nearest:
			nearest = distance
			_speaker = actor
	if _speaker == null:
		return
	_last_moan = (_last_moan + _rng.randi_range(1, MOANS.size() - 1)) % MOANS.size()
	voice.stream = MOANS[_last_moan]
	voice.global_position = _speaker.global_position + Vector3.UP * 1.5
	voice.pitch_scale = _rng.randf_range(0.87, 1.08)
	voice.play()
	_next_voice = _rng.randf_range(0.8, 2.2)


func clear_for_door() -> void:
	_quiet = true
	bell.stop()
	_next_creak = maxf(_next_creak, 4.0)
	_next_voice = maxf(_next_voice, 2.0)


func finish(won: bool) -> void:
	set_physics_process(false)
	wind.stop()
	step.stop()
	timber.stop()
	bell.stop()
	voice.stop()
	for child: Node in zombies.get_children():
		if child is Zombie:
			(child as Zombie)._foot.stop()
	result.stream = VICTORY if won else DEFEAT
	result.play()
