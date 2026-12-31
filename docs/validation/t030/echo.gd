extends SceneTree
## Dos salidas. La toma de detalle retrasa las oleadas y muestra en tres
## columnas el mismo instante de la misma partida, sin avanzar entre cámaras.
var game: Game
var camera := Camera3D.new()
var output := ""
var sample := false
var frame := 0
var failed := false

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	output = args[0]
	sample = args.has("sample")
	TranslationServer.set_locale("es")
	root.size = Vector2i(1280, 720)
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(camera)
	for delayed: bool in [false, true]:
		seed(30)
		game = (load("res://scenes/game.tscn") as PackedScene).instantiate()
		root.add_child(game)
		game.ambience._rng.seed = 30
		game._rng.seed = 30
		game.player.rotation.y = PI
		game.player.reset_physics_interpolation()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if delayed:
			game._pause_timer.stop()
			game.hud.hide()
			game.player.hide()
			camera.make_current()
		else:
			game.player.camera.make_current()
		(game.get_node("Candles/Crypt") as Candle).ignite()
		(game.get_node("Candles/Loft") as Candle).ignite()
		var end := 780 if delayed else 168
		for j: int in end:
			if j == 24:
				(game.get_node("Candles/Altar") as Candle).ignite()
			if j == (630 if delayed else 76):
				if delayed:
					game.player.show()
					game.hud.show()
					game.player.camera.make_current()
				Input.action_press("move_forward")
			if j == (664 if delayed else 105):
				Input.action_release("move_forward")
			await process_frame
			var fx := game.fourth_bell
			if j in [24, 88, 115, 325, 403, 446, 509, 548, 624, 676]:
				print("frame=", frame, " bell=", fx.bell.playing, " hit=", fx.strike.playing,
						" dust=", fx.dust.visible, " door=", game.exit_door.is_open, " victory=", game._goal.won)
			if not sample or j in [10, 57, 86, 112, 160, 237, 304, 338, 352, 403, 479, 509, 525, 541, 561, 581, 615, 641, 697]:
				var shot: Image
				if not delayed or j >= 630:
					shot = _capture()
				else:
					shot = _detail(j)
				if sample:
					shot.resize(608, 342)
				if shot.save_jpg(output.path_join("%04d.jpg" % frame), 0.96) != OK:
					failed = true
			frame += 1
		print("END delayed=", delayed, " won=", game._goal.won, " frame=", frame)
		if not game._goal.won or not game.end_screen.visible:
			failed = true
		paused = false
		root.remove_child(game)
		game.queue_free()
	camera.queue_free()
	for i: int in 12:
		await process_frame
		OS.delay_msec(12)
	quit(1 if failed else 0)


func _capture() -> Image:
	camera.force_update_transform()
	RenderingServer.force_draw(true, 1.0 / 30.0)
	return root.get_texture().get_image()


func _detail(j: int) -> Image:
	var t := float(j)
	if j < 99:
		camera.fov = 43.0
		camera.look_at_from_position(Vector3(-0.76 + 0.008*t, 1.68, -10.1), Vector3(0,1.43,-11.83))
	elif j < 205:
		camera.fov = 55.0
		camera.look_at_from_position(Vector3(0,1.68,8.4+(t-99.0)*0.017), Vector3(0,2.04,14.25))
	elif j < 332:
		camera.fov = 64.0
		var sweep := smoothstep(205.0,332.0,t)
		camera.look_at_from_position(Vector3(0,1.9,6.5-5.7*sweep), Vector3(2.5+5.7*sweep,1.53,-2.0))
	elif j < 527:
		return _triptych(smoothstep(332.0,527.0,t))
	else:
		var pan := smoothstep(527.0,629.0,t)
		camera.fov = 73.0
		camera.look_at_from_position(Vector3(-0.42, 3.75-1.45*pan, 8.46-3.0*pan), Vector3(0,6.90-4.0*pan,-1))
	return _capture()


func _triptych(t: float) -> Image:
	var image := Image.create(1280,720,false,Image.FORMAT_RGB8)
	var offsets: Array[Vector3] = [Vector3(-0.68,0.41,1.18), Vector3(-0.59,0.36,1.25), Vector3(0.88,0.58,1.49)]
	camera.fov = 37.0
	for k: int in 3:
		var candle := game._candles.get_child(k) as Candle
		var target := candle.global_position + Vector3.UP * (0.33 * candle.scale.y)
		camera.look_at_from_position(target + offsets[k] * (1.06-0.13*t),target)
		var view := _capture()
		view.convert(Image.FORMAT_RGB8)
		image.blit_rect(view, Rect2i(428,0,424,720), Vector2i(428*k,0))
	return image
