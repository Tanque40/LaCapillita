## T-013 y T-036. La condición se prueba sin árbol. La integración usa la capilla real.
extends GdUnitTestSuite

const GAME: PackedScene = preload("res://scenes/game.tscn")


func after_test() -> void:
	Input.action_release("move_forward")
	get_tree().paused = false


func test_only_released_candles_can_be_lit_once() -> void:
	var goal := WinCondition.new(3)
	for index: int in [-1, 0, 4]:
		assert_bool(goal.release_candle(index)).is_false()
		assert_bool(goal.light(index)).is_false()
	assert_bool(goal.light(1)).is_false()
	assert_bool(goal.release_candle(2)).is_true()
	assert_bool(goal.release_candle(2)).is_false()
	assert_bool(goal.light(1)).is_false()
	assert_int(goal.count()).is_zero()
	assert_bool(goal.light(2)).is_true()
	assert_bool(goal.light(2)).is_false()
	assert_bool(goal.release_candle(2)).is_false()
	assert_int(goal.count()).is_equal(1)


func test_all_orders_require_one_ring_then_an_open_door_and_crossing() -> void:
	for order: Array in [[1, 2, 3], [1, 3, 2], [2, 1, 3], [2, 3, 1], [3, 1, 2], [3, 2, 1]]:
		var goal := WinCondition.new(3)
		for index: int in order:
			assert_bool(goal.release_candle(index)).is_true()
			assert_bool(goal.ring()).is_false()
			assert_bool(goal.cross(true)).is_false()
			assert_bool(goal.light(index)).is_true()
		assert_int(goal.count()).is_equal(3)
		assert_bool(goal.can_ring()).is_true()
		assert_bool(goal.can_open()).is_false()
		assert_bool(goal.cross(true)).is_false()
		assert_bool(goal.ring()).is_true()
		assert_bool(goal.can_ring()).is_false()
		assert_bool(goal.ring()).is_false()
		assert_bool(goal.can_open()).is_true()
		assert_bool(goal.cross(false)).is_false()
		assert_bool(goal.finished).is_false()
		assert_bool(goal.cross(true)).is_true()
		assert_bool(goal.cross(true)).is_false()
		assert_bool(goal.lose()).is_false()
		assert_bool(goal.won).is_true()


func test_an_empty_level_cannot_be_won() -> void:
	var goal := WinCondition.new(0)
	assert_bool(goal.ring()).is_false()
	assert_bool(goal.cross(true)).is_false()
	assert_bool(goal.won).is_false()


func test_death_stops_progress_before_and_after_the_ring() -> void:
	# Interrumpir tras cada liberación, encendido y el repique.
	for step: int in range(8):
		var goal := WinCondition.new(3)
		for action: int in step:
			var index := goal.count() + 1
			if action == 6:
				assert_bool(goal.ring()).is_true()
			elif action % 2 == 0:
				assert_bool(goal.release_candle(index)).is_true()
			else:
				assert_bool(goal.light(index)).is_true()
		var progress := goal.count()
		assert_bool(goal.lose()).is_true()
		assert_bool(goal.finished).is_true()
		assert_bool(goal.lose()).is_false()
		for index: int in [1, 2, 3]:
			assert_bool(goal.release_candle(index)).is_false()
			assert_bool(goal.light(index)).is_false()
		assert_int(goal.count()).is_equal(progress)
		assert_bool(goal.ring()).is_false()
		assert_bool(goal.can_open()).is_false()
		assert_bool(goal.cross(true)).is_false()
		assert_bool(goal.won).is_false()
		# Reiniciar recarga la escena y crea otra condición sin progreso.
		var fresh := WinCondition.new(3)
		assert_int(fresh.count()).is_zero()
		assert_bool(fresh.finished or fresh.can_ring() or fresh.can_open()).is_false()
		for index: int in [1, 2, 3]:
			assert_bool(fresh.light(index)).is_false()
			assert_bool(fresh.release_candle(index)).is_true()


