## Cubre lo que del zombi se puede verificar sin mirar: que sus números salen
## del .tres, que la ruta se recalcula por timer y no por frame, y que en la
## capilla real rodea un pilar y sube la torre hasta el coro.
## Si se ve bien persiguiendo, y los fps con diez a la vez, se comprueba jugando.
extends GdUnitTestSuite

const ZOMBIE_SCENE: PackedScene = preload("res://entities/zombie/zombie.tscn")
const CHAPEL_SCENE: PackedScene = preload("res://scenes/chapel.tscn")
const STATS: EnemyStats = preload("res://resources/zombie.tres")

## Cuánto puede tardar como mucho en llegar, en segundos de física.
const CHASE_TIMEOUT_SECONDS: float = 12.0
## A qué distancia del objetivo se da por alcanzado (algo más que
## target_desired_distance del NavigationAgent3D).
const REACHED_DISTANCE: float = 1.5
## La horda recorre hasta ~40 m con la torre incluida; a 3 m/s, holgura de sobra.
const HORDE_TIMEOUT_SECONDS: float = 30.0
## Distancia mínima aceptable entre dos zombis apiñados. Antes de la separación
## era 0.00; con ella ronda 0.5 en el peor enjambre.
const MIN_HORDE_GAP: float = 0.35


func _spawn_alone() -> Zombie:
	var zombie: Zombie = auto_free(ZOMBIE_SCENE.instantiate())
	add_child(zombie)
	return zombie


## Monta la capilla con un zombi en `from` persiguiendo un marcador en `to`.
func _spawn_chase(from: Vector3, to: Vector3) -> Array[Node3D]:
	var chapel: Node3D = auto_free(CHAPEL_SCENE.instantiate())
	add_child(chapel)
	var goal: Marker3D = Marker3D.new()
	chapel.add_child(goal)
	goal.global_position = to
	var zombie: Zombie = ZOMBIE_SCENE.instantiate()
	zombie.target = goal
	chapel.add_child(zombie)
	zombie.global_position = from
	return [zombie, goal]


## Corre la física hasta que el zombi llegue o se acabe el tiempo.
## Devuelve la distancia final al objetivo.
func _run_chase(zombie: Zombie, goal: Node3D) -> float:
	var ticks: int = Engine.physics_ticks_per_second
	for i: int in int(CHASE_TIMEOUT_SECONDS * ticks):
		await get_tree().physics_frame
		if zombie.global_position.distance_to(goal.global_position) < REACHED_DISTANCE:
			break
	return zombie.global_position.distance_to(goal.global_position)


func test_health_comes_from_the_stats_resource() -> void:
	var zombie: Zombie = _spawn_alone()
	assert_int(zombie.health.max_health).is_equal(STATS.max_health)
	assert_int(zombie.health.current).is_equal(STATS.max_health)


func test_repath_runs_on_a_timer_from_the_stats_resource() -> void:
	var zombie: Zombie = _spawn_alone()
	var timer: Timer = zombie.get_node("RepathTimer")
	assert_float(timer.wait_time).is_equal_approx(STATS.repath_seconds, 0.0001)
	assert_int(timer.process_callback).is_equal(Timer.TIMER_PROCESS_PHYSICS)
	assert_bool(timer.one_shot).is_false()
	assert_bool(timer.is_stopped()).is_false()


func test_script_does_not_use_process() -> void:
	var methods: Array[String] = []
	for method: Dictionary in (load("res://entities/zombie/zombie.gd") as Script).get_script_method_list():
		methods.append(method["name"])
	assert_array(methods).not_contains(["_process"])


func test_stands_still_without_a_target() -> void:
	var zombie: Zombie = _spawn_alone()
	var start: Vector3 = zombie.global_position
	for i: int in 30:
		await get_tree().physics_frame
	var moved: Vector3 = zombie.global_position - start
	assert_float(Vector2(moved.x, moved.z).length()).is_less(0.01)


## El pilar derecho está entre el zombi y el objetivo: en línea recta se
## empotraría. Si llega, es que lo rodeó.
func test_goes_around_a_pillar() -> void:
	var pair: Array[Node3D] = _spawn_chase(Vector3(2.75, 0.1, -8.5), Vector3(2.75, 0.0, -3.5))
	var distance: float = await _run_chase(pair[0] as Zombie, pair[1])
	assert_float(distance).override_failure_message(
		"Se quedó a %.2f m: no rodeó el pilar" % distance
	).is_less(REACHED_DISTANCE)


