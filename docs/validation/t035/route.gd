extends Node
## Solo para la exportación de medida. Sin oleadas y con la misma puntería en cada intento.
@onready var game: Game = $Game
@onready var probe: JavaScriptObject = JavaScriptBridge.get_interface("bench")


func _ready() -> void:
	game._pause_timer.stop()
	game.player.weapon._rng.seed = 32
	await get_tree().process_frame
	while game._session.has_method("is_loading") and game._session.call("is_loading") == true:
		await get_tree().process_frame
	probe.call("ready")
	while probe.get("start") != true:
		await get_tree().process_frame
	game._session.finish()
	get_tree().paused = false
	var player := game.player
	var door := game.exit_door
	probe.call("mark", "start")
	if game.candles_lit != 0 or player.weapon.ammo != 24 or door.is_open or door._sound.playing:
		probe.call("fail", "initial")
		return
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
	if not door._sound.playing or player.weapon.ammo != 22:
		probe.call("fail", "audio/ammo")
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
	await get_tree().create_timer(0.4).timeout
	if probe.call("done") == true:
		var key := InputEventAction.new()
		key.action = &"restart"
		key.pressed = true
		get_viewport().push_input(key)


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