func test_death_during_opening_cancels_the_bell_and_keeps_the_defeat() -> void:
	var game: Game = auto_free(GAME.instantiate())
	add_child(game)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for seal: WaxSeal in game.altar_seals.get_children():
		seal.shatter()
	game._ring_bell()
	assert_bool(game.fourth_bell._sequence == null).is_true()
	for child: Node in game.get_node("Candles").get_children():
		(child as Candle).ignite()
	assert_bool(game._goal.can_open()).is_true()
	assert_bool(game.exit_door.is_open).is_false()
	game.player.health.apply_damage(game.player.health.current)
	game._ring_bell()
	game.exit_door.crossed.emit()
	assert_bool(game._goal.finished).is_true()
	assert_bool(game._goal.won).is_false()
	assert_bool(game.fourth_bell._sequence.is_valid()).is_false()
	assert_bool((game.exit_door.get_node("Chime") as AudioStreamPlayer).playing).is_false()
	assert_bool(game.end_screen.visible).is_true()


func test_door_blocks_the_player_until_it_finishes_opening() -> void:
	var game: Game = auto_free(GAME.instantiate())
	add_child(game)
	for seal: WaxSeal in game.altar_seals.get_children():
		seal.shatter()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var door: ExitDoor = game.exit_door
	door.opening_seconds = 0.35
	var barrier := door.get_node("Barrier/CollisionShape3D") as CollisionShape3D
	var sound := door.get_node("Chime") as AudioStreamPlayer
	(game.get_node("Candles/Crypt") as Candle).ignite()
	(game.get_node("Candles/Loft") as Candle).ignite()
	game.player.rotation.y = PI
	Input.action_press("move_forward")
	for frame: int in Engine.physics_ticks_per_second:
		await get_tree().physics_frame
	assert_float(game.player.position.z).is_between(13.6, 13.9)
	assert_bool(sound.playing).is_false()
	assert_bool(game.fourth_bell._sequence == null).is_true()
	assert_bool(barrier.disabled).is_false()
	(game.get_node("Candles/Altar") as Candle).ignite()
	assert_bool(sound.playing).is_true()
	assert_bool(game.fourth_bell._sequence.is_running()).is_true()
	assert_bool(barrier.disabled).is_false()
	for frame: int in int(0.5 * door.opening_seconds * Engine.physics_ticks_per_second):
		await get_tree().physics_frame
	assert_bool(door.is_open).is_false()
	assert_bool(get_tree().paused).is_false()
	for frame: int in Engine.physics_ticks_per_second:
		await get_tree().physics_frame
		if get_tree().paused:
			break
	assert_bool(door.is_open).is_true()
	assert_bool(barrier.disabled).is_true()
	assert_float((door.get_node("Left") as Node3D).rotation.y).is_equal_approx(-PI / 2.0, 0.001)
	assert_float((door.get_node("Right") as Node3D).rotation.y).is_equal_approx(PI / 2.0, 0.001)
	assert_bool(get_tree().paused).is_true()
	assert_bool(game.hud.visible).is_false()
	assert_bool(game.end_screen.visible).is_true()
	assert_bool(game.player.can_process()).is_false()
	assert_bool(game.fourth_bell._sequence.is_valid()).is_false()
	assert_bool(game.fourth_bell.bell.playing or game.fourth_bell.dust.visible).is_false()
	assert_bool(sound.playing).is_false()
	game.player.health.apply_damage(game.player.health.current)
	assert_str((game.end_screen.get_node("%Title") as Label).text).is_equal("UI_VICTORY")


func test_victory_is_localized() -> void:
	var previous: String = TranslationServer.get_locale()
	var game: Game = auto_free(GAME.instantiate())
	add_child(game)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var screen := game.end_screen
	var subtitle := screen.get_node("%Wave") as Label
	var action := screen.get_node("%Action") as Label
	TranslationServer.set_locale("es")
	screen.show_victory()
	assert_str(tr("UI_VICTORY")).is_equal("Escapaste")
	assert_str(subtitle.text).is_equal("Tres veladoras encendidas")
	assert_str(action.tr(action.text)).is_equal("Volver a jugar")
	TranslationServer.set_locale("en")
	screen.show_victory()
	assert_str(tr("UI_VICTORY")).is_equal("You escaped")
	assert_str(subtitle.text).is_equal("All three candles lit")
	assert_str(action.tr(action.text)).is_equal("Play again")
	TranslationServer.set_locale(previous)
