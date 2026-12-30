extends SceneTree
## Dos tomas con la cámara del jugador y una repetición de detalle.
## La partida con oleadas se valida por separado con el recorrido de T-020.

var output := ""
var sample := false
var frame := 0
var fade := ColorRect.new()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	output = args[0]
	sample = args.has("sample")
	TranslationServer.set_locale("es")
	var layer := CanvasLayer.new()
	layer.layer = 100
	root.add_child(layer)
	layer.add_child(fade)
	fade.size = Vector2(1280, 720)
	fade.color = Color("170e16")
	if not await _take("primera", 180):
		quit(1)
		return
	if not await _take("detalle", 300):
		quit(1)
		return
	if not await _take("ultima", 180):
		quit(1)
		return
	print("OK ", frame)
	quit()


func _take(take: String, count: int) -> bool:
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate() as Game
	root.add_child(game)
	game._pause_timer.stop()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var crypt := game.get_node("Candles/Crypt") as Candle
	var mural := game.get_node("Chapel/CryptMural") as MeshInstance3D
	var material := mural.material_override as ShaderMaterial
	if take == "ultima":
		(game.get_node("Candles/Altar") as Candle).ignite()
		(game.get_node("Candles/Loft") as Candle).ignite()
	game.player.position = Vector3(5.97, 0.01, -0.80)
	for k: int in 6:
		await process_frame
	game.player.camera.look_at(crypt.global_position + Vector3.UP * 0.43)
	var fixed := game.player.camera.global_transform
	var detail := take == "detalle"
	var cam := Camera3D.new()
	game.add_child(cam)
	if detail:
		game.hud.hide()
		game.player.hide()
		cam.make_current()
	for j: int in count:
		if j == 60:
			for down: bool in [true, false]:
				var key := InputEventKey.new()
				key.physical_keycode = KEY_E
				key.pressed = down
				root.push_input(key)
		await process_frame
		if not fixed.is_equal_approx(game.player.camera.global_transform):
			push_error("Camera moved")
			return false
		if j == 50 or j == 126:
			var value: float = material.get_shader_parameter("reveal")
			print(take, " ", j, " candles=", game.candles_lit, " reveal=", value)
			if value != (0.0 if j == 50 else 1.0) or crypt.is_lit != (j == 126):
				return false
		if detail:
			var t := smoothstep(107.0, 267.0, float(j))
			var origin := Vector3(6.47, 1.35, -1.30).lerp(Vector3(8.78, 1.95, -0.75), t)
			var target := Vector3(10.29, 1.58, -0.39).lerp(Vector3(10.29, 1.88, -0.75), t)
			cam.look_at_from_position(origin, target)
			cam.fov = lerpf(41.0, 65.0, t)
		fade.modulate.a = 1.0 - smoothstep(0.0, 11.0, float(mini(j, count - 1 - j)))
		if sample and j not in [50, 78, 126, 188, 268]:
			continue
		RenderingServer.force_draw(true, 1.0 / 30.0)
		var img := root.get_texture().get_image()
		if sample:
			img.resize(736, 414)
		elif not detail and j in [50, 126]:
			var name := take + ("-antes.png" if j == 50 else "-despues.png")
			if img.save_png(output.path_join(name)) != OK:
				return false
		if img.save_jpg(output.path_join("%04d.jpg" % frame), 0.96) != OK:
			return false
		frame += 1
	# Detener los sonidos de la puerta antes de retirar la toma.
	for node: Node in game.find_children("*", "AudioStreamPlayer", true, false):
		(node as AudioStreamPlayer).stop()
	for i: int in 16:
		OS.delay_msec(12)
		await process_frame
	game.queue_free()
	for k: int in 5:
		await process_frame
	return true