## Diez zombis desde todos los rincones hasta el coro, pasando por la torre.
## Cubre los dos atascos que se vieron jugando: zombis que se taponaban entre sí
## en la torre y zombis que se quedaban oscilando arriba de la rampa 1, junto al
## paso al coro (ver `path_height_offset` en zombie.gd).
func test_a_horde_reaches_the_loft() -> void:
	var chapel: Node3D = auto_free(CHAPEL_SCENE.instantiate())
	add_child(chapel)
	var goal: Marker3D = Marker3D.new()
	chapel.add_child(goal)
	goal.global_position = Vector3(2.0, 3.5, 11.5)
	var spots: Array[Vector3] = [
		Vector3(-3, 0.1, -9), Vector3(-1, 0.1, -9), Vector3(1, 0.1, -9), Vector3(3, 0.1, -9),
		Vector3(-3.5, 0.1, -12.5), Vector3(3.5, 0.1, -12.5), Vector3(9.6, 0.1, -1),
		Vector3(9.6, 0.1, 2), Vector3(-9.5, 0.1, -1.5), Vector3(-7.5, 0.1, -4),
	]
	var horde: Array[Zombie] = []
	for spot: Vector3 in spots:
		var zombie: Zombie = ZOMBIE_SCENE.instantiate()
		zombie.target = goal
		chapel.add_child(zombie)
		zombie.global_position = spot
		horde.append(zombie)

	var walked: Dictionary[Zombie, bool] = {}
	var arrived: int = 0
	for i: int in int(HORDE_TIMEOUT_SECONDS * Engine.physics_ticks_per_second):
		await get_tree().physics_frame
		arrived = 0
		for zombie: Zombie in horde:
			if zombie._motion.current_animation == &"Walk":
				walked[zombie] = true
			if zombie.global_position.distance_to(goal.global_position) < 3.0:
				arrived += 1
		if arrived == horde.size():
			break
	assert_int(walked.size()).is_equal(horde.size())
	assert_int(arrived).override_failure_message(
		"Solo %d de %d llegaron al coro" % [arrived, horde.size()]
	).is_equal(horde.size())


## Sin colisión entre zombis (ADR-010), los diez acababan en el mismo punto
## exacto y parecían uno solo. La separación suave debe mantenerlos distintos.
func test_a_horde_does_not_merge_into_one() -> void:
	var chapel: Node3D = auto_free(CHAPEL_SCENE.instantiate())
	add_child(chapel)
	var goal: Marker3D = Marker3D.new()
	chapel.add_child(goal)
	goal.global_position = Vector3(0.0, 0.0, 8.0)
	var horde: Array[Zombie] = []
	for i: int in 10:
		var zombie: Zombie = ZOMBIE_SCENE.instantiate()
		zombie.target = goal
		chapel.add_child(zombie)
		# Todos salen casi del mismo sitio: el peor caso para fundirse.
		zombie.global_position = Vector3(-1.0 + 0.2 * i, 0.1, -9.0)
		horde.append(zombie)
	for i: int in int(8.0 * Engine.physics_ticks_per_second):
		await get_tree().physics_frame

	var closest: float = INF
	for i: int in horde.size():
		for j: int in range(i + 1, horde.size()):
			var offset: Vector3 = horde[i].global_position - horde[j].global_position
			closest = minf(closest, Vector2(offset.x, offset.z).length())
	assert_float(closest).override_failure_message(
		"Dos zombis quedaron a %.2f m: se están fundiendo" % closest
	).is_greater(MIN_HORDE_GAP)


