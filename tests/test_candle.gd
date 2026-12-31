## Interacción desde la cámara en la escena real, con la primera oleada aplazada.
extends GdUnitTestSuite

const GAME_SCENE: PackedScene = preload("res://scenes/game.tscn")
const APPROACHES: Array[Vector3] = [
	Vector3(0, 0.02, -10.92), Vector3(6.47, 0.02, -0.95), Vector3(2.6, 3.52, 10.0)
]

var _locale: String
var _game: Game
var _prompt: Label
var _counter: Label
var _events: Array[int] = []


func before_test() -> void:
	_locale = TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	_events.clear()
	_game = auto_free(GAME_SCENE.instantiate())
	_game.waves = _game.waves.duplicate()
	_game.waves.first_wave_delay_seconds = 120.0
	add_child(_game)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_prompt = _game.hud.get_node("CandlePrompt")
	_counter = _game.hud.get_node("CandleLabel")
	for child: Node in _game.get_node("Candles").get_children():
		(child as Candle).lit.connect(_record)


func after_test() -> void:
	Input.action_release("move_forward")
	Input.action_release("shoot")
	get_tree().paused = false
	TranslationServer.set_locale(_locale)


func _record(index: int) -> void:
	_events.append(index)


func _candle(i: int) -> Candle:
	return _game.get_node("Candles").get_child(i) as Candle


func _settle() -> void:
	for frame: int in 3:
		await get_tree().physics_frame


func _look_at(i: int, from: Vector3) -> void:
	_game.player.position = from
	_game.player.velocity = Vector3.ZERO
	_game.player.camera.look_at(_candle(i).global_position + Vector3.UP * 0.24)
	await _settle()


func _press_e() -> void:
	for down: bool in [true, false]:
		var key := InputEventKey.new()
		key.physical_keycode = KEY_E
		key.pressed = down
		get_viewport().push_input(key)
	await _settle()


func _click() -> void:
	Input.action_press("shoot")
	await _settle()
	Input.action_release("shoot")
	await _settle()


func _activate(i: int) -> void:
	if i == 2:
		await _click()
	else:
		await _press_e()


func _release_altar() -> void:
	for seal: WaxSeal in _game.altar_seals.get_children():
		seal.shatter()


func _aim_at_seal(seal: WaxSeal) -> void:
	_game.player.position = Vector3(0, 0.02, -7)
	_game.player.velocity = Vector3.ZERO
	_game.player.camera.look_at(seal.global_position)
	await _settle()


func test_altar_needs_both_seals_then_e(first: int, test_parameters: Array = [[0], [1]]) -> void:
	var altar := _candle(0)
	var seals := _game.altar_seals
	assert_int(seals.get_child_count()).is_equal(2)
	var first_seal := seals.get_child(first) as WaxSeal
	var second_seal := seals.get_child(1 - first) as WaxSeal
	await _look_at(0, APPROACHES[0])
	assert_bool(_prompt.visible).is_false()
	await _press_e()
	assert_bool(altar.is_lit).is_false()
	var ammo := _game.player.weapon.ammo
	await _aim_at_seal(first_seal)
	await _click()
	assert_bool(first_seal.is_broken).is_true()
	assert_int(first_seal.collision_layer).is_zero()
	assert_bool(second_seal.is_broken).is_false()
	first_seal.shatter()
	await _look_at(0, APPROACHES[0])
	await _press_e()
	assert_bool(altar.is_lit).is_false()
	assert_bool(_prompt.visible).is_false()
	await _look_at(1, APPROACHES[1])
	await get_tree().create_timer(1.3).timeout
	assert_bool(first_seal.visible).is_false()
	assert_float(first_seal._flash.light_energy).is_equal(0.0)
	await _aim_at_seal(second_seal)
	await _click()
	assert_int(_game.player.weapon.ammo).is_equal(ammo - 2)
	assert_bool(second_seal.is_broken).is_true()
	assert_bool(altar.is_protected).is_false()
	assert_int(_game.candles_lit).is_zero()
	await _look_at(0, APPROACHES[0])
	assert_bool(_prompt.visible).is_true()
	await _press_e()
	await _press_e()
	assert_array(_events).is_equal([1])


func test_seals_require_clear_aim_even_when_empty() -> void:
	var seal := _game.altar_seals.get_child(0) as WaxSeal
	var wall := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.0, 2.0, 0.2)
	collision.shape = box
	wall.add_child(collision)
	wall.position = Vector3(-1.26, 1.89, -10.05)
	_game.add_child(wall)
	await _aim_at_seal(seal)
	await _click()
	assert_bool(seal.is_broken).is_false()
	_game.player.weapon.ammo = 0
	Input.action_press("shoot")
	await _settle()
	assert_bool(seal.is_broken).is_false()
	wall.queue_free()
	await _settle()
	assert_bool(seal.is_broken).is_false()
	Input.action_release("shoot")
	await _settle()
	await _click()
	assert_bool(seal.is_broken).is_true()
	assert_int(_game.player.weapon.ammo).is_zero()


