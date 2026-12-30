extends SceneTree
## T-020. La visita aplaza las oleadas. La partida conserva enemigos, vida y munición.
var game: Game
var player: Player
var ticks := 0
var failure := ""
var visit := false
var output := ""
var frame := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	visit = args.has("visit")
	if args.has("record"):
		output = args[args.find("record") + 1]
	seed(2020)
	TranslationServer.set_locale("es")
	game = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Game
	root.add_child(game)
	player = game.player
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if visit:
		game._pause_timer.stop()
	for i: int in 4:
		await physics_frame
	if visit:
		await _tour()
	else:
		await _play()
	print("RESULT ", "OK" if failure.is_empty() else failure, " ticks=", ticks,
			" wave=", game.wave_number, " enemies=", game.zombies_alive(),
			" health=", player.health.current, " ammo=", player.weapon.ammo,
			" lights=", game.candles_lit, " victory=", game._goal.won)
	if not output.is_empty():
		for i: int in 56:
			await _capture()
		print("frames ", frame)
	for node: Node in game.find_children("*", "AudioStreamPlayer", true, false):
		(node as AudioStreamPlayer).stop()
	for i: int in 16:
		OS.delay_msec(12)
		await process_frame
	paused = false
	game.queue_free()
	for i: int in 6:
		await process_frame
	quit(0 if failure.is_empty() else 1)


func _capture() -> void:
	await process_frame
	RenderingServer.force_draw(true, 1.0 / 30.0)
	if root.get_texture().get_image().save_jpg(output.path_join("%04d.jpg" % frame), 0.96) != OK:
		failure = "capture"
	frame += 1


func _tick() -> void:
	ticks += 1
	if not output.is_empty() and ticks % 4 == 0:
		await _capture()
	await physics_frame


func _walk(x: float, z: float, level := 0.0) -> void:
	if not failure.is_empty():
		return
	var goal := Vector2(x, z)
	Input.action_press("move_forward")
	for i: int in 960:
		var delta := goal - Vector2(player.position.x, player.position.z)
		if delta.length() < 0.24 or paused:
			break
		player.rotation.y = atan2(-delta.x, -delta.y)
		player.camera.rotation = Vector3.ZERO
		await _tick()
	Input.action_release("move_forward")
	if game._goal.won:
		return
	for i: int in 16:
		await _tick()
	for i: int in Engine.physics_ticks_per_second:
		if player.is_on_floor():
			break
		await _tick()
	print("walk ", goal, " -> ", player.position)
	if player.position.distance_to(Vector3(x, level, z)) > 0.36 or paused or not player.is_on_floor():
		failure = "blocked at %s" % goal


func _light(index: int) -> void:
	if not failure.is_empty():
		return
	var candle := game._candles.get_child(index) as Candle
	var target := candle.global_position + 0.24 * Vector3.UP
	player.camera.look_at(target)
	for i: int in 12:
		await _tick()
	if index == 2:
		Input.action_press("shoot")
	else:
		for down: bool in [true, false]:
			var key := InputEventKey.new()
			key.physical_keycode = KEY_E
			key.pressed = down
			root.push_input(key)
	for i: int in 12:
		await _tick()
	Input.action_release("shoot")
	print(candle.name, " lit=", candle.is_lit)
	if not candle.is_lit:
		failure = "unlit %s" % candle.name


func _play() -> void:
	await _walk(0, -10.8)
	await _light(0)
	await _light(2)
	await _walk(4.55, -7.75)
	await _walk(4.52, -2.3)
	await _walk(6.46, -0.95)
	await _light(1)
	await _walk(4.36, 1.95)
	await _walk(4.25, 7.94)
	await _walk(3.97, 10.12)
	await _walk(0, 11.4)
	await _walk(0, 15.6)
	if failure.is_empty() and not (game.candles_lit == 3 and game.exit_door.is_open
			and game._goal.won and game.end_screen.visible and paused and game.wave_number > 0):
		failure = "no victory"


func _tour() -> void:
	await _walk(-4.3, 7.65)
	await _walk(-4.46, 2.65)
	await _walk(-9.68, 2.65)
	await _walk(-9.68, -0.84)
	await _walk(-4.62, -0.84)
	await _walk(-4.57, -4.45)
	await _walk(-7.83, -4.77)
	await _walk(-7.83, -8.77)
	await _walk(3.89, -8.77)
	await _walk(4.48, -4.22)
	await _walk(9.64, -4.04)
	await _walk(9.64, 2.16)
	await _walk(4.4, 2.06)
	await _walk(4.35, 6.53)
	await _walk(-4.52, 6.57)
	await _walk(-7.45, 5.9)
	await _walk(-7.45, 13.32, 3.5)
	await _walk(-9.59, 13.32, 3.5)
	await _walk(-9.59, 5.9, 5.25)
	await _walk(-7.45, 5.9, 5.25)
	await _walk(-7.45, 13.24, 7)
	await _walk(-4.58, 13.24, 3.5)