## Una fila exacta hace que los empujes longitudinales se cancelen. Medimos
## el ancho mientras avanzan por el coro, antes de que rodeen al jugador.
func test_a_line_spreads_across_the_loft_while_advancing() -> void:
	var chapel: Node3D = auto_free(CHAPEL_SCENE.instantiate())
	add_child(chapel)
	var goal := Marker3D.new()
	chapel.add_child(goal)
	goal.position = Vector3(4.8, 3.5, 11.5)
	# Con velocidades iguales tiene que abrirse por la dirección elegida.
	var uniform_stats: EnemyStats = STATS.duplicate()
	uniform_stats.speed_variation = 0.0
	var horde: Array[Zombie] = []
	for i: int in 10:
		var zombie: Zombie = ZOMBIE_SCENE.instantiate()
		zombie.target = goal
		zombie.stats = uniform_stats
		zombie.position = Vector3(1.95 - 0.82 * i, 3.55, goal.position.z)
		chapel.add_child(zombie)
		horde.append(zombie)

	for tick: int in Engine.physics_ticks_per_second:
		await get_tree().physics_frame

	var left: int = 0
	var right: int = 0
	for i: int in horde.size():
		var position: Vector3 = horde[i].position
		if position.z < goal.position.z - 0.3:
			left += 1
		if position.z > goal.position.z + 0.3:
			right += 1
		assert_float(position.x - (1.95 - 0.82 * i)).is_greater(1.0)
	assert_int(left).is_greater_equal(2)
	assert_int(right).is_greater_equal(2)


## El riesgo grande de T-006: subir las rampas del campanario hasta el coro.
func test_climbs_the_tower_to_the_loft() -> void:
	var pair: Array[Node3D] = _spawn_chase(Vector3(-4.5, 0.1, 5.0), Vector3(2.0, 3.5, 11.5))
	var distance: float = await _run_chase(pair[0] as Zombie, pair[1])
	assert_float(distance).override_failure_message(
		"Se quedó a %.2f m del coro, en %s" % [distance, pair[0].global_position]
	).is_less(REACHED_DISTANCE)


## Un suelo y una "presa" quieta en la capa player con su vida, para probar
## el golpe sin montar la capilla ni al jugador. El zombi no tiene objetivo, así
## que no se mueve: lo que se mide es solo el golpe.
func _spawn_prey_at(distance: float) -> Array[Node]:
	var floor_body: StaticBody3D = auto_free(StaticBody3D.new())
	var floor_shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(20.0, 1.0, 20.0)
	floor_shape.shape = box
	floor_body.add_child(floor_shape)
	add_child(floor_body)
	floor_body.global_position = Vector3(0.0, -0.5, 0.0)

	var prey: StaticBody3D = auto_free(StaticBody3D.new())
	prey.collision_layer = 2
	prey.collision_mask = 0
	var prey_shape: CollisionShape3D = CollisionShape3D.new()
	var capsule: CapsuleShape3D = CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	prey_shape.shape = capsule
	prey_shape.position = Vector3(0.0, 0.9, 0.0)
	prey.add_child(prey_shape)
	var health: Health = Health.new()
	health.max_health = 1000
	prey.add_child(health)
	add_child(prey)
	prey.global_position = Vector3(distance, 0.0, 0.0)

	var zombie: Zombie = _spawn_alone()
	return [zombie, prey, health]


## Cuenta los golpes que recibe `health` durante `seconds` de física.
func _count_hits(health: Health, seconds: float) -> int:
	var hits: Array[int] = [0]
	health.health_changed.connect(func(_current: int, _maximum: int) -> void: hits[0] += 1)
	for i: int in int(seconds * Engine.physics_ticks_per_second):
		await get_tree().physics_frame
	return hits[0]


func test_attack_numbers_come_from_the_stats_resource() -> void:
	var zombie: Zombie = _spawn_alone()
	var timer: Timer = zombie.get_node("AttackTimer")
	assert_float(timer.wait_time).is_equal_approx(STATS.attack_cooldown_seconds, 0.0001)
	assert_bool(timer.one_shot).is_true()


## Pegado a la presa 2.5 s con enfriamiento de 1 s: golpes en t≈0, 1 y 2.
## Si drenara cada frame serían ~150.
func test_contact_hits_once_per_cooldown() -> void:
	var setup: Array[Node] = _spawn_prey_at(1.0)
	var health: Health = setup[2]
	var seconds: float = STATS.attack_cooldown_seconds * 2.5
	var hits: int = await _count_hits(health, seconds)
	assert_int(hits).is_equal(3)
	assert_int(health.current).is_equal(health.max_health - 3 * STATS.attack_damage)


func test_does_not_hit_out_of_reach() -> void:
	var setup: Array[Node] = _spawn_prey_at(4.0)
	var health: Health = setup[2]
	var hits: int = await _count_hits(health, 1.5)
	assert_int(hits).is_equal(0)


