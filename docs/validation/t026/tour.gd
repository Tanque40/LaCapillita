extends SceneTree
## T-026. Tres tomas a 1.60 m sobre el piso. La prueba jugable se hace con walk.gd.

var camera := Camera3D.new()
var fade := ColorRect.new()
var frame := 0
var sample := false
var output := ""


func _initialize() -> void:
	_run.call_deferred()


func _take(title: String, a: Vector3, b: Vector3, start: Vector3, target: Vector3,
		angle: float, bend := Vector3.ZERO) -> void:
	for j: int in 240:
		if sample and j not in [20, 105, 223]:
			continue
		var u := smoothstep(10.0, 212.0, float(j))
		var pos := a.lerp(b, u) + bend * sin(PI * u)
		camera.look_at_from_position(pos, start.lerp(target, smoothstep(0.0, 0.87, u)))
		camera.fov = lerpf(75.0, angle, smoothstep(0.37, 1.0, u))
		fade.modulate.a = 1.0 - smoothstep(0.0, 12.0, float(mini(j, 239 - j)))
		await process_frame
		RenderingServer.force_draw(true, 1.0 / 30.0)
		var img := root.get_texture().get_image()
		if j == 211 and not sample:
			camera.fov = 75.0
			RenderingServer.force_draw(true, 0.0)
			var still := root.get_texture().get_image()
			if still.save_png(output.path_join(title + ".png")) != OK:
				quit(1)
				return
		if sample:
			img.resize(640, 360)
		if img.save_jpg(output.path_join("%04d.jpg" % frame), 0.96) != OK:
			quit(1)
			return
		frame += 1
	print(title, " ", frame)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	sample = args.has("sample")
	output = args[0]
	seed(2026)
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate() as Game
	root.add_child(game)
	game._pause_timer.stop()
	game.hud.hide()
	game.player.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	root.add_child(camera)
	camera.make_current()
	var layer := CanvasLayer.new()
	root.add_child(layer)
	layer.add_child(fade)
	fade.size = Vector2(1280, 720)
	fade.color = Color("170e16")
	for i: int in 6:
		await process_frame
		RenderingServer.force_draw(true, 1.0 / 30.0)
	await _take("bautisterio", Vector3(-6.94, 1.6, 2.39), Vector3(-8.45, 1.6, -0.25),
			Vector3(-9.54, 1.89, 0.04), Vector3(-8.45, 2.58, -1.975), 60.0,
			Vector3(0.54, 0.0, -0.24))
	await _take("coro", Vector3(-3.52, 5.1, 9.76), Vector3(0, 5.1, 11.8),
			Vector3(0.4, 5.4, 13.2), Vector3(0, 6.06, 14.22), 55.0)
	await _take("campanario", Vector3(-7.4, 8.6, 12.68), Vector3(-7.58, 8.6, 13.85),
			Vector3(-9.1, 9.04, 15.22), Vector3(-7.58, 8.57, 15.476), 56.0)
	game.queue_free()
	for i: int in 8:
		await process_frame
	quit()
