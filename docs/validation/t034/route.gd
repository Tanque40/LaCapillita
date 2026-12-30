extends Node
## T-034. Tres victorias con la ruta de T-035, diez enemigos y reinicio tras perder.
@onready var game: Game = $Game
@onready var probe: JavaScriptObject = JavaScriptBridge.get_interface("bench")


func _enter_tree() -> void:
	var language: String = JavaScriptBridge.get_interface("bench").get("language")
	TranslationServer.set_locale(language)


func _ready() -> void:
	game._pause_timer.stop()
	game.player.weapon._rng.seed = 32
	await get_tree().process_frame
	while game._session.is_loading():
		await get_tree().process_frame
	var trial: int = get_tree().root.get_meta(&"trial", 0)
	trial += 1
	get_tree().root.set_meta(&"trial", trial)
	probe.call("ready", TranslationServer.get_locale())
	if game.player.health.current != 100 or game.candles_lit != 0 or game.player.weapon.ammo != 24:
		probe.call("fail", "reset")
		return
	if game.exit_door.is_open or game.exit_door._sound.playing or game.end_screen.visible:
		probe.call("fail", "door/reset")
		return
	if trial == 5:
		probe.call("complete")
		return
	while probe.get("start") != true:
		await get_tree().process_frame
	game._session.finish()
	get_tree().paused = false
	probe.call("mark", "start")
	if trial <= 3:
		await _escape()
	else:
		await _horde()


func _escape() -> void:
	var player := game.player
	await get_tree().create_timer(0.85).timeout
	var actor := game.zombie_scene.instantiate() as Zombie
	actor.position = Vector3(0, 0.01, 8.7)
	actor.rotation.y = PI
	probe.call("mark", "zombie")
	game._zombies.add_child(actor)
	(actor.get_node("ImpactBurst") as ImpactBurst)._rng.seed = 32
	player.camera.look_at(Vector3(0, 1.38, 8.7))
	await get_tree().create_timer(0.65).timeout
	probe.call("mark", "impact")
	await _act(true)
	await get_tree().create_timer(0.85).timeout
	if actor.health.current >= 20 or actor.health.current <= 0:
		probe.call("fail", "impact")
		return
	actor.queue_free()
	var spots: Array[Vector3] = [
		Vector3(0, 0.02, -10.92), Vector3(6.47, 0.02, -0.95), Vector3(2.6, 3.52, 10.0)
	]
	for i: int in 3:
		var candle := game._candles.get_child(i) as Candle
		probe.call("mark", "view" + str(i))
		player.position = spots[i]
		player.velocity = Vector3.ZERO
		player.camera.look_at(candle.global_position + Vector3.UP * 0.24)
		await get_tree().create_timer(0.75).timeout
		probe.call("mark", "light" + str(i))
		await _act(i == 2)
		await get_tree().create_timer(0.55).timeout
		if not candle.is_lit or game.candles_lit != i + 1:
			probe.call("fail", "candle" + str(i))
			return
	var door := game.exit_door
	if not door._sound.playing or player.weapon.ammo != 22:
		probe.call("fail", "chime/ammo")
		return
	probe.call("mark", "door")
	player.camera.rotation = Vector3.ZERO
	player.rotation.y = PI
	player.position = Vector3(0, 0.03, 9.4)
	await get_tree().create_timer(1.85).timeout
	if not door.is_open:
		probe.call("fail", "opening")
		return
	probe.call("mark", "cross")
	Input.action_press("move_forward")
	await get_tree().create_timer(1.4).timeout
	Input.action_release("move_forward")
	if not game.end_screen.visible or not game._goal.won or not get_tree().paused:
		probe.call("fail", "victory")
		return
	probe.call("mark", "won")
	await _restart()


func _act(shoot: bool) -> void:
	if shoot:
		Input.action_press("shoot")
	else:
		var event := InputEventAction.new()
		event.action = &"interact"
		event.pressed = true
		get_viewport().push_input(event)
	await get_tree().physics_frame
	await get_tree().physics_frame
	if shoot:
		Input.action_release("shoot")


func _horde() -> void:
	# La misma distribución y semilla de T-032. Mantener vivo al jugador seis segundos.
	var health := game.player.health
	health.max_health = 10000
	health.reset()
	await get_tree().create_timer(0.4).timeout
	seed(3201)
	var enemies: Array[Zombie] = []
	for i: int in 10:
		var actor := game.zombie_scene.instantiate() as Zombie
		actor.position = Vector3((i % 2 - 0.5) * 1.25, 0.04, 6.0 - 2.1 * floorf(i / 2.0))
		actor.rotation.y = PI
		actor.target = game.player
		game._zombies.add_child(actor)
		enemies.append(actor)
	for frame: int in 3:
		await RenderingServer.frame_post_draw
	probe.call("mark", "ten")
	var start := Time.get_ticks_usec()
	var times := PackedInt32Array()
	var last := start
	while last - start < 6000000:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		times.append(now - last)
		last = now
	probe.call("mark", "end")
	for actor: Zombie in enemies:
		if not is_instance_valid(actor) or not actor.health.is_alive():
			probe.call("fail", "horde")
			return
	if health.current >= health.max_health or not health.is_alive() or get_tree().paused:
		probe.call("fail", "attacks")
		return
	probe.call("sample", JSON.stringify(Array(times)), health.max_health - health.current)
	# Dejar que el próximo golpe real termine la partida.
	health.apply_damage(health.current - 1)
	for tick: int in 360:
		if game.end_screen.visible:
			break
		await get_tree().physics_frame
	if game._goal.won or health.is_alive() or not get_tree().paused or not game.end_screen.visible:
		probe.call("fail", "defeat")
		return
	probe.call("mark", "lost")
	await _restart()


func _restart() -> void:
	await get_tree().create_timer(0.4).timeout
	var key := InputEventAction.new()
	key.action = &"restart"
	key.pressed = true
	get_viewport().push_input(key)