## Si la presa se aleja durante el enfriamiento, no recibe el siguiente golpe.
func test_stops_hitting_when_the_prey_leaves() -> void:
	var setup: Array[Node] = _spawn_prey_at(1.0)
	var prey: Node3D = setup[1]
	var health: Health = setup[2]
	var hits: int = await _count_hits(health, 0.3)
	assert_int(hits).is_equal(1)
	prey.global_position = Vector3(6.0, 0.0, 0.0)
	hits = await _count_hits(health, STATS.attack_cooldown_seconds * 2.0)
	assert_int(hits).is_equal(0)


## La parte del jugador en T-007: tiene vida y un zombi se la quita.
func test_the_player_has_health_and_loses_it() -> void:
	var player: Player = auto_free((load("res://entities/player/player.tscn") as PackedScene).instantiate())
	add_child(player)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	assert_object(player.health).is_not_null()
	var before: int = player.health.current
	player.health.apply_damage(STATS.attack_damage)
	assert_int(player.health.current).is_equal(before - STATS.attack_damage)


## De punta a punta en la capilla: el zombi se detiene a target_desired_distance
## del objetivo, y desde ahí tiene que alcanzarlo. Si alguien agranda esa
## distancia o achica el AttackArea, el zombi se quedaría mirando sin pegar.
func test_hits_the_target_it_chases() -> void:
	var pair: Array[Node3D] = _spawn_chase(Vector3(2.75, 0.1, -8.5), Vector3(2.75, 0.0, -3.5))
	var zombie: Zombie = pair[0]
	var goal: Node3D = pair[1]
	var prey: StaticBody3D = StaticBody3D.new()
	prey.collision_layer = 2
	prey.collision_mask = 0
	var shape: CollisionShape3D = CollisionShape3D.new()
	var capsule: CapsuleShape3D = CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	shape.shape = capsule
	shape.position = Vector3(0.0, 0.9, 0.0)
	prey.add_child(shape)
	var health: Health = Health.new()
	health.max_health = 1000
	prey.add_child(health)
	goal.add_child(prey)
	var hits: int = await _count_hits(health, 6.0)
	assert_int(hits).override_failure_message(
		"No le pegó nunca; quedó a %.2f m" % zombie.global_position.distance_to(goal.global_position)
	).is_greater(0)


# --- T-008: el zombi muere ---------------------------------------------------

const SHOTGUN: WeaponStats = preload("res://resources/shotgun.tres")


## "Ni uno más": con perdigones de shotgun.tres hacen falta exactamente
## ceil(vida / daño) impactos. Uno menos lo deja vivo.
func test_dies_with_exactly_the_pellets_the_stats_say() -> void:
	var zombie: Zombie = ZOMBIE_SCENE.instantiate()
	add_child(zombie)
	var deaths: Array[int] = [0]
	zombie.died.connect(func() -> void: deaths[0] += 1)
	var needed: int = ceili(float(STATS.max_health) / float(SHOTGUN.damage))
	for i: int in needed - 1:
		zombie.health.apply_damage(SHOTGUN.damage)
	assert_int(deaths[0]).is_equal(0)
	assert_bool(is_instance_valid(zombie) and not zombie.is_queued_for_deletion()).is_true()
	zombie.health.apply_damage(SHOTGUN.damage)
	assert_int(deaths[0]).is_equal(1)
	# La baja precede al fin de la caída. Otro perdigón no suma otra muerte.
	zombie.health.apply_damage(SHOTGUN.damage)
	assert_bool(zombie.is_queued_for_deletion()).is_false()
	assert_bool(zombie.is_physics_processing()).is_false()
	assert_str(zombie._motion.current_animation).is_equal("Death")
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert_bool((zombie.get_node("CollisionShape3D") as CollisionShape3D).disabled).is_true()
	assert_bool(zombie._attack_area.monitoring).is_false()
	assert_bool(zombie._separation_area.monitoring).is_false()
	assert_int(deaths[0]).is_equal(1)
	await get_tree().create_timer(1.7).timeout
	assert_bool(is_instance_valid(zombie)).is_false()