func test_empty_spark_cannot_damage_a_zombie_or_pass_through_it() -> void:
	var seal := _game.altar_seals.get_child(1) as WaxSeal
	var actor := _game.zombie_scene.instantiate() as Zombie
	actor.position = Vector3(1.26, 0.95, -10.05)
	_game._zombies.add_child(actor)
	actor.set_physics_process(false)
	var hp := actor.health.current
	_game.player.weapon.ammo = 0
	await _aim_at_seal(seal)
	var ray := _game.player.get_node("Camera3D/InteractionRay") as RayCast3D
	assert_object(ray.get_collider()).is_same(actor)
	await _click()
	assert_int(actor.health.current).is_equal(hp)
	assert_bool(seal.is_broken).is_false()
	assert_int(_game.player.weapon.ammo).is_zero()


func test_each_candle_changes_independently_once() -> void:
	_release_altar()
	assert_int(_game.get_node("Candles").get_child_count()).is_equal(3)
	assert_str(_counter.text).is_equal("Veladoras 0/3")
	for i: int in 3:
		var candle := _candle(i)
		var light := candle.get_node("Fire/Glow") as OmniLight3D
		var glass := candle.get_node("Votive/Glass") as MeshInstance3D
		var original: Material = glass.material_override
		assert_bool(candle.is_lit).is_false()
		assert_bool(light.is_visible_in_tree()).is_false()
		await _look_at(i, APPROACHES[i])
		assert_bool(_prompt.visible).is_equal(i != 2)
		await _activate(i)
		assert_bool(candle.is_lit).is_true()
		assert_bool(light.is_visible_in_tree()).is_true()
		assert_bool(glass.material_override != original).is_true()
		assert_bool(_prompt.visible).is_false()
		await _activate(i)
		assert_int(_events.size()).is_equal(i + 1)
		assert_str(_counter.text).is_equal("Veladoras %d/3" % [i + 1])
	assert_array(_events).is_equal([1, 2, 3])


func test_any_order_works(order: Array, test_parameters: Array = [
	[[0, 1, 2]], [[0, 2, 1]], [[1, 0, 2]], [[1, 2, 0]], [[2, 0, 1]], [[2, 1, 0]]
]) -> void:
	var expected: Array[int] = []
	for i: int in order:
		if i == 0:
			_release_altar()
		await _look_at(i, APPROACHES[i])
		await _activate(i)
		expected.append(i + 1)
	assert_array(_events).is_equal(expected)
	assert_int(_game.candles_lit).is_equal(3)


func test_distance_and_aim_are_required_and_early_input_expires() -> void:
	_release_altar()
	await _look_at(0, Vector3(0, 0.02, -8))
	assert_bool(_prompt.visible).is_false()
	await _press_e()
	await _look_at(0, APPROACHES[0])
	assert_bool(_prompt.visible).is_true()
	_game.player.camera.rotate_y(PI)
	await _settle()
	assert_bool(_prompt.visible).is_false()
	await _press_e()
	assert_array(_events).is_empty()


func test_a_wall_blocks_interaction() -> void:
	_release_altar()
	var wall := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1, 2, 0.05)
	collision.shape = box
	wall.add_child(collision)
	wall.position = Vector3(0, 1.5, -11.41)
	_game.add_child(wall)
	await _look_at(0, APPROACHES[0])
	assert_bool(_prompt.visible).is_false()
	await _press_e()
	assert_array(_events).is_empty()


func test_prompt_and_counter_are_localized() -> void:
	_release_altar()
	await _look_at(0, APPROACHES[0])
	assert_bool(_prompt.visible).is_true()
	assert_str(_prompt.tr(_prompt.text)).is_equal("[E]  Encender veladora")
	TranslationServer.set_locale("en")
	assert_str(_prompt.tr(_prompt.text)).is_equal("[E]  Light candle")
	await _press_e()
	assert_str(_counter.text).is_equal("Candles 1/3")


func test_all_three_approaches_have_routes_from_spawn() -> void:
	var map: RID = _game.player.get_world_3d().navigation_map
	# El servidor sincroniza la región de navegación de forma asíncrona.
	var region := _game.get_node("Chapel/NavigationRegion3D") as NavigationRegion3D
	for frame: int in 60:
		await get_tree().physics_frame
		if NavigationServer3D.map_get_closest_point_owner(map, _game.player.position) == region.get_rid():
			break
	for target: Vector3 in APPROACHES:
		var path: PackedVector3Array = NavigationServer3D.map_get_path(
			map, _game.player.global_position, target, true
		)
		assert_bool(path.is_empty()).is_false()
		if not path.is_empty():
			assert_float(path[-1].distance_to(target)).is_less(0.5)


func test_hanging_candle_is_out_of_reach_and_does_not_reveal_the_action() -> void:
	# Al empujar contra el barandal se alcanza el punto más cercano del coro.
	await _look_at(2, APPROACHES[2])
	Input.action_press("move_forward")
	for frame: int in int(0.4 * Engine.physics_ticks_per_second):
		await get_tree().physics_frame
	Input.action_release("move_forward")
	await _look_at(2, _game.player.position)
	var ray := _game.player.get_node("Camera3D/InteractionRay") as RayCast3D
	assert_object(ray.get_collider()).is_same(_candle(2))
	assert_float(ray.global_position.distance_to(ray.get_collision_point())).is_greater(2.0)
	assert_bool(_prompt.visible).is_false()
	await _press_e()
	assert_bool(_candle(2).is_lit).is_false()
	var before: int = _game.player.weapon.ammo
	await _click()
	assert_int(_game.player.weapon.ammo).is_equal(before - 1)
	assert_array(_events).is_equal([3])
	_game.player.weapon.refill()
	await _click()
	assert_array(_events).is_equal([3])


