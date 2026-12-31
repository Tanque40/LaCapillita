## Cubre las oleadas. Primero el cálculo por oleada, que es lógica pura y se
## prueba sin instanciar ninguna escena. Después la partida montada con números
## rápidos: que respete el tope de vivos, que la siguiente oleada espere al
## último zombi y a la pausa, y que nadie aparezca a la vista del jugador.
extends GdUnitTestSuite

const WAVES: WaveConfig = preload("res://resources/waves.tres")
const GAME_SCENE: PackedScene = preload("res://scenes/game.tscn")


func _config(base: int, extra: int, max_alive: int, pause: float) -> WaveConfig:
	var config := WaveConfig.new()
	config.base_zombies = base
	config.extra_zombies_per_wave = extra
	config.max_alive = max_alive
	config.spawn_interval_seconds = 0.1
	config.first_wave_delay_seconds = 0.1
	config.pause_seconds = pause
	config.min_spawn_distance = WAVES.min_spawn_distance
	return config


# --- cálculo por oleada, sin escenas ----------------------------------------

func test_wave_one_brings_the_base_count() -> void:
	assert_int(_config(4, 2, 10, 1.0).zombie_count(1)).is_equal(4)


func test_each_wave_adds_the_extra() -> void:
	var config: WaveConfig = _config(4, 2, 10, 1.0)
	assert_int(config.zombie_count(2)).is_equal(6)
	assert_int(config.zombie_count(5)).is_equal(12)


func test_the_same_wave_always_brings_the_same_count() -> void:
	var config: WaveConfig = _config(3, 5, 10, 1.0)
	for i: int in 10:
		assert_int(config.zombie_count(7)).is_equal(33)


func test_there_is_no_wave_zero() -> void:
	assert_int(_config(4, 2, 10, 1.0).zombie_count(0)).is_equal(0)


func test_waves_tres_escalates() -> void:
	for wave: int in range(1, 10):
		assert_int(WAVES.zombie_count(wave + 1)).is_greater(WAVES.zombie_count(wave))


# --- la partida montada ------------------------------------------------------

func _spawn_game(config: WaveConfig) -> Game:
	var game: Game = auto_free(GAME_SCENE.instantiate())
	game.waves = config
	add_child(game)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	return game


func _wait(seconds: float) -> void:
	for i: int in int(seconds * Engine.physics_ticks_per_second):
		await get_tree().physics_frame


func _living_zombies(game: Game) -> Array[Zombie]:
	var living: Array[Zombie] = []
	for child: Node in game.get_node("Zombies").get_children():
		var zombie: Zombie = child as Zombie
		if zombie != null and zombie.health.is_alive() and not zombie.is_queued_for_deletion():
			living.append(zombie)
	return living


func _kill(zombie: Zombie) -> void:
	zombie.health.apply_damage(zombie.health.current)


func test_the_first_wave_spawns_its_count() -> void:
	var game: Game = _spawn_game(_config(3, 2, 10, 1.0))
	assert_int(game.wave_number).is_equal(0)
	await _wait(1.0)
	assert_int(game.wave_number).is_equal(1)
	assert_int(game.zombies_alive()).is_equal(3)
	assert_int(_living_zombies(game).size()).is_equal(3)
	assert_int(game.zombies_left_to_spawn()).is_equal(0)


func test_never_more_than_max_alive_at_once() -> void:
	var game: Game = _spawn_game(_config(6, 0, 2, 1.0))
	await _wait(1.0)
	assert_int(game.zombies_alive()).is_equal(2)
	assert_int(game.zombies_left_to_spawn()).is_equal(4)
	_kill(_living_zombies(game)[0])
	await _wait(0.5)
	assert_int(game.zombies_alive()).is_equal(2)
	assert_int(game.zombies_left_to_spawn()).is_equal(3)


func test_the_next_wave_waits_for_the_last_zombie_and_the_pause() -> void:
	var pause: float = 1.0
	var game: Game = _spawn_game(_config(2, 3, 10, pause))
	var cleared: Array[int] = []
	game.wave_cleared.connect(func(wave: int) -> void: cleared.append(wave))
	await _wait(0.5)
	var horde: Array[Zombie] = _living_zombies(game)
	assert_int(horde.size()).is_equal(2)

	_kill(horde[0])
	await _wait(pause * 1.5)
	assert_int(game.wave_number).override_failure_message(
		"Empezó otra oleada con un zombi vivo"
	).is_equal(1)
	assert_array(cleared).is_empty()

	_kill(horde[1])
	assert_int(game.zombies_alive()).is_equal(0)
	assert_str(horde[1]._motion.current_animation).is_equal("Death")
	horde[1].health.apply_damage(1)
	assert_int(game.zombies_alive()).is_equal(0)
	assert_array(cleared).is_equal([1])
	await _wait(pause * 0.5)
	assert_int(game.wave_number).override_failure_message(
		"La oleada 2 no respetó la pausa"
	).is_equal(1)
	await _wait(pause * 0.5 + 0.5)
	assert_int(game.wave_number).is_equal(2)
	assert_int(game.zombies_alive() + game.zombies_left_to_spawn()).is_equal(5)


