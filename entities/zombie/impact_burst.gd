class_name ImpactBurst extends MultiMeshInstance3D
## Las gotas salen del punto que tocó la escopeta. Las chispas nacen en los
## ojos y los dos halos siguen la cabeza durante la sacudida y la caída.

const BLOOD := 34
const SPARKS := 9
const COUNT := BLOOD + SPARKS
const PULSE := 0.20
const FADE := 0.78
const EYES: Array[Vector3] = [Vector3(-0.053, 1.547, -0.32), Vector3(0.024, 1.547, -0.32)]
const INK := preload("res://entities/zombie/impact_burst.gdshader")

@export var skin: MeshInstance3D
@export var skeleton: Skeleton3D
var _head: int
var _inverse_rest: Transform3D
var _elapsed: float
var _lethal: bool
var _rng := RandomNumberGenerator.new()
var _starts: Array[Vector3] = []
var _speeds: Array[Vector3] = []
var _sizes: Array[float] = []


func _ready() -> void:
	_head = skeleton.find_bone(&"Head")
	_inverse_rest = skeleton.get_bone_global_rest(_head).affine_inverse()
	var material := ShaderMaterial.new()
	material.shader = INK
	var quad := QuadMesh.new()
	quad.material = material
	multimesh = MultiMesh.new()
	multimesh.use_colors = true
	skeleton.skeleton_updated.connect(_follow_eyes)
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = quad
	multimesh.instance_count = COUNT + 2
	_starts.resize(COUNT)
	_speeds.resize(COUNT)
	_sizes.resize(COUNT)
	# Presentar el material transparente antes del primer impacto.
	multimesh.set_instance_color(0, Color.TRANSPARENT)
	multimesh.set_instance_transform(0, Transform3D(Basis.IDENTITY, Vector3.UP))
	multimesh.visible_instance_count = 1
	set_physics_process(false)


func _face() -> Transform3D:
	return skeleton.global_transform * skeleton.get_bone_global_pose(_head) * _inverse_rest


func burst(point: Vector3, lethal: bool) -> void:
	_elapsed = 0.0
	_lethal = lethal
	if not point.is_finite():
		point = global_transform * Vector3(0, 1.22, -0.24)
	skin.set_instance_shader_parameter(&"wound", skin.to_local(point))
	var face := _face()
	var outward := (point - global_position).slide(Vector3.UP).normalized()
	for i: int in COUNT:
		var blood := i < BLOOD
		_starts[i] = point if blood else face * EYES[i % 2]
		var angle := TAU * (float(i) + _rng.randf()) / (BLOOD if blood else SPARKS)
		var fan := global_basis * Vector3(cos(angle), sin(angle), 0)
		if blood:
			_speeds[i] = fan * _rng.randf_range(0.85, 2.9) + outward * _rng.randf_range(0.2, 1.1)
			_speeds[i].y += 0.8
			_sizes[i] = _rng.randf_range(0.016, 0.051)
			multimesh.set_instance_color(i, Color(0, _rng.randf(), _rng.randf()))
		else:
			_speeds[i] = fan * _rng.randf_range(0.45, 1.48) + Vector3.UP * 0.38 - global_basis.z * 0.42
			_sizes[i] = _rng.randf_range(0.014, 0.034)
			multimesh.set_instance_color(i, Color(0.5, 1, 0))
	multimesh.visible_instance_count = COUNT + 2
	set_physics_process(true)
	_follow_eyes()
	_physics_process(0.0)


func _place(index: int, point: Vector3, size: float) -> void:
	multimesh.set_instance_transform(index, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * size), to_local(point)))


func _physics_process(delta: float) -> void:
	_elapsed += delta
	var pulse := 1.0 - smoothstep(0.055, PULSE, _elapsed)
	var life := 1.0 - smoothstep(0.09, FADE, _elapsed) if _lethal else 1.0
	skin.set_instance_shader_parameter(&"pulse", pulse)
	skin.set_instance_shader_parameter(&"life", life)
	if _elapsed >= FADE:
		multimesh.visible_instance_count = 0
		set_physics_process(false)
		return
	if _elapsed <= PULSE + delta:
		for eye: int in 2:
			multimesh.set_instance_color(COUNT + eye, Color(1, 1, 0, pulse))
	for i: int in COUNT:
		var blood := i < BLOOD
		var t := _elapsed
		var point := _starts[i] + _speeds[i] * t
		point.y -= (5.9 if blood else 0.83) * t * t
		var end := 0.46 if blood else 0.6
		var size := _sizes[i] * (1.0 - smoothstep(0.08, end, t))
		if point.y < global_position.y:
			size = 0.0
		_place(i, point, size)


## Tras los modificadores del esqueleto, para seguir la pose final del mismo cuadro.
func _follow_eyes() -> void:
	if not is_physics_processing() or _elapsed > PULSE:
		return
	var face := _face()
	for eye: int in 2:
		_place(COUNT + eye, face * EYES[eye], 0.164)
