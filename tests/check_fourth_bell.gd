## Ejecutar con --headless --fixed-fps 60. Se amplía la vida en esta prueba
## para que las oleadas sigan infligiendo daño mientras se comprueba el reloj.
extends SceneTree

var game: Game
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _expect(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed = true


func _run() -> void:
	if change_scene_to_file("res://scenes/game.tscn") != OK:
		quit(1)
		return
	await scene_changed
	for death: bool in [true, false]:
		game = current_scene as Game
		var fx := game.fourth_bell
		var health := game.player.health
		health.max_health = 5000
		health.reset()
		_expect(not paused and not fx.dust.visible and not fx.bell.playing
				and not fx.strike.playing and fx._sequence == null, "Stale sequence on restart")
		_check_flames(false)
		for seal: WaxSeal in game.altar_seals.get_children():
			seal.shatter()
		var order := [1, 0, 2] if death else [2, 0, 1]
		for index: int in order:
			(game._candles.get_child(index) as Candle).ignite()
		var clock := fx._sequence
		await create_timer(2.1).timeout
		_expect(game.exit_door.is_open and not game._goal.won, "Exit blocked")
		await create_timer(7.7).timeout
		_expect(not fx.bell.playing and not fx.strike.playing, "Premature sound")
		fx.start(game._candles)
		_expect(clock == fx._sequence, "Sequence started twice")
		await create_timer(0.4).timeout
		_expect(fx.bell.playing and not fx.strike.playing, "Fourth bell missing")
		_check_flames(false)
		await create_timer(2.6).timeout
		_check_flames(true)
		_expect(not fx.strike.playing and not fx.dust.visible, "Early strike or dust")
		_expect(game.zombies_alive() > 0 and health.current < health.max_health,
				"Wave or damage stopped")
		print("12.8 s: wave=", game.wave_number, " actors=", game.zombies_alive(), " hp=", health.current)
		if death:
			health.apply_damage(health.current)
			_expect(paused and not fx.bell.playing and not fx.strike.playing
					and not fx.dust.visible and not clock.is_valid(), "Effect survived defeat")
			_check_flames(false)
			var key := InputEventAction.new()
			key.action = &"restart"
			key.pressed = true
			root.push_input(key)
			for tick: int in 60:
				await process_frame
				if current_scene != null and current_scene != game:
					break
			_expect(not is_instance_valid(game), "Old game retained")
			if failed:
				break
			continue
		await create_timer(1.4).timeout
		_expect(fx.strike.playing and not fx.dust.visible, "Missing strike")
		await create_timer(2.6).timeout
		_expect(fx.dust.visible and fx.dust.multimesh.instance_count > 0, "Missing lime")
		_check_flames(false)
		await create_timer(3.0).timeout
		_expect(not fx.dust.visible and game.exit_door.is_open and not clock.is_valid(), "Unexpected end")
		game.player.rotation.y = PI
		Input.action_press("move_forward")
		for tick: int in 240:
			await physics_frame
			if paused:
				break
		Input.action_release("move_forward")
		_expect(game._goal.won and paused and not fx.bell.playing and not fx.strike.playing,
				"Could not escape after the dust")
		print("Delayed victory=", game._goal.won, " wave=", game.wave_number, " hp=", health.current)
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(200)
	quit(1 if failed else 0)


func _check_flames(leaning: bool) -> void:
	for node: Node in game._candles.get_children():
		var candle := node as Candle
		var flame := candle.get_node("Fire/Flame") as MeshInstance3D
		# El renderizador nulo no ofrece el valor por defecto del shader.
		var value: Variant = flame.get_instance_shader_parameter(&"pull")
		if value == null and not leaning:
			continue
		if not value is Vector3:
			_expect(false, "Missing flame parameter")
			continue
		var pull: Vector3 = value
		var direction := game.fourth_bell.crypt.global_position - candle.global_position
		direction.y = 0.0
		_expect(pull.is_equal_approx(direction.normalized() if leaning else Vector3.ZERO),
				"Incorrect flame direction: %s" % candle.name)