func test_only_the_hanging_candle_responds_to_a_click() -> void:
	_release_altar()
	await _look_at(0, APPROACHES[0])
	await _click()
	assert_bool(_candle(0).is_lit).is_false()
	assert_bool(_prompt.visible).is_true()
	await _look_at(2, APPROACHES[2])
	await _click()
	assert_bool(_candle(2).is_lit).is_false()


func test_hanging_candle_is_blocked_by_the_tray_from_directly_below() -> void:
	await _look_at(2, Vector3(2.6, 0.02, 7.25))
	await _click()
	assert_bool(_candle(2).is_lit).is_false()


func test_empty_player_needs_a_new_click_and_can_still_escape() -> void:
	_game.player.weapon.ammo = 0
	for seal: WaxSeal in _game.altar_seals.get_children():
		await _aim_at_seal(seal)
		await _click()
		assert_bool(seal.is_broken).is_true()
	assert_int(_game.player.weapon.ammo).is_zero()
	for i: int in 2:
		await _look_at(i, APPROACHES[i])
		await _press_e()
	assert_str(_counter.text).is_equal("Veladoras 2/3")
	Input.action_press("shoot")
	await _settle()
	await _look_at(2, APPROACHES[2])
	assert_bool(_prompt.visible).is_false()
	assert_bool(_candle(2).is_lit).is_false()
	Input.action_release("shoot")
	await _settle()
	await _click()
	assert_int(_game.player.weapon.ammo).is_equal(0)
	assert_array(_events).is_equal([1, 2, 3])
	await get_tree().create_timer(_game.exit_door.opening_seconds + 0.1).timeout
	assert_bool(_game.exit_door.is_open).is_true()
	assert_str(_counter.text).is_equal("Veladoras 3/3")
	assert_bool((_game.hud.get_node("EscapeMessage") as Label).visible).is_true()
	_game.player.position = Vector3(0, 0.01, 13.25)
	_game.player.rotation.y = PI
	Input.action_press("move_forward")
	for frame: int in Engine.physics_ticks_per_second:
		await get_tree().physics_frame
		if get_tree().paused:
			break
	Input.action_release("move_forward")
	assert_bool(_game.end_screen.visible).is_true()
	assert_str((_game.end_screen.get_node("%Title") as Label).text).is_equal("UI_VICTORY")


func test_english_counter_shows_only_progress() -> void:
	_release_altar()
	TranslationServer.set_locale("en")
	for i: int in 2:
		await _look_at(i, APPROACHES[i])
		await _press_e()
	assert_str(_counter.text).is_equal("Candles 2/3")
	await _look_at(2, APPROACHES[2])
	assert_bool(_prompt.visible).is_false()


func test_previewing_flames_does_not_unlock_the_door() -> void:
	for i: int in 3:
		var candle := _candle(i)
		candle.show_flame(true)
		assert_bool(candle.is_lit).is_false()
		assert_bool(candle._fire.visible).is_true()
		assert_object(candle._glass.material_override).is_same(candle.glowing_glass)
		candle.show_flame(false)
		assert_bool(candle._fire.visible).is_false()
		assert_object(candle._glass.material_override).is_same(candle.painted_material)
	assert_int(_game.candles_lit).is_equal(0)
	assert_array(_events).is_empty()
	assert_bool(_game.exit_door._opening).is_false()
	assert_bool(_game.exit_door._sound.playing).is_false()


func test_only_crypt_ignition_reveals_the_mural(last: bool, test_parameters: Array = [
	[false], [true]
]) -> void:
	var mural := _game.get_node("Chapel/CryptMural") as MeshInstance3D
	var paint := mural.material_override as ShaderMaterial
	var bounce := mural.get_node("Bounce") as OmniLight3D
	# Mostrar la llama durante la precarga web no debe revelar el dibujo.
	_candle(1).show_flame(true)
	await _settle()
	_candle(1).show_flame(false)
	if last:
		_release_altar()
		_candle(0).ignite()
		_candle(2).ignite()
	await _look_at(1, Vector3(5.97, 0.01, -0.80))
	await get_tree().process_frame
	var before: float = paint.get_shader_parameter("reveal")
	assert_float(before).is_equal(0.0)
	assert_float(bounce.light_energy).is_equal(0.0)
	await _press_e()
	assert_bool(_candle(1).is_lit).is_true()
	await get_tree().create_timer(1.45).timeout
	var after: float = paint.get_shader_parameter("reveal")
	assert_float(after).is_equal(1.0)
	assert_float(bounce.light_energy).is_greater(0.0)
	assert_int(_game.candles_lit).is_equal(3 if last else 1)
