extends GdUnitTestSuite

const PLAYER := preload("res://entities/player/player.tscn")
const ZOMBIE := preload("res://entities/zombie/zombie.tscn")


func test_shot_distinguishes_masonry_and_body_and_keeps_aim() -> void:
	var player: Player = auto_free(PLAYER.instantiate())
	add_child(player)
	player.set_physics_process(false)
	var screen := player.get_node("CombatFeedback") as CombatFeedback
	var shot := screen.get_node("Shot") as AudioStreamPlayer
	var wall := screen.get_node("Masonry") as AudioStreamPlayer
	var flesh := screen.get_node("Flesh") as AudioStreamPlayer
	var obstacle: StaticBody3D = auto_free(StaticBody3D.new())
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4, 4, 1)
	shape.shape = box
	obstacle.add_child(shape)
	obstacle.position = Vector3(0, 1, -5)
	add_child(obstacle)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var aim := player.camera.global_transform
	assert_bool(player.weapon.try_fire()).is_true()
	assert_bool(shot.playing and wall.playing).is_true()
	assert_bool(flesh.playing).is_false()
	assert_bool(player.weapon.try_fire()).is_false()
	assert_float(screen.light.light_energy).is_greater(0.0)
	assert_float(player.camera.v_offset).is_greater(0.0)
	assert_bool(player.camera.global_transform == aim).is_true()
	await get_tree().create_timer(0.26).timeout
	assert_float(screen.light.light_energy).is_equal(0.0)
	assert_float(player.camera.v_offset).is_equal(0.0)
	assert_float(player.camera.h_offset).is_equal(0.0)
	wall.stop()
	var target: Zombie = auto_free(ZOMBIE.instantiate())
	target.position = Vector3(0, 0, -2.4)
	add_child(target)
	target.set_physics_process(false)
	await get_tree().physics_frame
	await get_tree().physics_frame
	player.weapon.refill()
	assert_bool(player.weapon.try_fire()).is_true()
	assert_bool(flesh.playing).is_true()
	assert_bool(wall.playing).is_false()


func test_injury_fades_and_reset_does_not_hurt() -> void:
	var player: Player = auto_free(PLAYER.instantiate())
	add_child(player)
	var screen := player.get_node("CombatFeedback") as CombatFeedback
	var shader := screen.material as ShaderMaterial
	player.health.apply_damage(1)
	var strength: float = shader.get_shader_parameter(&"injury")
	assert_float(strength).is_equal(1.0)
	await get_tree().create_timer(0.55).timeout
	player.health.reset()
	strength = shader.get_shader_parameter(&"injury")
	assert_float(strength).is_equal(0.0)
	assert_bool(screen.is_physics_processing()).is_false()


func test_ten_independent_bursts_and_eye_light_on_death() -> void:
	var bursts: Array[ImpactBurst] = []
	for i: int in 10:
		var zombie: Zombie = auto_free(ZOMBIE.instantiate())
		zombie.position.x = i * 3.0
		add_child(zombie)
		zombie.set_physics_process(false)
		var effect := zombie.get_node("ImpactBurst") as ImpactBurst
		bursts.append(effect)
		var contact := Vector3(0.14, 1.15, -0.35)
		zombie.health.apply_damage(1 if i % 2 == 0 else 100, zombie.to_global(contact))
		assert_bool(effect.is_physics_processing()).is_true()
		var wound: Vector3 = effect.skin.get_instance_shader_parameter(&"wound")
		assert_bool(wound.is_equal_approx(contact)).is_true()
		assert_bool(effect._starts[0].is_equal_approx(zombie.to_global(contact))).is_true()
		var pulse: float = effect.skin.get_instance_shader_parameter(&"pulse")
		assert_float(pulse).is_equal(1.0)
	await get_tree().create_timer(0.27).timeout
	for effect: ImpactBurst in bursts:
		var pulse: float = effect.skin.get_instance_shader_parameter(&"pulse")
		assert_float(pulse).is_equal(0.0)
	await get_tree().create_timer(0.61).timeout
	for i: int in bursts.size():
		var life: float = bursts[i].skin.get_instance_shader_parameter(&"life")
		assert_float(life).is_equal(1.0 if i % 2 == 0 else 0.0)
		assert_int(bursts[i].multimesh.visible_instance_count).is_equal(0)
		assert_bool(bursts[i].is_physics_processing()).is_false()
