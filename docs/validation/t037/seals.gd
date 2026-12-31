extends "res://docs/validation/t023/play.gd"
## Toma de detalle a 30 FPS. Se aplaza la primera oleada para mostrar el retablo.
## Todos los disparos y el encendido pasan por las entradas del jugador.


func _run() -> void:
	root.size = Vector2i(1280, 720)
	TranslationServer.set_locale("es")
	var args := OS.get_cmdline_user_args()
	if args.has("record"):
		output = args[args.find("record") + 1]
	game = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Game
	root.add_child(game)
	game._pause_timer.stop()
	player = game.player
	player.position = Vector3(0, 0.02, -6.25)
	player.camera.rotation.x = 0.135
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var left := game.altar_seals.get_node("Left") as WaxSeal
	var right := game.altar_seals.get_node("Right") as WaxSeal
	await _hold(26)
	Input.action_press("move_forward")
	await _hold(20)
	Input.action_release("move_forward")
	await _hold(33)
	await _approach(left, "move_left", 12)
	await _break_seal(left)
	await _pan(0.0, 0.16, 20)
	await _approach(right, "move_right", 24)
	# El segundo impacto se ve de cerca, sin modificar el campo de visión.
	Input.action_press("move_forward")
	await _hold(10)
	Input.action_release("move_forward")
	await _hold(5)
	var delta := right.global_position - player.camera.global_position
	await _pan(atan2(-delta.x, -delta.z), atan2(delta.y, Vector2(delta.x, delta.z).length()), 9)
	await _hold(22)
	await _break_seal(right)
	Input.action_press("move_back")
	await _pan(player.rotation.y, 0.11, 10)
	Input.action_release("move_back")
	await _hold(5)
	Input.action_press("move_left")
	await _pan(0.0, -0.08, 12)
	Input.action_release("move_left")
	await _hold(16)
	await _move(0.0, -10.75)
	await _light(0)
	await _hold(52)
	print("END frame=", frame, " shots=", 24 - player.weapon.ammo, " candles=", game.candles_lit)
	if game.candles_lit != 1 or player.weapon.ammo != 22:
		failed = true
	for node: Node in game.find_children("*", "AudioStreamPlayer", true, false):
		(node as AudioStreamPlayer).stop()
	for i: int in 15:
		OS.delay_msec(12)
		await process_frame
	game.queue_free()
	for i: int in 8:
		await process_frame
	quit(1 if failed else 0)


func _hold(frames: int) -> void:
	for i: int in frames:
		await _tick()


func _pan(yaw: float, pitch: float, frames: int) -> void:
	var from := Vector2(player.rotation.y, player.camera.rotation.x)
	for i: int in frames:
		var t := smoothstep(0, 1, (i + 1.0) / frames)
		var current := Vector2(player.rotation.y, player.camera.rotation.x)
		player.look_by(current - from.lerp(Vector2(yaw, pitch), t))
		await _tick()


func _approach(seal: WaxSeal, action: StringName, frames: int) -> void:
	Input.action_press(action)
	await _hold(frames)
	Input.action_release(action)
	await _hold(5)
	var delta := seal.global_position - player.camera.global_position
	await _pan(atan2(-delta.x, -delta.z), atan2(delta.y, Vector2(delta.x, delta.z).length()), 19)
	await _hold(23)


func _break_seal(seal: WaxSeal) -> void:
	Input.action_press("shoot")
	await _hold(3)
	Input.action_release("shoot")
	print("SEAL ", seal.name, " broken=", seal.is_broken, " frame=", frame, " pos=", player.position)
	if not seal.is_broken:
		failed = true
	await _hold(41)