## Con la escopeta real a bocajarro: 12 por tiro contra 20 de vida son dos tiros.
func test_two_point_blank_shotgun_blasts_kill_it() -> void:
	var setup: Array[Node] = _spawn_prey_at(6.0)
	var zombie: Zombie = setup[0]
	var aim: Node3D = auto_free(Node3D.new())
	add_child(aim)
	aim.global_position = Vector3(0.0, 1.2, 1.5)
	var weapon: Weapon = auto_free((load("res://components/weapon/weapon.tscn") as PackedScene).instantiate())
	weapon.stats = SHOTGUN
	weapon.aim_source = aim
	add_child(weapon)
	var deaths: Array[int] = [0]
	zombie.died.connect(func() -> void: deaths[0] += 1)
	await get_tree().physics_frame
	await get_tree().physics_frame

	assert_bool(weapon.try_fire()).is_true()
	assert_int(zombie.health.current).is_equal(STATS.max_health - SHOTGUN.damage * SHOTGUN.pellets)
	assert_int(deaths[0]).is_equal(0)
	for i: int in int(ceilf(Engine.physics_ticks_per_second / SHOTGUN.shots_per_second)) + 2:
		await get_tree().physics_frame
	assert_bool(weapon.try_fire()).is_true()
	assert_int(deaths[0]).is_equal(1)


## Un muerto no pega: si muere pegado al jugador, el siguiente golpe no llega.
func test_a_dead_zombie_stops_hitting() -> void:
	var setup: Array[Node] = _spawn_prey_at(1.0)
	var zombie: Zombie = setup[0]
	var health: Health = setup[2]
	var hits: int = await _count_hits(health, 0.3)
	assert_int(hits).is_equal(1)
	zombie.health.apply_damage(STATS.max_health)
	hits = await _count_hits(health, STATS.attack_cooldown_seconds * 2.0)
	assert_int(hits).is_equal(0)


## La horda en plena separación: cuando uno muere, los vecinos no pueden
## quedarse con una referencia a él (accederla daría error en consola).
func test_neighbors_forget_a_dead_zombie() -> void:
	var chapel: Node3D = auto_free(CHAPEL_SCENE.instantiate())
	add_child(chapel)
	var horde: Array[Zombie] = []
	for i: int in 4:
		var zombie: Zombie = ZOMBIE_SCENE.instantiate()
		chapel.add_child(zombie)
		zombie.global_position = Vector3(-0.3 + 0.2 * i, 0.1, -9.0)
		horde.append(zombie)
	for i: int in 10:
		await get_tree().physics_frame
	assert_bool(horde[0]._neighbors.has(horde[1])).override_failure_message(
		"La prueba no sirve: los zombis no llegaron a ser vecinos"
	).is_true()
	horde[1].health.apply_damage(STATS.max_health)
	for i: int in 30:
		await get_tree().physics_frame
	for zombie: Zombie in [horde[0], horde[2], horde[3]]:
		for other: Zombie in zombie._neighbors:
			assert_bool(is_instance_valid(other)).override_failure_message(
				"Un vecino quedó apuntando a un zombi borrado"
			).is_true()


## El impacto no se cancela si el zombi está atacando y se detiene al morir.
func test_reaction_survives_attack_but_not_death() -> void:
	var zombie: Zombie = _spawn_prey_at(1.0)[0]
	zombie.health.apply_damage(1)
	await get_tree().create_timer(0.15).timeout
	assert_str(zombie._motion.current_animation).is_equal("Attack")
	assert_bool(zombie._reaction.active).is_true()
	assert_object(zombie._reaction.clip).is_same(zombie._motion.get_animation(&"Hit"))
	zombie.health.apply_damage(STATS.max_health)
	assert_bool(zombie._reaction.active).is_false()
	assert_str(zombie._motion.current_animation).is_equal("Death")


