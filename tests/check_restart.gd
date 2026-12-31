## Integración de T-011 y T-013. Ejecutar con --headless --fixed-fps 60 --script
## res://tests/check_restart.gd para probar cinco derrotas y cinco victorias.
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
	for attempt: int in 10:
		var win: bool = attempt >= 5
		var locale := "es" if attempt % 4 < 2 else "en"
		TranslationServer.set_locale(locale)
		var game: Game = current_scene as Game
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		var old_mix: WeakRef = weakref(game.ambience)
		var previous: WeakRef = weakref(game)
		var spawn: Vector3 = game.player.position
		# En las derrotas, esperar junto a la tumba antes de perder la vida.
		if not win:
			game.player.position = Vector3(5.97, 0.01, -0.8)
		await create_timer(game.waves.first_wave_delay_seconds + 0.2).timeout
		if game.wave_number != 1 or game.zombies_alive() == 0:
			push_error("First wave did not start")
			quit(1)
			return
		var zombie: Zombie = game.get_node("Zombies").get_child(0) as Zombie
		var previous_zombie: WeakRef = weakref(zombie)
		game.player.weapon.ammo = 0
		# El primer reinicio interrumpe el ritual tras romper un solo sello.
		for seal: WaxSeal in game.altar_seals.get_children():
			seal.shatter()
			if attempt == 0:
				break
		if win:
			for child: Node in game.get_node("Candles").get_children():
				(child as Candle).ignite()
			await create_timer(game.exit_door.opening_seconds + 0.1).timeout
			if paused or not game.exit_door.is_open:
				push_error("Opening the door must not end the game")
				quit(1)
				return
			game.player.rotation.y = PI
			Input.action_press("move_forward")
			for tick: int in Engine.physics_ticks_per_second:
				await physics_frame
				if paused:
					break
			Input.action_release("move_forward")
			var title := game.end_screen.get_node("%Title") as Label
			var expected := "Escapaste" if locale == "es" else "You escaped"
			if title.text != "UI_VICTORY" or title.tr(title.text) != expected:
				push_error("Expected %s, got %s at %s, victory=%s" % [
						expected, title.tr(title.text), game.player.position, game._goal.won])
				quit(1)
				return
		else:
			if not game.crypt_knocks.sound.playing:
				push_error("Missing crypt audio before defeat")
				quit(1)
				return
			game.player.look_by(Vector2(0.4, 0.2))
			# Derrotas a 0/3, 1/3, 2/3, durante la apertura y con la puerta abierta.
			for index: int in mini(attempt, 3):
				(game.get_node("Candles").get_child(index) as Candle).ignite()
			if attempt == 4:
				await create_timer(game.exit_door.opening_seconds + 0.1).timeout
				if not game.exit_door.is_open:
					push_error("Expected an open door before defeat")
					quit(1)
					return
			game.player.health.apply_damage(game.player.health.current)
		var frozen: Vector3 = zombie.position
		# Interrumpir también las dos respuestas aisladas y el repique desde ambos controles.
		var wait_time := 0.25
		if win:
			var moments: Array[float] = [0.25, 1.6, 3.4, 5.2, 5.7]
			wait_time = moments[attempt - 5]
		await create_timer(wait_time).timeout
		if not paused or not game.end_screen.visible or zombie.position != frozen:
			push_error("The game did not freeze at the end")
			quit(1)
			return

		if not game.crypt_knocks.silenced or game.crypt_knocks.sound.playing:
			push_error("Crypt audible after the game ended")
			quit(1)
			return
		var mix := game.ambience
		var cue: AudioStream = ChapelAudio.VICTORY if win else ChapelAudio.DEFEAT
		if mix.wind.playing or mix.voice.playing or mix.timber.playing or mix.bell.playing \
				or mix.step.playing or not mix.result.playing or mix.result.stream != cue:
			push_error("Incorrect end-of-game audio")
			quit(1)
			return

		var button: bool = attempt % 2 == 0
		print("Result ", locale, " t=", wait_time, " audio=", mix.result.get_playback_position())
		if button:
			var retry := game.end_screen.get_node("%Retry") as Button
			var motion := InputEventMouseMotion.new()
			motion.position = retry.get_global_rect().get_center()
			root.push_input(motion, true)
			for down: bool in [true, false]:
				var click := InputEventMouseButton.new()
				click.button_index = MOUSE_BUTTON_LEFT
				click.position = motion.position
				click.pressed = down
				root.push_input(click, true)
		else:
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
		if old_mix.get_ref() != null or not fresh.ambience.wind.playing or fresh.ambience.result.playing:
			push_error("Audio from two sessions on restart %d" % [attempt + 1])
			quit(1)
			return
		if int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)) != orphans:
			push_error("Orphan count changed on restart %d" % [attempt + 1])
			quit(1)
			return
		print("Restart %d/10 passed, win=%s, button=%s" % [attempt + 1, win, button])
	current_scene.queue_free()
	await process_frame
	# Con --fixed-fps avanza el juego más rápido que el mezclador de audio.
	# Dejar que procese la última orden de parada antes de salir.
	var deadline_ms: int = Time.get_ticks_msec() + 150
	while Time.get_ticks_msec() < deadline_ms:
		await process_frame
	quit()


func _is_new_game(game: Game, spawn: Vector3) -> bool:
	if game == null or paused or not game.hud.visible or game.end_screen.visible:
		return false
	if game.wave_number != 0 or game.zombies_alive() != 0 or game.zombies_left_to_spawn() != 0:
		return false
	if game.crypt_knocks.silenced or game.crypt_knocks.sound.playing or not game.crypt_knocks.wait_timer.is_stopped():
		return false
	for seal: WaxSeal in game.altar_seals.get_children():
		if seal.is_broken or seal.collision_layer == 0:
			return false
	if not (game.get_node("Candles/Altar") as Candle).is_protected:
		return false
	if game._goal.finished or game._goal.can_ring() or game._goal.can_open():
		return false
	if game.candles_lit != 0 or game.exit_door.is_open:
		return false
	if (game.exit_door.get_node("Barrier/CollisionShape3D") as CollisionShape3D).disabled:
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
