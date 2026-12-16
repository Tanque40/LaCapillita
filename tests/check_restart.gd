## Integración de T-011. Ejecutar con --headless --fixed-fps 60 --script
## res://tests/check_restart.gd para probar cinco reemplazos de la escena real.
extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if change_scene_to_file("res://scenes/game.tscn") != OK:
		quit(1)
		return
	await scene_changed
	await process_frame
	var orphans: int = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	for attempt: int in 5:
		var game: Game = current_scene as Game
		var previous: WeakRef = weakref(game)
		var spawn: Vector3 = game.player.position
		await create_timer(game.waves.first_wave_delay_seconds + 0.2).timeout
		if game.wave_number != 1 or game.zombies_alive() == 0:
			push_error("First wave did not start")
			quit(1)
			return
		var zombie: Zombie = game.get_node("Zombies").get_child(0) as Zombie
		var previous_zombie: WeakRef = weakref(zombie)
		game.player.position += Vector3.RIGHT
		game.player.look_by(Vector2(0.4, 0.2))
		(game.get_node("Candles/Altar") as Candle).ignite()
		game.player.weapon.ammo = 0
		game.player.health.apply_damage(game.player.health.current)
		var frozen: Vector3 = zombie.position
		await create_timer(0.25).timeout
		if not paused or not game.defeat_screen.visible or zombie.position != frozen:
			push_error("The game did not freeze on defeat")
			quit(1)
			return

		for down: bool in [true, false]:
			var key := InputEventKey.new()
			key.physical_keycode = KEY_R
			key.pressed = down
			root.push_input(key)
		# Acotar la espera para que una entrada rota produzca un fallo.
		for frame: int in 30:
			await process_frame
			if current_scene != null and previous.get_ref() == null:
				break
		await process_frame
		var fresh: Game = current_scene as Game
		if not _is_new_game(fresh, spawn) or previous.get_ref() != null or previous_zombie.get_ref() != null:
			push_error("Incomplete restart on attempt %d" % [attempt + 1])
			quit(1)
			return
		if int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)) != orphans:
			push_error("Orphan count changed on restart %d" % [attempt + 1])
			quit(1)
			return
		print("Restart %d/5 passed" % [attempt + 1])
	quit()


func _is_new_game(game: Game, spawn: Vector3) -> bool:
	if game == null or paused or not game.hud.visible or game.defeat_screen.visible:
		return false
	if game.wave_number != 0 or game.zombies_alive() != 0 or game.zombies_left_to_spawn() != 0:
		return false
	if game.candles_lit != 0:
		return false
	for child: Node in game.get_node("Candles").get_children():
		if (child as Candle).is_lit:
			return false
	var player: Player = game.player
	return (
		player.health.current == player.health.max_health
		and player.weapon.ammo == player.weapon.stats.magazine_size
		and player.camera.rotation.is_zero_approx()
		and player.rotation.is_zero_approx()
		and player.position.distance_to(spawn) < 0.15
	)
