extends SceneTree
## T-023. Ejecutar a 30 FPS fijos. Solo se envían entradas, sin alterar la vida,
## los enemigos ni el objetivo. El modo de resistencia se queda junto al umbral.
var game: Game
var player: Player
var frame := 0
var shots := 0
var start := 0
var spawned := 0
var visible := 0
var dead := 0
var dry := 0
var cleared := 0
var closest := INF
var output := ""
var mode := ""
var script_seed := 23
var shot_range := 7.4
var failed := false
var heard := false
var dust := false
var last_shot := -60
var advance_after := 1


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	mode = args[0]
	script_seed = args[1].to_int()
	if args.has("record"):
		output = args[args.find("record") + 1]
	if args.has("range"):
		shot_range = args[args.find("range") + 1].to_float()
	root.size = Vector2i(1280, 720)
	TranslationServer.set_locale("es")
	seed(script_seed)
	game = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Game
	root.add_child(game)
	player = game.player
	game._rng.seed = script_seed
	game.ambience._rng.seed = script_seed
	player.weapon._rng.seed = script_seed
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	game._zombies.child_entered_tree.connect(_spawn)
	game.wave_started.connect(_start)
	game.wave_cleared.connect(_clear, CONNECT_DEFERRED)
	player.weapon.fired.connect(_shot)
	if args.has("from"):
		game.wave_number = args[args.find("from") + 1].to_int() - 1
	if mode == "play":
		advance_after = args[2].to_int()
		await _play()
	else:
		var goal := args[2].to_int()
		for i: int in 10800:
			if paused or cleared >= goal or dry >= 300:
				break
			if mode == "hold":
				_fight()
			await _tick()
	Input.action_release("shoot")
	Input.action_release("move_forward")
	print("END ", mode, " seed=", script_seed, " t=", frame / 30.0, " wave=", game.wave_number,
			" cleared=", cleared, " shots=", shots, " kills=", dead, " hp=", player.health.current,
			" ammo=", player.weapon.ammo, " dry=", dry, " visible=", visible, "/", spawned,
			" closest=", snappedf(closest, 0.01), " lights=", game.candles_lit, " win=", game._goal.won, " bell=", heard, " dust=", dust)
	if mode == "play":
		if not game._goal.won or not game.end_screen.visible:
			failed = true
		elif not output.is_empty():
			for i: int in 363:
				await _tick()
	print("FRAMES ", frame)
	game.queue_free()
	paused = false
	for i: int in 15:
		await process_frame
		OS.delay_msec(10)
	quit(1 if failed else 0)


func _shot(_hits: int) -> void:
	last_shot = frame
	shots += 1


func _spawn(node: Node) -> void:
	var actor := node as Zombie
	spawned += 1
	if game.is_visible_to_player(actor.global_position):
		visible += 1
	closest = minf(closest, player.global_position.distance_to(actor.global_position))
	actor.died.connect(_kill)


func _kill() -> void:
	dead += 1


func _start(wave: int) -> void:
	start = frame
	print("WAVE ", wave, " t=", frame / 30.0, " hp=", player.health.current, " ammo=", player.weapon.ammo)


func _clear(wave: int) -> void:
	cleared = wave
	print("CLEAR ", wave, " duration=", (frame-start) / 30.0, " hp=", player.health.current,
			" ammo=", player.weapon.ammo, " shots=", shots, " kills=", dead)


func _tick() -> void:
	await process_frame
	if not output.is_empty():
		RenderingServer.force_draw(true, 1.0 / 30.0)
		if root.get_texture().get_image().save_jpg(output.path_join("%05d.jpg" % frame), 0.94) != OK:
			failed = true
	frame += 1
	heard = heard or game.fourth_bell.bell.playing
	dust = dust or game.fourth_bell.dust.visible
	dry = dry + 1 if player.weapon.ammo == 0 else 0


func _aim(point: Vector3, speed := 0.12) -> bool:
	var delta := point - player.camera.global_position
	var yaw := atan2(-delta.x, -delta.z)
	var pitch := atan2(delta.y, Vector2(delta.x, delta.z).length())
	var dx := angle_difference(player.rotation.y, yaw)
	var dy := pitch - player.camera.rotation.x
	player.look_by(Vector2(-clampf(dx * 0.36, -speed, speed), -clampf(dy * 0.4, -speed, speed)))
	return absf(dx) < 0.017 and absf(dy) < 0.017


func _fight() -> bool:
	Input.action_release("shoot")
	var target: Zombie
	var distance := 16.0
	for child: Node in game._zombies.get_children():
		var actor := child as Zombie
		if not actor.health.is_alive():
			continue
		var d := player.position.distance_to(actor.position)
		if d >= distance:
			continue
		var ray := PhysicsRayQueryParameters3D.create(player.camera.global_position,
				actor.position + Vector3.UP * 1.05, Game.WORLD_MASK)
		if player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			target = actor
			distance = d
	if target == null:
		return false
	if _aim(target.position + Vector3.UP * 1.05) and distance < shot_range and player.weapon.can_fire():
		Input.action_press("shoot")
	return true


func _defend(goal: int) -> void:
	for i: int in 3600:
		if paused or failed or cleared >= goal:
			break
		if not _fight() and frame - last_shot > 18:
			_aim(Vector3(0, 1.55, 0), 0.044)
		await _tick()
	Input.action_release("shoot")


func _move(x: float, z: float) -> void:
	var goal := Vector2(x, z)
	for i: int in 180:
		if paused or failed:
			break
		var diff := goal - Vector2(player.position.x, player.position.z)
		if diff.length() < 0.28:
			break
		var aligned := _aim(Vector3(x, 1.58, z), 0.106)
		if aligned or absf(angle_difference(player.rotation.y, atan2(-diff.x, -diff.y))) < 0.18:
			Input.action_press("move_forward")
		await _tick()
	Input.action_release("move_forward")
	if paused or failed:
		return
	print("MOVE ", goal, " pos=", player.position, " frame=", frame)
	if player.position.distance_to(Vector3(x, 0, z)) > 0.46:
		failed = true
	for i: int in 6:
		await _tick()


func _light(index: int) -> void:
	if paused or failed:
		return
	var candle := game._candles.get_child(index) as Candle
	for i: int in 75:
		if _aim(candle.global_position + 0.24 * Vector3.UP, 0.095):
			break
		await _tick()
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
	for i: int in 16:
		await _tick()
	Input.action_release("shoot")
	print("CANDLE ", candle.name, " lit=", candle.is_lit, " frame=", frame)
	if not candle.is_lit:
		failed = true


func _play() -> void:
	await _defend(advance_after)
	await _move(0.0, -10.8)
	await _light(0)
	await _light(2)
	await _defend(advance_after + 1)
	await _move(4.55, -7.75)
	await _move(4.52, -2.3)
	await _move(6.46, -0.95)
	await _light(1)
	await _move(4.36, 1.95)
	await _move(4.25, 7.94)
	await _move(3.97, 10.12)
	await _move(0, 11.4)
	if OS.get_cmdline_user_args().has("wait"):
		for i: int in 600:
			if paused or failed or (dust and not game.fourth_bell.dust.visible):
				break
			_fight()
			await _tick()
		Input.action_release("shoot")
		if not heard or not dust:
			failed = true
	await _move(0, 15.6)