func test_only_clearing_the_wave_restores_health_before_the_break() -> void:
	var game := _spawn_game(_config(3, 0, 2, 0.5))
	var health := game.player.health
	var label := game.hud.get_node("HealthLabel") as Label
	health.apply_damage(75)
	await _wait(0.35)
	assert_int(health.current).is_equal(25)
	var changes: Array[int] = []
	health.health_changed.connect(func(hp: int, _max: int) -> void: changes.append(hp))
	var at_clear: Array[int] = []
	game.wave_cleared.connect(func(_wave: int) -> void: at_clear.append(health.current))
	var first := _living_zombies(game)
	assert_int(first.size()).is_equal(2)
	_kill(first[0])
	assert_int(health.current).is_equal(25)
	_kill(first[1])
	assert_int(game.zombies_left_to_spawn()).is_equal(1)
	assert_array(changes).is_empty()
	await _wait(0.2)
	_kill(_living_zombies(game)[0])
	assert_array(at_clear).is_equal([health.max_health])
	assert_str(label.text).is_equal(tr("HUD_HEALTH") % [health.max_health])
	assert_int(game.wave_number).is_equal(1)
	await _wait(0.65)
	assert_int(game.wave_number).is_equal(2)
	assert_array(changes).is_equal([health.max_health])


func test_a_late_kill_cannot_revive_the_player_after_defeat() -> void:
	var game := _spawn_game(_config(1, 0, 1, 0.0))
	await _wait(0.3)
	var last := _living_zombies(game)[0]
	game.player.health.apply_damage(game.player.health.current)
	_kill(last)
	assert_int(game.player.health.current).is_equal(0)
	assert_bool(game.player.health.is_alive()).is_false()
	assert_int(game.wave_number).is_equal(1)
	assert_bool(game.end_screen.visible).is_true()
	get_tree().paused = false


func test_every_spawn_point_is_inside_and_reachable() -> void:
	var game: Game = _spawn_game(_config(1, 0, 1, 1.0))
	await _wait(0.05)
	var map: RID = game.player.get_world_3d().navigation_map
	for child: Node in game.get_node("SpawnPoints").get_children():
		var marker: Marker3D = child
		var path: PackedVector3Array = NavigationServer3D.map_get_path(
			map, marker.global_position, game.player.global_position, true
		)
		assert_bool(path.is_empty()).override_failure_message(
			"Sin ruta desde %s hasta el jugador" % marker.name
		).is_false()
		if path.is_empty():
			continue
		var gap: float = path[path.size() - 1].distance_to(game.player.global_position)
		assert_float(gap).override_failure_message(
			"Desde %s la ruta no llega al jugador (queda a %.2f m): ¿está fuera de la capilla?" % [marker.name, gap]
		).is_less(1.0)


func test_from_the_player_spawn_nobody_appears_in_sight() -> void:
	var game: Game = _spawn_game(_config(1, 0, 1, 1.0))
	await _wait(0.05)
	var hidden: int = 0
	for child: Node in game.get_node("SpawnPoints").get_children():
		if not game.is_visible_to_player((child as Marker3D).global_position):
			hidden += 1
	assert_int(hidden).override_failure_message(
		"Desde el spawn del jugador no hay ningún punto oculto"
	).is_greater(0)
	for i: int in 50:
		var picked: Marker3D = game.pick_spawn_point()
		assert_bool(game.is_visible_to_player(picked.global_position)).override_failure_message(
			"Eligió %s, que está a la vista" % picked.name
		).is_false()


## Se mira de frente a la base de la torre desde cerca: está a la vista, así
## que no puede salir de ahí aunque sea el punto más cercano.
func test_a_point_in_plain_sight_is_never_picked() -> void:
	var game: Game = _spawn_game(_config(1, 0, 1, 1.0))
	var tower: Marker3D = game.get_node("SpawnPoints/TowerBase")
	game.player.global_position = tower.global_position + Vector3(0.0, 0.0, -5.0)
	game.player.rotation = Vector3(0.0, PI, 0.0)
	await _wait(0.05)
	assert_bool(game.is_visible_to_player(tower.global_position)).override_failure_message(
		"La prueba no sirve: la base de la torre no está a la vista"
	).is_true()
	for i: int in 100:
		assert_object(game.pick_spawn_point()).is_not_same(tower)


## Delante de la cámara pero detrás del muro del altar: está en el campo de
## visión, pero no se ve.
func test_a_wall_hides_a_point() -> void:
	var game: Game = _spawn_game(_config(1, 0, 1, 1.0))
	await _wait(0.05)
	var behind_the_wall: Vector3 = Vector3(0.0, 0.1, -18.0)
	assert_bool(game.player.camera.is_position_in_frustum(behind_the_wall + Vector3.UP)).override_failure_message(
		"La prueba no sirve: el punto no está en el campo de visión"
	).is_true()
	assert_bool(game.is_visible_to_player(behind_the_wall)).is_false()


