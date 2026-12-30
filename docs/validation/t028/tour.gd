extends SceneTree
## Video de detalle con cámara independiente. visit.gd valida la lectura a pie.

var camera := Camera3D.new()
var fade := ColorRect.new()
var frame := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var sample := args.has("sample")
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
	fade.color = Color("210e18")
	var plaque := game.get_node("Chapel/Offering") as MeshInstance3D
	var center := plaque.global_position
	for language: String in ["es", "en"]:
		TranslationServer.set_locale(language)
		for i: int in 5:
			await process_frame
		for j: int in 330:
			if sample and j not in [20, 90, 165, 264, 313]:
				continue
			var t := j if language == "es" else 329 - j
			var a := smoothstep(10.0, 184.0, t)
			var b := smoothstep(0.0, 162.0, t)
			var start := Vector3(-6.82, 1.6, -6.76)
			var focus := Vector3(-9.29, 1.64, -5.67)
			var end := Vector3(-8.22, 2.03, -4.31)
			camera.look_at_from_position(start.lerp(end, a), focus.lerp(center, b))
			fade.modulate.a = 1.0 - smoothstep(0.0, 12.0, float(mini(j, 329 - j)))
			await process_frame
			RenderingServer.force_draw(true, 1.0 / 30.0)
			var img := root.get_texture().get_image()
			if sample:
				img.resize(736, 414)
			if img.save_jpg(args[0].path_join("%04d.jpg" % frame), 0.96) != OK:
				quit(1)
				return
			frame += 1
		print(language, " ", frame)
	game.queue_free()
	for i: int in 6:
		await process_frame
	quit()
