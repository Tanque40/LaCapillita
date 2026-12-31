extends SceneTree
## Una toma continua. Las oleadas esperan para escuchar la mezcla sin combate.
## El argumento opcional "control" repite el recorrido sin encender la mecha.

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var control := args.has("control")
	root.size = Vector2i(1280, 720)
	TranslationServer.set_locale("es")
	seed(29)
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate() as Game
	root.add_child(game)
	game._pause_timer.stop()
	game.ambience._rng.seed = 29
	var knocks := game.crypt_knocks
	knocks._rng.seed = 29
	var player := game.player
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	player.position = Vector3(4.08, 0.01, -0.95)
	player.rotation.y = -PI / 2.0
	player.reset_physics_interpolation()
	var candle := game.get_node("Candles/Crypt") as Candle
	var starts := 0
	var was_playing := false
	var strike := -1
	var failed := false
	for j: int in 684:
		if j in [22, 340]:
			Input.action_press("move_forward")
		if j in [34, 352]:
			Input.action_release("move_forward")
		if j == 294:
			Input.action_press("move_back")
		if j == 306:
			Input.action_release("move_back")
		if j == strike and not control:
			if not knocks.sound.playing:
				failed = true
			for down: bool in [true, false]:
				var key := InputEventKey.new()
				key.physical_keycode = KEY_E
				key.pressed = down
				root.push_input(key)
		await process_frame
		if knocks.sound.playing != was_playing:
			was_playing = knocks.sound.playing
			print(j, " playing=", was_playing, " candles=", game.candles_lit)
			if was_playing:
				starts += 1
				if starts == 2:
					strike = j + roundi(3.02 * 30.0 / knocks.sound.pitch_scale)
		if j > strike + 1 and strike >= 0 and not control:
			if not candle.is_lit or knocks.sound.playing or not knocks.wait_timer.is_stopped():
				failed = true
		var t := float(j)
		var look := Vector3(7.4, 1.04, -0.95)
		look += Vector3(0, 0.68, -0.73) * (1.0 - smoothstep(3.0, 83.0, t))
		look += Vector3(0, -0.38, 0.33) * (smoothstep(96.0, 167.0, t) - smoothstep(220.0, 305.0, t))
		look += Vector3(0, 0.4, 0.58) * (smoothstep(278.0, 329.0, t) - smoothstep(347.0, 408.0, t))
		look += Vector3(0, 0.42, -0.13) * smoothstep(546.0, 657.0, t)
		player.camera.look_at(look)
		if not args.is_empty():
			RenderingServer.force_draw(true, 1.0 / 30.0)
			if not control:
				var path := args[0].path_join("%04d.jpg" % j)
				if root.get_texture().get_image().save_jpg(path, 0.96) != OK:
					failed = true
	print("starts=", starts, " E=", strike, " lit=", candle.is_lit, " failed=", failed)
	failed = failed or starts != 2 or candle.is_lit == control
	game.queue_free()
	for i: int in 16:
		await process_frame
		OS.delay_msec(12)
	quit(1 if failed else 0)
