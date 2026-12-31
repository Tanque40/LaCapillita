extends SceneTree
## Ensayo de munición, separado de la prueba de dificultad. Cada blanco espera
## su turno, a tres metros al disparar. Un fallo por enemigo y dos extra por
## oleada agotan la reserva antes de la última baja.
var game: Game
var queue: Array[Zombie] = []
var shots := 0
var misses := 0
var cleared := 4
var failed := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	game = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Game
	root.add_child(game)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	game.wave_number = 4
	game._zombies.child_entered_tree.connect(_enqueue)
	game.wave_started.connect(_start)
	game.wave_cleared.connect(_clear, CONNECT_DEFERRED)
	var player := game.player
	var weapon := player.weapon
	weapon._rng.seed = 23
	var active: Zombie
	var miss_next := true
	var dry := 0
	for tick: int in 120 * 200:
		await physics_frame
		if cleared == 7 or failed or paused:
			break
		if game.wave_number < 5 or cleared == game.wave_number:
			continue
		if weapon.ammo == 0:
			dry += 1
			continue
		if dry > 0:
			print("Recovered ", weapon.ammo, " after ", dry, " physics ticks")
			if dry > ceili(weapon.stats.emergency_delay_seconds * Engine.physics_ticks_per_second) + 1:
				failed = true
			dry = 0
		if not is_instance_valid(active) or not active.health.is_alive():
			if queue.is_empty():
				continue
			active = queue.pop_front()
			active.global_position = player.global_position + Vector3.FORWARD * 3.0
			miss_next = true
			continue
		if not weapon.can_fire():
			continue
		var miss := shots < 2 or miss_next
		if shots >= 2:
			miss_next = false
		if miss:
			player.camera.rotation.x = 1.2
			misses += 1
		else:
			player.camera.look_at(active.global_position + Vector3.UP)
		var before := active.health.current
		var fired := weapon.try_fire()
		if not fired or miss != (active.health.current == before):
			print("shot ", shots, " miss=", miss, " hp=", before, " after=", active.health.current, " actor=", active.position, " aim=", -player.camera.global_basis.z, " player=",player.position)
			failed = true
		shots += 1
	if cleared != 7 or failed:
		push_error("Incomplete range test in wave %d after %d shots" % [game.wave_number, shots])
	game.queue_free()
	for i: int in 16:
		await process_frame
		OS.delay_msec(10)
	quit(0 if cleared == 7 and not failed else 1)


func _enqueue(node: Node) -> void:
	var actor := node as Zombie
	actor.set_physics_process.call_deferred(false)
	queue.append(actor)


func _start(wave: int) -> void:
	misses = 0
	shots = 0
	print("Wave ", wave, " shells=", game.player.weapon.ammo)


func _clear(wave: int) -> void:
	cleared = wave
	var count := game.waves.zombie_count(wave)
	print("Cleared ", wave, " targets=", count, " shots=", shots, " missed=", misses)
	if misses != count + 2 or shots != count * 3 + 2:
		failed = true
