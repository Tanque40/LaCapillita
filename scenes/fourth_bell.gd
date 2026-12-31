class_name FourthBell extends Node3D
## Eco opcional del aviso de la puerta. Un único reloj ligado a la escena
## gobierna los dos sonidos, las tres llamas y el desprendimiento de cal.

const LIME := preload("res://assets/chapel/atmosphere/falling_lime.gdshader")
const CLUSTERS := 8
const MOTES := 24

@export var blockout: Node3D
@export var crypt: Node3D
@onready var bell: AudioStreamPlayer3D = $BuriedBell
@onready var strike: AudioStreamPlayer3D = $Strike
@onready var dust: MultiMeshInstance3D = $Dust

var _sequence: Tween
var _candles: Array[Candle] = []
var _lime := ShaderMaterial.new()


func _ready() -> void:
	_build_dust()


func start(candles: Node3D) -> void:
	if _sequence != null:
		return
	for child: Node in candles.get_children():
		_candles.append(child as Candle)
	_sequence = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_sequence.tween_interval(10.0)
	_sequence.tween_callback(bell.play)
	_sequence.tween_interval(2.0)
	_sequence.tween_method(_bend, 0.0, 1.0, 0.5).set_trans(Tween.TRANS_SINE)
	_sequence.tween_interval(1.5)
	_sequence.tween_callback(strike.play)
	_sequence.tween_interval(2.0)
	_sequence.tween_callback(dust.show)
	_sequence.tween_method(_fall, 0.0, 3.4, 3.4)
	_sequence.parallel().tween_method(_bend, 1.0, 0.0, 0.55).set_trans(Tween.TRANS_SINE)
	_sequence.tween_callback(dust.hide)


func cancel() -> void:
	if _sequence == null:
		return
	_sequence.kill()
	bell.stop()
	strike.stop()
	_bend(0.0)
	dust.hide()


func _bend(amount: float) -> void:
	for candle: Candle in _candles:
		candle.lean_toward(crypt.global_position, amount)


func _fall(seconds: float) -> void:
	_lime.set_shader_parameter(&"elapsed", seconds)


func _build_dust() -> void:
	var beams: Array[MeshInstance3D] = []
	for child: Node in blockout.get_children():
		if child is MeshInstance3D and child.name.begins_with("beam_"):
			beams.append(child as MeshInstance3D)
	_lime.shader = LIME
	var quad := QuadMesh.new()
	quad.material = _lime
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	batch.mesh = quad
	batch.instance_count = beams.size() * CLUSTERS * MOTES
	var rng := RandomNumberGenerator.new()
	rng.seed = 30
	var i := 0
	for beam: MeshInstance3D in beams:
		var box := beam.get_aabb()
		for cluster: int in CLUSTERS:
			var u := (cluster + rng.randf_range(0.25, 0.75)) / CLUSTERS
			var x := lerpf(box.position.x, box.end.x, u)
			var delay := rng.randf() * 0.6
			for mote: int in MOTES:
				var origin := Vector3(x + rng.randf_range(-0.24, 0.24), box.position.y - 0.04,
						rng.randf_range(box.position.z, box.end.z))
				var point := dust.to_local(beam.to_global(origin))
				batch.set_instance_transform(i, Transform3D(Basis.IDENTITY, point))
				batch.set_instance_custom_data(i, Color(rng.randf(), rng.randf(),
						delay + 0.4 * rng.randf(), rng.randf()))
				i += 1
	dust.multimesh = batch
