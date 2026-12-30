extends Node
## Se usa el mismo reinicio de la partida y la misma escena tras cada resultado.
@onready var game: Game = $Game
@onready var probe: JavaScriptObject = JavaScriptBridge.get_interface("bench")


func _ready() -> void:
	game._pause_timer.stop()
	game.player.weapon._rng.seed = 32
	await get_tree().process_frame
	while game._session.is_loading():
		await get_tree().process_frame
	var trial: int = get_tree().root.get_meta(&"trial", 0)
	trial += 1
	get_tree().root.set_meta(&"trial", trial)
	probe.call("ready", trial)
	while probe.get("start") != true:
		await get_tree().process_frame
	game._session.finish()
	get_tree().paused = false
	await get_tree().create_timer(0.75).timeout
	if game.candles_lit != 0 or game.player.weapon.ammo != 24 or game.exit_door._sound.playing:
		probe.call("fail", "reset")
		return
	if trial == 5:
		probe.call("complete")
		return
	probe.call("mark", "fire")
	if not game.player.weapon.try_fire():
		probe.call("fail", "fire")
		return
	await get_tree().create_timer(1.6).timeout
	probe.call("mark", "bell")
	for child: Node in game._candles.get_children():
		(child as Candle).ignite()
	if not game.exit_door._sound.playing:
		probe.call("fail", "bell")
		return
	# Alternar entre morir cuando apenas suena la campana y cruzar la puerta.
	var win := trial % 2 == 0
	if win:
		game.player.position = Vector3(0, 0.03, 11.5)
		game.player.rotation.y = PI
		await get_tree().create_timer(2.1).timeout
		Input.action_press("move_forward")
		for tick: int in (2 * Engine.physics_ticks_per_second):
			await get_tree().physics_frame
			if game.end_screen.visible:
				break
		Input.action_release("move_forward")
	else:
		await get_tree().create_timer(0.35).timeout
		game.player.health.apply_damage(game.player.health.current)
	if not game.end_screen.visible or game._goal.won != win or not get_tree().paused:
		probe.call("fail", "result")
		return
	probe.call("mark", "won" if win else "lost")
	await get_tree().create_timer(0.2).timeout
	var key := InputEventAction.new()
	key.action = &"restart"
	key.pressed = true
	probe.call("mark", "restart")
	get_viewport().push_input(key)
