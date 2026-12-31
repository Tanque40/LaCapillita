extends SceneTree
## Ejecutar con --disable-render-loop --fixed-fps 30 y un renderizador real.
## La cámara mira desde la nave. Las muestras quedan dentro de ambas hojas
## durante el giro y al final, sin incluir el sol ni las jambas.

func _initialize() -> void:
	_check.call_deferred()


func _check() -> void:
	root.size = Vector2i(1280, 720)
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate() as Game
	root.add_child(game)
	game._pause_timer.stop()
	game.hud.hide()
	game.player.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.make_current()
	camera.fov = 53
	camera.look_at_from_position(Vector3(0, 1.64, 10.55), Vector3(0, 2.04, 14.25))
	for i: int in 5:
		await process_frame
	var closed := _capture()
	for node: Node in game._candles.get_children():
		(node as Candle).ignite()
	var passed := true
	for frame: int in 66:
		await process_frame
		if frame in [30, 65]:
			var image := _capture()
			var area := Rect2i(410, 240, 35, 340)
			var left := _gain(closed, image, area)
			area.position.x = image.get_width() - area.end.x
			var right := _gain(closed, image, area)
			print("frame=", frame, " left=", left, " right=", right)
			if minf(left, right) < 0.06 or minf(left, right) < 0.8 * maxf(left, right):
				push_error("La luz del umbral debe iluminar ambas hojas por igual.")
				passed = false
	passed = passed and game.exit_door.is_open
	game.queue_free()
	camera.queue_free()
	for i: int in 15:
		await process_frame
		OS.delay_msec(12)
	quit(0 if passed else 1)


func _capture() -> Image:
	RenderingServer.force_draw(true, 1.0 / 30.0)
	return root.get_texture().get_image()


func _gain(closed: Image, lit: Image, area: Rect2i) -> float:
	var total := 0.0
	for x: int in range(area.position.x, area.end.x):
		for y: int in range(area.position.y, area.end.y):
			total += lit.get_pixel(x, y).get_luminance() - closed.get_pixel(x, y).get_luminance()
	return total / float(area.get_area())
