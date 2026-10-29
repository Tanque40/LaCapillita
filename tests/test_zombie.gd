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

	var arrived: int = 0
	for i: int in int(HORDE_TIMEOUT_SECONDS * Engine.physics_ticks_per_second):
		await get_tree().physics_frame
		arrived = 0
		for zombie: Zombie in horde:
			if zombie.global_position.distance_to(goal.global_position) < 3.0:
				arrived += 1
		if arrived == horde.size():
			break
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


## El riesgo grande de T-006: subir las rampas del campanario hasta el coro.
func test_climbs_the_tower_to_the_loft() -> void:
	var pair: Array[Node3D] = _spawn_chase(Vector3(-4.5, 0.1, 5.0), Vector3(2.0, 3.5, 11.5))
	var distance: float = await _run_chase(pair[0] as Zombie, pair[1])
	assert_float(distance).override_failure_message(
		"Se quedó a %.2f m del coro, en %s" % [distance, pair[0].global_position]
	).is_less(REACHED_DISTANCE)
