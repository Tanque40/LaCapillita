extends SceneTree
## Captura las dos salidas con el reloj de Movie Maker a 30 FPS.
## En la segunda se retrasa la oleada para aislar los sonidos del desenlace.
var output: String
var frame := 0
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	TranslationServer.set_locale("es")
	if change_scene_to_file("res://scenes/game.tscn") != OK:
		quit(1)
		return
	await scene_changed
	for delayed: bool in [false, true]:
		var game := current_scene as Game
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		game.ambience._rng.seed = 31
		game._rng.seed = 31
		if delayed:
			game._pause_timer.stop()
		else:
			game.player.rotation.y = PI
			game.player.reset_physics_interpolation()
		(game.get_node("Candles/Crypt") as Candle).ignite()
		(game.get_node("Candles/Loft") as Candle).ignite()
		var crossed := -1
		var heard := false
		var start := 597 if delayed else 77
		var end := 990 if delayed else 470
		print("START delayed=", delayed, " frame=", frame)
		for j: int in end:
			if j == 24:
				(game.get_node("Candles/Altar") as Candle).ignite()
			if delayed and j < start:
				var turn := smoothstep(512.0, 591.0, j)
				var sweep := 0.44 * smoothstep(0.0, 130.0, j) - 0.97 * smoothstep(130.0, 349.0, j)
				game.player.rotation.y = sweep * (1.0 - turn) - PI * turn
				game.player.camera.rotation.x = 0.43 * smoothstep(399.0, 495.0, j) * (1.0 - turn)
			if j == start:
				Input.action_press("move_forward")
			if j == start + 30:
				Input.action_release("move_forward")
			await process_frame
			if game.fourth_bell.bell.playing and not heard:
				heard = true
				print("FOURTH frame=", frame)
			if game._goal.won and crossed < 0:
				crossed = frame
				print("CROSSED frame=", frame, " locale=", TranslationServer.get_locale())
				if not paused or not game.ambience.result.playing or game.ambience.result.stream != ChapelAudio.VICTORY:
					failed = true
			_capture()
		if heard != delayed or crossed < 0 or game.ambience.result.playing or not game.end_screen.visible:
			push_error("Unexpected outcome or lingering audio")
			failed = true
			break
		if delayed:
			var retry := game.end_screen.get_node("%Retry") as Button
			var motion := InputEventMouseMotion.new()
			motion.position = retry.get_global_rect().get_center()
			root.push_input(motion, true)
			for down: bool in [true, false]:
				var click := InputEventMouseButton.new()
				click.button_index = MOUSE_BUTTON_LEFT
				click.position = motion.position
				click.pressed = down
				root.push_input(click, true)
		else:
			TranslationServer.set_locale("en")
			for down: bool in [true, false]:
				var key := InputEventKey.new()
				key.physical_keycode = KEY_R
				key.pressed = down
				root.push_input(key)
		for j: int in 30:
			await process_frame
			if current_scene != null:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			_capture()
		var fresh := current_scene as Game
		if is_instance_valid(game) or fresh == null or paused or fresh.candles_lit != 0 or fresh.ambience.result.playing:
			push_error("Restart failed")
			failed = true
			break
		print("RESTART button=", delayed, " frame=", frame)
	current_scene.queue_free()
	for i: int in 10:
		await process_frame
		OS.delay_msec(12)
	quit(1 if failed else 0)


func _capture() -> void:
	RenderingServer.force_draw(true, 1.0 / 30.0)
	var shot := root.get_texture().get_image()
	if shot.save_jpg(output.path_join("%04d.jpg" % frame), 0.96) != OK:
		failed = true
	frame += 1
