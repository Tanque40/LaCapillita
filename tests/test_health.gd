## Cubre el componente de vida. Es lógica pura, así que se verifica entera sin
## abrir el editor.
##
## GdUnit4 v6.2.1 no trae aserción de conteo de señales (solo is_emitted /
## is_not_emitted), así que donde importa cuántas veces se emitió algo se
## cuenta a mano. Queda más explícito de leer, además.
extends GdUnitTestSuite

const HEALTH_SCENE: PackedScene = preload("res://components/health/health.tscn")


func _spawn(maximum: int = 10) -> Health:
	var health: Health = auto_free(HEALTH_SCENE.instantiate())
	health.max_health = maximum
	add_child(health)
	return health


func test_starts_at_full_health() -> void:
	assert_int(_spawn(25).current).is_equal(25)


func test_damage_reduces_health() -> void:
	var health: Health = _spawn(10)
	health.apply_damage(3)
	assert_int(health.current).is_equal(7)


func test_health_never_goes_below_zero() -> void:
	var health: Health = _spawn(10)
	health.apply_damage(999)
	assert_int(health.current).is_equal(0)


func test_died_fires_exactly_once_on_two_lethal_hits() -> void:
	var health: Health = _spawn(10)
	var deaths: Array[int] = []
	health.died.connect(func() -> void: deaths.append(1))

	health.apply_damage(15)
	health.apply_damage(15)

	assert_int(deaths.size()).override_failure_message(
		"`died` se emitió %d veces; debe emitirse exactamente una" % deaths.size()
	).is_equal(1)


func test_no_damage_is_accepted_after_death() -> void:
	var health: Health = _spawn(10)
	health.apply_damage(10)
	health.apply_damage(5)
	assert_int(health.current).is_equal(0)
	assert_bool(health.is_alive()).is_false()


func test_health_changed_fires_on_every_hit() -> void:
	var health: Health = _spawn(10)
	var changes: Array[int] = []
	health.health_changed.connect(
		func(current_health: int, _maximum: int) -> void: changes.append(current_health)
	)

	health.apply_damage(1)
	health.apply_damage(2)

	assert_array(changes).is_equal([9, 7])


func test_zero_and_negative_damage_are_ignored() -> void:
	var health: Health = _spawn(10)
	var changes: Array[int] = []
	health.health_changed.connect(
		func(current_health: int, _maximum: int) -> void: changes.append(current_health)
	)

	health.apply_damage(0)
	health.apply_damage(-5)

	assert_int(health.current).is_equal(10)
	assert_array(changes).is_empty()


func test_reset_restores_health_and_allows_dying_again() -> void:
	var health: Health = _spawn(10)
	health.apply_damage(10)
	health.reset()

	assert_int(health.current).is_equal(10)
	assert_bool(health.is_alive()).is_true()

	var deaths: Array[int] = []
	health.died.connect(func() -> void: deaths.append(1))
	health.apply_damage(10)
	assert_int(deaths.size()).is_equal(1)


func test_a_max_health_below_one_is_clamped() -> void:
	assert_int(_spawn(0).current).is_equal(1)