## No hay recarga: sin esto, a los pocos zombis el clic ya no hace nada y la
## oleada no se puede terminar.
func test_each_wave_refills_the_shotgun() -> void:
	var game: Game = _spawn_game(_config(1, 0, 10, 0.2))
	await _wait(0.3)
	assert_int(game.wave_number).is_equal(1)
	var weapon: Weapon = game.player.weapon
	weapon.ammo = 0
	_kill(_living_zombies(game)[0])
	await _wait(0.5)
	assert_int(game.wave_number).is_equal(2)
	assert_int(weapon.ammo).is_equal(weapon.stats.magazine_size)


## De punta a punta en la partida real, sin montar nada a mano: el jugador le
## dispara a un zombi de la oleada y lo mata. Antes del arreglo de node_paths
## en player.tscn, ningún perdigón impactaba nada.
func test_the_player_can_shoot_a_zombie_dead() -> void:
	var game: Game = _spawn_game(_config(1, 0, 1, 5.0))
	var cleared: Array[int] = []
	game.wave_cleared.connect(func(wave: int) -> void: cleared.append(wave))
	await _wait(0.3)
	var zombie: Zombie = _living_zombies(game)[0]
	zombie.set_physics_process(false)
	zombie.global_position = game.player.global_position + Vector3(0.0, 0.0, -3.0)
	game.player.camera.look_at(zombie.global_position + Vector3.UP, Vector3.UP)
	await _wait(0.05)

	assert_bool(game.player.weapon.try_fire()).is_true()
	assert_int(zombie.health.current).is_less(zombie.health.max_health)
	assert_bool(zombie._reaction.active).is_true()
	await _wait(1.0 / game.player.weapon.stats.shots_per_second + 0.1)
	assert_bool(game.player.weapon.try_fire()).is_true()
	assert_array(cleared).is_equal([1])


func test_late_waves_budget_for_misses_and_keep_the_hud_in_sync() -> void:
	var game: Game = _spawn_game(WAVES)
	game._pause_timer.stop()
	var weapon := game.player.weapon
	var base := weapon.stats.magazine_size
	var enemy: EnemyStats = preload("res://resources/zombie.tres")
	var needed := ceili(float(enemy.max_health) / (weapon.stats.pellets * weapon.stats.damage))
	var label := game.hud.get_node("AmmoLabel") as Label
	for wave: int in [1, 3, 5, 6, 10, 50]:
		game.wave_number = wave - 1
		game._start_next_wave()
		var budget := weapon.ammo
		assert_int(budget).is_equal(maxi(base, WAVES.zombie_count(wave) * WAVES.shells_per_zombie))
		assert_int(budget).is_greater_equal(WAVES.zombie_count(wave) * (needed + 1))
		assert_bool(weapon.try_fire()).is_true()
		assert_str(label.text).is_equal(tr("HUD_AMMO") % [budget - 1, budget])
		assert_int(weapon.stats.magazine_size).is_equal(base)
	weapon.refill()
	assert_int(weapon.ammo).is_equal(base)


func test_wave_spacing_ramps_up_without_crossing_the_limit() -> void:
	assert_float(WAVES.spawn_interval(1)).is_greater(WAVES.spawn_interval(2))
	assert_float(WAVES.spawn_interval(2)).is_greater(WAVES.spawn_interval(3))
	assert_float(WAVES.spawn_interval(100)).is_equal(WAVES.minimum_interval)


func test_empty_shotgun_recovers_after_a_delay_even_after_repeated_misses() -> void:
	var game: Game = _spawn_game(WAVES)
	game._pause_timer.stop()
	var weapon := game.player.weapon
	var delay := weapon.stats.emergency_delay_seconds
	var events: Array[int] = []
	weapon.ammo_changed.connect(func(n: int, _cap: int) -> void: events.append(n))
	weapon.ammo = 1
	for i: int in 2:
		assert_bool(weapon.try_fire()).is_true()
		weapon._physics_process(delay - 0.01)
		assert_int(weapon.ammo).is_equal(0)
		assert_bool(weapon.try_fire()).is_false()
		weapon._physics_process(0.02)
		assert_int(weapon.ammo).is_equal(2)
		weapon._physics_process(delay)
		assert_int(weapon.ammo).is_equal(2)
		assert_bool(weapon.try_fire()).is_true()
		weapon._physics_process(1.0 / weapon.stats.shots_per_second)
	assert_array(events).is_equal([0, 2, 1, 0, 2, 1])
	assert_bool(weapon.try_fire()).is_true()
	weapon.refill()
	weapon._physics_process(delay + 1.0)
	assert_int(weapon.ammo).is_equal(weapon.stats.magazine_size)
