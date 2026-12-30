extends SceneTree
## Cada toma comienza en una escena limpia. Los dos fotogramas de referencia
## repiten transformación y campo de visión antes y después del encendido.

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
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(camera)
	await _take("entrada", Vector3(0, 1.6, 11.5), Vector3(0, 2.86, -10.8), 68, Vector3(0, 0, -2.9))
	await _take("coro", Vector3(1.15, 5.1, 10.5), Vector3(0.6, 3.39, -1.0), 67, Vector3(1.6, 0, -0.38))
	await _take("bautisterio", Vector3(-6.82, 1.6, 2.25), Vector3(-9.37, 2.08, -0.25), 68, Vector3(-0.86, 0.22, -0.69))
	await _take("cripta", Vector3(5.97, 1.6, -0.8), Vector3(8.76, 1.51, -0.91), 56, Vector3(0.29, 0, -0.36))
	await _take("altar", Vector3(0.08, 1.6, -7.2), Vector3(0, 2.41, -12.05), 62, Vector3(0.89, 0, -1.22))
	await _take("salida", Vector3(0, 1.6, 7.55), Vector3(0, 1.94, 14.25), 62, Vector3(0, 0, 1.89))
	print("FRAMES ", frame)
	quit(1 if failed else 0)


func _take(title: String, eye: Vector3, target: Vector3, angle: float, travel: Vector3) -> void:
	seed(2110)
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate() as Game
	root.add_child(game)
	game._pause_timer.stop()
	game.hud.hide()
	game.player.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	camera.make_current()
	camera.fov = angle
	for j: int in 210:
		if j == 109:
			for child: Node in game.get_node("Candles").get_children():
				(child as Candle).ignite()
		var t := smoothstep(0.0, 209.0, float(maxi(0, j - 1)))
		camera.look_at_from_position(eye + travel * t, target)
		camera.force_update_transform()
		await process_frame
		if sample and j not in [34, 187]:
			continue
		RenderingServer.force_draw(true, 1.0 / 30.0)
		var img := root.get_texture().get_image()
		if j in [34, 187]:
			camera.look_at_from_position(eye, target)
			camera.force_update_transform()
			RenderingServer.force_draw(true, 0.0)
			var still := root.get_texture().get_image()
			var state := "-off.png" if j == 34 else "-on.png"
			if still.save_png(output.path_join(title + state)) != OK:
				failed = true
		if sample:
			img.resize(624, 351)
		if img.save_jpg(output.path_join("%04d.jpg" % frame), 0.96) != OK:
			failed = true
		frame += 1
	print(title, " ", frame, " lit=", game.candles_lit, " door=", game.exit_door.is_open)
	if not game.exit_door.is_open or game.candles_lit != 3:
		failed = true
	for sound: Node in game.find_children("*", "AudioStreamPlayer", true, false):
		(sound as AudioStreamPlayer).stop()
	game.queue_free()
	for i: int in 8:
		OS.delay_msec(12)
		await process_frame
