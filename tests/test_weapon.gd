## Cubre el arma. La dispersión y el estado de munición son lógica pura; el daño
## por impacto se prueba montando un blanco real en el árbol, que sí necesita
## física pero corre igual en headless.
extends GdUnitTestSuite

const WEAPON_SCENE: PackedScene = preload("res://components/weapon/weapon.tscn")
const HEALTH_SCENE: PackedScene = preload("res://components/health/health.tscn")


func _stats(pellets: int = 6, spread: float = 6.0, magazine: int = 8) -> WeaponStats:
	var stats := WeaponStats.new()
	stats.damage = 2
	stats.pellets = pellets
	stats.spread_degrees = spread
	stats.shots_per_second = 1.2
	stats.magazine_size = magazine
	stats.range_meters = 40.0
	return stats


func _seeded() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	return rng


# --- dispersión ------------------------------------------------------------

func test_it_fires_one_direction_per_pellet() -> void:
	var directions := Weapon.spread_directions(Vector3.FORWARD, 6, 6.0, _seeded())
	assert_int(directions.size()).is_equal(6)


func test_every_pellet_stays_inside_the_cone() -> void:
	var spread: float = 6.0
	var directions := Weapon.spread_directions(Vector3.FORWARD, 200, spread, _seeded())
	for direction: Vector3 in directions:
		var degrees: float = rad_to_deg(Vector3.FORWARD.angle_to(direction))
		assert_float(degrees).override_failure_message(
			"Un perdigón salió a %f grados, fuera del cono de %f" % [degrees, spread]
		).is_less_equal(spread + 0.001)


func test_zero_spread_sends_every_pellet_straight() -> void:
	for direction: Vector3 in Weapon.spread_directions(Vector3.FORWARD, 10, 0.0, _seeded()):
		assert_vector(direction).is_equal_approx(Vector3.FORWARD, Vector3.ONE * 0.0001)


func test_the_same_seed_gives_the_same_pattern() -> void:
	var first := Weapon.spread_directions(Vector3.FORWARD, 6, 6.0, _seeded())
	var second := Weapon.spread_directions(Vector3.FORWARD, 6, 6.0, _seeded())
	assert_array(first).is_equal(second)


func test_pellets_actually_scatter() -> void:
	var directions := Weapon.spread_directions(Vector3.FORWARD, 20, 6.0, _seeded())
	var all_identical: bool = true
	for direction: Vector3 in directions:
		if not direction.is_equal_approx(directions[0]):
			all_identical = false
			break
	assert_bool(all_identical).override_failure_message(
		"Con dispersión > 0 los perdigones no pueden salir todos iguales"
	).is_false()


# --- munición y cadencia ---------------------------------------------------

func _spawn_weapon(magazine: int = 8) -> Weapon:
	var weapon: Weapon = auto_free(WEAPON_SCENE.instantiate())
	weapon.stats = _stats(6, 6.0, magazine)
	add_child(weapon)
	return weapon


func test_it_starts_with_a_full_magazine() -> void:
	assert_int(_spawn_weapon(8).ammo).is_equal(8)


func test_firing_spends_one_round() -> void:
	var weapon: Weapon = _spawn_weapon(8)
	assert_bool(weapon.try_fire()).is_true()
	assert_int(weapon.ammo).is_equal(7)


func test_it_cannot_fire_faster_than_its_rate() -> void:
	var weapon: Weapon = _spawn_weapon(8)
	weapon.try_fire()
	assert_bool(weapon.try_fire()).override_failure_message(
		"Disparó dos veces sin esperar la cadencia"
	).is_false()
	assert_int(weapon.ammo).is_equal(7)


func test_the_magazine_locks_at_zero() -> void:
	var weapon: Weapon = _spawn_weapon(2)
	for i: int in 10:
		weapon.try_fire()
		weapon._cooldown = 0.0
	assert_int(weapon.ammo).is_equal(0)
	assert_bool(weapon.can_fire()).is_false()
	assert_bool(weapon.try_fire()).is_false()


func test_refill_restores_the_magazine() -> void:
	var weapon: Weapon = _spawn_weapon(4)
	weapon.try_fire()
	weapon.refill()
	assert_int(weapon.ammo).is_equal(4)
	assert_bool(weapon.can_fire()).is_true()


func test_ammo_changed_reports_every_shot() -> void:
	var weapon: Weapon = _spawn_weapon(3)
	var seen: Array[int] = []
	weapon.ammo_changed.connect(func(current: int, _maximum: int) -> void: seen.append(current))
	weapon.try_fire()
	weapon._cooldown = 0.0
	weapon.try_fire()
	assert_array(seen).is_equal([2, 1])


# --- daño real sobre un blanco --------------------------------------------

func test_it_damages_a_target_that_has_health() -> void:
	var aim: Node3D = auto_free(Node3D.new())
	add_child(aim)
	aim.global_position = Vector3.ZERO

	var target: StaticBody3D = auto_free(StaticBody3D.new())
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(10.0, 10.0, 1.0)
	shape.shape = box
	target.add_child(shape)
	var health: Health = HEALTH_SCENE.instantiate()
	health.max_health = 100
	target.add_child(health)
	target.position = Vector3(0.0, 0.0, -5.0)
	add_child(target)

	await get_tree().physics_frame
	await get_tree().physics_frame

	var weapon: Weapon = _spawn_weapon(8)
	weapon.aim_source = aim
	assert_bool(weapon.try_fire()).is_true()

	assert_int(health.current).override_failure_message(
		"El blanco no recibió daño: los perdigones no impactaron o no se encontró el Health"
	).is_equal(100 - 6 * 2)


func test_health_of_finds_the_component_by_type_not_by_name() -> void:
	var body: Node3D = auto_free(Node3D.new())
	var health: Health = HEALTH_SCENE.instantiate()
	health.name = "AlgoConOtroNombre"
	body.add_child(health)
	add_child(body)
	assert_object(Weapon.health_of(body)).is_same(health)


func test_health_of_returns_null_when_there_is_none() -> void:
	var body: Node3D = auto_free(Node3D.new())
	add_child(body)
	assert_object(Weapon.health_of(body)).is_null()
