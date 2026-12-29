class_name HitReaction extends SkeletonModifier3D
## Superpone el impacto a la animación que continúa debajo. Al caminar se
## conservan las piernas del ciclo de marcha para que las botas no patinen.

var walking: bool = false
var clip: Animation
var _elapsed: float
var _leg_weight: float
var _bones: Array[int] = []
var _upper_body: Array[bool] = []


func play(reaction: Animation) -> void:
	clip = reaction
	_elapsed = 0.0
	_leg_weight = 0.0 if walking else 1.0
	_bones.clear()
	_upper_body.clear()
	var skeleton := get_skeleton()
	var chest := skeleton.find_bone(&"Chest")
	for track: int in clip.get_track_count():
		var name_in_rig := clip.track_get_path(track).get_subname(0)
		var bone := skeleton.find_bone(name_in_rig)
		_bones.append(bone)
		var ancestor := bone
		while ancestor != -1 and ancestor != chest:
			ancestor = skeleton.get_bone_parent(ancestor)
		_upper_body.append(ancestor == chest)
	active = true


func stop() -> void:
	active = false
	clip = null


func _process_modification_with_delta(delta: float) -> void:
	if clip == null:
		return
	_elapsed += delta
	if _elapsed >= clip.length:
		stop()
		return

	var skeleton := get_skeleton()
	var weight := smoothstep(0.0, 0.04, _elapsed) * smoothstep(0.0, 0.15, clip.length - _elapsed)
	_leg_weight = move_toward(_leg_weight, 0.0 if walking else 1.0, delta * 10.0)
	for track: int in _bones.size():
		var bone := _bones[track]
		var amount := weight if _upper_body[track] else weight * _leg_weight
		if amount == 0.0:
			continue
		match clip.track_get_type(track):
			Animation.TYPE_ROTATION_3D:
				var rotation_now := skeleton.get_bone_pose_rotation(bone)
				var rotation_hit := clip.rotation_track_interpolate(track, _elapsed)
				skeleton.set_bone_pose_rotation(bone, rotation_now.slerp(rotation_hit, amount))
			Animation.TYPE_POSITION_3D:
				var position_now := skeleton.get_bone_pose_position(bone)
				var position_hit := clip.position_track_interpolate(track, _elapsed)
				skeleton.set_bone_pose_position(bone, position_now.lerp(position_hit, amount))
