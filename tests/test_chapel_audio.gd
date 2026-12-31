extends GdUnitTestSuite

const GAME := preload("res://scenes/game.tscn")
var game: Game


func before_test() -> void:
	game = auto_free(GAME.instantiate())
	add_child(game)
	game._pause_timer.stop()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func after_test() -> void:
	Input.action_release("move_forward")
	get_tree().paused = false


func test_web_preview_is_silent_until_play_begins() -> void:
	var mix := game.ambience
	game.end_screen.show_victory()
	game.end_screen.show_defeat(1)
	game.end_screen.hide()
	assert_bool(mix.result.playing or mix.wind.playing).is_false()
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert_bool(mix.wind.playing).is_true()
	assert_int((mix.wind.stream as AudioStreamWAV).loop_mode).is_equal(AudioStreamWAV.LOOP_FORWARD)
	assert_bool(mix.step.playing).is_false()


func test_player_steps_change_on_the_wooden_loft() -> void:
	var mix := game.ambience
	for wood: bool in [false, true]:
		if wood:
			game.player.position = Vector3(-3.2, 3.53, 12.85)
			game.player.velocity = Vector3.ZERO
		# Los dos puntos de prueba empiezan unos centímetros sobre el suelo.
		for tick: int in 24:
			await get_tree().physics_frame
		assert_bool(game.player.is_on_floor()).is_true()
		Input.action_press("move_forward")
		for i: int in 56:
			await get_tree().physics_frame
		Input.action_release("move_forward")
		assert_bool(mix.step.playing).is_true()
		var surfaces: Array = ChapelAudio.WOOD if wood else ChapelAudio.STONE
		assert_bool(mix.step.stream in surfaces).is_true()


func test_nearby_voice_stops_on_death_and_door_takes_priority() -> void:
	var mix := game.ambience
	var actor := game.zombie_scene.instantiate() as Zombie
	actor.position = Vector3(0, 0.05, 6)
	actor.target = game.player
	game._zombies.add_child(actor)
	for i: int in 85:
		await get_tree().physics_frame
	assert_bool(mix.voice.playing and actor._foot.playing).is_true()
	actor.health.apply_damage(actor.health.current)
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert_bool(mix.voice.playing or actor._foot.playing).is_false()
	mix.bell.play()
	for seal: WaxSeal in game.altar_seals.get_children():
		seal.shatter()
	for candle: Node in game._candles.get_children():
		(candle as Candle).ignite()
	assert_bool(mix.bell.playing).is_false()
	assert_bool(game.exit_door._sound.playing).is_true()


func test_victory_bells_play_once_in_stereo_while_paused() -> void:
	var result := game.ambience.result
	var cue := ChapelAudio.VICTORY as AudioStreamWAV
	assert_bool(cue.stereo).is_true()
	assert_int(cue.loop_mode).is_equal(AudioStreamWAV.LOOP_DISABLED)
	for seal: WaxSeal in game.altar_seals.get_children():
		seal.shatter()
	for candle: Node in game._candles.get_children():
		(candle as Candle).ignite()
	assert_bool(result.playing).is_false()
	await get_tree().create_timer(game.exit_door.opening_seconds + 0.1).timeout
	game.exit_door.crossed.emit()
	assert_bool(get_tree().paused and result.can_process() and result.playing).is_true()
	assert_bool(result.stream == cue).is_true()
	# Una segunda señal de cruce tras el silencio no debe repetir el repique.
	result.stop()
	game.exit_door.crossed.emit()
	assert_bool(result.playing).is_false()
