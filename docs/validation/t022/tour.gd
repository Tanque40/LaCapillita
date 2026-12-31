extends "res://docs/validation/t020/walk.gd"
## --write-movie mezcla el audio real de la partida. Primero se prepara una
## emboscada en el coro. Después de R, la ruta usa las oleadas normales.


var out_dir := ""


func _run() -> void:
	if not OS.get_cmdline_user_args().is_empty():
		out_dir = OS.get_cmdline_user_args()[0]
		root.size = Vector2i(1280, 720)
		process_frame.connect(_render)
	TranslationServer.set_locale("es")
	seed(22)
	if change_scene_to_file("res://scenes/game.tscn") != OK:
		quit(1)
		return
	await scene_changed
	game = current_scene as Game
	player = game.player
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	game._pause_timer.stop()
	game.ambience._rng.seed = 21
	player.position = Vector3(-3.2, 3.53, 12.85)
	player.camera.rotation.x = -0.14
	player.reset_physics_interpolation()
	await _wait_frames(65)
	Input.action_press("move_forward")
	await _wait_frames(17)
	Input.action_release("move_forward")
	await _wait_frames(18)
	game._start_next_wave()
	game._spawn_timer.stop()
	var actor := game._zombies.get_child(0) as Zombie
	actor.position = Vector3(4.2, 3.55, 10.35)
	actor.reset_physics_interpolation()
	await _turn(actor.position + Vector3.UP * 1.42, 42)
	for i: int in 240:
		if paused:
			break
		await process_frame
	if not paused or game._goal.won:
		push_error("Missing defeat")
		quit(1)
		return
	print("DEFEAT ", Engine.get_process_frames())
	await _wait_frames(100)
	var key := InputEventAction.new()
	key.action = &"restart"
	key.pressed = true
	root.push_input(key)
	await scene_changed
	game = current_scene as Game
	player = game.player
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	game.ambience._rng.seed = 22
	game._rng.seed = 5
	player.weapon._rng.seed = 22
	print("RESTART ", Engine.get_process_frames())
	await _wait_frames(4)
	await _play()
	print("END ", Engine.get_process_frames(), " ", failure, " won=", game._goal.won,
			" hp=", player.health.current, " lights=", game.candles_lit)
	await _wait_frames(120)
	if process_frame.is_connected(_render):
		process_frame.disconnect(_render)
	game.queue_free()
	await _wait_frames(6)
	OS.delay_msec(170)
	await process_frame
	quit(0 if failure.is_empty() else 1)


func _render() -> void:
	RenderingServer.force_draw(true, 1.0 / 30.0)
	if root.get_texture().get_image().save_jpg(out_dir.path_join("%04d.jpg" % frame), 0.96) != OK:
		failure = "capture"
	frame += 1


func _wait_frames(count: int) -> void:
	for i: int in count:
		await process_frame


func _turn(to: Vector3, frames: int) -> void:
	var origin := player.rotation.y
	var tilt := player.camera.rotation.x
	var aim := to - player.camera.global_position
	var yaw := atan2(-aim.x, -aim.z)
	var pitch := asin(aim.normalized().y)
	for i: int in frames:
		var weight := smoothstep(0.0, float(frames), float(i + 1))
		player.rotation.y = lerp_angle(origin, yaw, weight)
		player.camera.rotation.x = lerpf(tilt, pitch, weight)
		await process_frame


func _walk(x: float, z: float, level := 0.0) -> void:
	if paused or not failure.is_empty():
		return
	await _turn(Vector3(x, player.camera.global_position.y, z), 5)
	await super._walk(x, z, level)


func _light(index: int) -> void:
	if paused or not failure.is_empty():
		return
	var candle := game._candles.get_child(index) as Candle
	await _turn(candle.global_position + Vector3.UP * 0.24, 12 if index == 2 else 6)
	print("CANDLE ", index, " ", Engine.get_process_frames())
	await super._light(index)
	await _wait_frames(5)
