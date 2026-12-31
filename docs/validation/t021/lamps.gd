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
	await _take("altar", Vector3(0.14,1.62,-7.45), Vector3(0,1.97,-12.05), 54, Vector3(-0.58,0,-1.62))
	await _take("misal", Vector3(-0.84,1.89,-10.02), Vector3(0,1.245,-11.88), 45, Vector3(1.53,0.07,-0.08))
	await _take("cripta", Vector3(5.88,1.64,-1.0), Vector3(9.38,1.76,-0.74), 56, Vector3(0.37,0,0.32))
	await _take("ofrenda", Vector3(8.78,2.04,-1.56), Vector3(10.12,2.09,-2.27), 43, Vector3(-0.04,0.23,-1.05))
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
		if j == 124 and title in ["altar", "cripta"]:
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
			var state := "-off.png" if j == 34 else "-end.png"
			if still.save_png(output.path_join(title + state)) != OK:
				failed = true
		if sample:
			img.resize(624, 351)
		if img.save_jpg(output.path_join("%04d.jpg" % frame), 0.96) != OK:
			failed = true
		frame += 1
	print(title, " ", frame, " lit=", game.candles_lit, " door=", game.exit_door.is_open)
	if title in ["altar", "cripta"] and (not game.exit_door.is_open or game.candles_lit != 3):
		failed = true
	for sound: Node in game.find_children("*", "AudioStreamPlayer", true, false):
		(sound as AudioStreamPlayer).stop()
	game.queue_free()
	for i: int in 8:
		OS.delay_msec(12)
		await process_frame