func test_shotgun_uses_local_impact_side_once_per_blast() -> void:
	var zombie := _spawn_alone()
	zombie.set_physics_process(false)
	zombie.rotation.y = PI / 2.0
	var aim: Node3D = auto_free(Node3D.new())
	add_child(aim)
	var weapon: Weapon = auto_free((load("res://components/weapon/weapon.tscn") as PackedScene).instantiate())
	weapon.stats = SHOTGUN.duplicate()
	weapon.stats.spread_degrees = 0.0
	weapon.aim_source = aim
	add_child(weapon)
	var wounds: Array[Vector3] = []
	zombie.health.wounded.connect(func(point: Vector3) -> void: wounds.append(point))
	await get_tree().physics_frame
	await get_tree().physics_frame
	var clips: Array[StringName] = [&"HitRight", &"Hit", &"HitLeft"]
	for i: int in clips.size():
		zombie.health.reset()
		var offset := Vector3((i - 1) * 0.22, 1.2, 0)
		aim.global_position = zombie.to_global(offset + Vector3.FORWARD * 2.0)
		aim.look_at(zombie.to_global(offset))
		assert_int(weapon._shoot_pellets()).is_equal(SHOTGUN.pellets)
		assert_int(wounds.size()).is_equal(i + 1)
		assert_object(zombie._reaction.clip).is_same(zombie._motion.get_animation(clips[i]))
		assert_int(zombie.health.current).is_equal(STATS.max_health - SHOTGUN.pellets * SHOTGUN.damage)


## Jugando: "no muere con tres tiros". Con 6° de dispersión, a 8 m solo
## entraban ~3 de 6 perdigones y hacían falta 4 tiros; a 12 m, 7. Con 3°, a 8 m
## entran casi todos: dos tiros, como a bocajarro. Se promedian 100 tiros porque
## la dispersión es aleatoria; con 6° la media rondaba 5.7 y esto fallaba.
func test_two_blasts_still_kill_it_at_eight_meters() -> void:
	var zombie: Zombie = _spawn_alone()
	zombie.set_physics_process(false)
	var aim: Node3D = auto_free(Node3D.new())
	add_child(aim)
	aim.global_position = Vector3(0.0, 1.2, 8.0)
	var weapon: Weapon = auto_free((load("res://components/weapon/weapon.tscn") as PackedScene).instantiate())
	weapon.stats = SHOTGUN
	weapon.aim_source = aim
	add_child(weapon)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var shots: int = 100
	var pellets_in: int = 0
	for i: int in shots:
		pellets_in += weapon._shoot_pellets()
	var damage_per_blast: float = float(pellets_in * SHOTGUN.damage) / shots
	assert_float(damage_per_blast).override_failure_message(
		"A 8 m cada tiro mete %.1f de daño: no bastan dos para %d de vida" % [damage_per_blast, STATS.max_health]
	).is_greater_equal(STATS.max_health / 2.0)

## Diez instancias y diez blancos separados para comprobar los clips simultáneos
## sin depender del orden en que la horda alcanza a un único jugador.
func test_ten_farmhands_play_independent_combat_clips() -> void:
	var chapel: Node3D = auto_free(CHAPEL_SCENE.instantiate())
	add_child(chapel)
	var horde: Array[Zombie] = []
	var deaths: Array[int] = [0]
	for i: int in 10:
		var z := ZOMBIE_SCENE.instantiate() as Zombie
		z.position = Vector3((i % 5 - 2) * 1.9, 0.02, 8.0 if i < 5 else -8.0)
		chapel.add_child(z)
		horde.append(z)
		z.died.connect(func() -> void: deaths[0] += 1)
		assert_str(z._motion.current_animation).is_equal("Idle")
		var prey := StaticBody3D.new()
		prey.collision_layer = 2
		prey.collision_mask = 0
		prey.position = z.position + Vector3.FORWARD
		var shape := CollisionShape3D.new()
		shape.shape = CapsuleShape3D.new()
		shape.position.y = 0.9
		prey.add_child(shape)
		prey.add_child(Health.new())
		chapel.add_child(prey)
	for tick: int in 6:
		await get_tree().physics_frame
	for z: Zombie in horde:
		assert_str(z._motion.current_animation).is_equal("Attack")
		z.health.apply_damage(1)
		assert_object(z._reaction.clip).is_same(z._motion.get_animation(&"Hit"))
	await get_tree().create_timer(0.85).timeout
	for z: Zombie in horde:
		assert_bool(z._reaction.active).is_false()
		assert_str(z._motion.current_animation).is_equal("Idle")
		z.health.apply_damage(STATS.max_health)
		assert_str(z._motion.current_animation).is_equal("Death")
		z.health.apply_damage(1)
	assert_int(deaths[0]).is_equal(10)
	await get_tree().create_timer(1.7).timeout
	for z: Zombie in horde:
		assert_bool(is_instance_valid(z)).is_false()
	assert_int(deaths[0]).is_equal(10)
