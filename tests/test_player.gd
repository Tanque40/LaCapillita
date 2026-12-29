## Cubre lo que del controlador SÍ se puede verificar sin mirar la pantalla.
## Que se sienta bien no se prueba aquí: eso se camina.
extends GdUnitTestSuite

const PLAYER_SCENE: PackedScene = preload("res://entities/player/player.tscn")


func _spawn() -> Player:
	var player: Player = auto_free(PLAYER_SCENE.instantiate())
	add_child(player)
	return player


func test_input_actions_exist() -> void:
	for action: String in ["move_forward", "move_back", "move_left", "move_right"]:
		assert_bool(InputMap.has_action(action)).override_failure_message(
			"Falta la acción '%s' en el mapa de entrada" % action
		).is_true()


func test_pitch_stops_before_straight_up() -> void:
	var player: Player = _spawn()
	for i: int in 200:
		player.look_by(Vector2(0.0, -0.1))
	var limit: float = deg_to_rad(Player.PITCH_LIMIT_DEGREES)
	assert_float(player.camera.rotation.x).is_equal_approx(limit, 0.0001)


func test_pitch_stops_before_straight_down() -> void:
	var player: Player = _spawn()
	for i: int in 200:
		player.look_by(Vector2(0.0, 0.1))
	var limit: float = deg_to_rad(Player.PITCH_LIMIT_DEGREES)
	assert_float(player.camera.rotation.x).is_equal_approx(-limit, 0.0001)


func test_yaw_turns_the_body_not_the_camera() -> void:
	var player: Player = _spawn()
	player.look_by(Vector2(PI / 2.0, 0.0))
	assert_float(player.rotation.y).is_equal_approx(-PI / 2.0, 0.0001)
	assert_float(player.camera.rotation.y).is_equal_approx(0.0, 0.0001)


func test_forward_input_moves_towards_minus_z() -> void:
	var player: Player = _spawn()
	var direction: Vector3 = player.direction_from_input(Vector2(0.0, -1.0))
	assert_vector(direction).is_equal_approx(Vector3(0.0, 0.0, -1.0), Vector3.ONE * 0.0001)


func test_direction_follows_where_the_player_looks() -> void:
	var player: Player = _spawn()
	player.rotate_y(PI / 2.0)
	var direction: Vector3 = player.direction_from_input(Vector2(0.0, -1.0))
	assert_vector(direction).is_equal_approx(Vector3(-1.0, 0.0, 0.0), Vector3.ONE * 0.0001)


func test_direction_is_flat_even_if_looking_up() -> void:
	var player: Player = _spawn()
	player.look_by(Vector2(0.0, -10.0))
	var direction: Vector3 = player.direction_from_input(Vector2(0.0, -1.0))
	assert_float(direction.y).is_equal_approx(0.0, 0.0001)


func test_no_input_means_no_direction() -> void:
	var player: Player = _spawn()
	assert_vector(player.direction_from_input(Vector2.ZERO)).is_equal(Vector3.ZERO)


# --- Regresión del bug reportado el 2026-09-24 -----------------------------
# "se siente raro al cambiar de dirección, y la velocidad lateral se siente
#  distinta a la frontal". Causa: la velocidad se acercaba a la deseada eje por
#  eje. Estas pruebas fijan que eso no vuelva.


func test_acceleration_does_not_depend_on_facing() -> void:
	var delta: float = 1.0 / 120.0
	var reference: float = -1.0
	for degrees: int in [0, 15, 30, 45, 60, 75, 90, 135, 180]:
		var yaw: float = deg_to_rad(float(degrees))
		var target: Vector3 = Vector3(sin(yaw), 0.0, -cos(yaw)) * 5.0
		var stepped: Vector3 = Player.approach_velocity(Vector3.ZERO, target, 50.0, 60.0, delta)
		if reference < 0.0:
			reference = stepped.length()
		assert_float(stepped.length()).override_failure_message(
			"A %d grados se acelera distinto que a 0 grados" % degrees
		).is_equal_approx(reference, 0.0001)


func test_deceleration_applies_when_there_is_no_input() -> void:
	var delta: float = 1.0 / 120.0
	var moving: Vector3 = Vector3(5.0, 0.0, 0.0)
	var stepped: Vector3 = Player.approach_velocity(moving, Vector3.ZERO, 50.0, 60.0, delta)
	assert_float(moving.length() - stepped.length()).is_equal_approx(60.0 * delta, 0.0001)


func test_acceleration_applies_when_there_is_input() -> void:
	var delta: float = 1.0 / 120.0
	var target: Vector3 = Vector3(0.0, 0.0, -5.0)
	var stepped: Vector3 = Player.approach_velocity(Vector3.ZERO, target, 50.0, 60.0, delta)
	assert_float(stepped.length()).is_equal_approx(50.0 * delta, 0.0001)


func test_never_overshoots_the_target() -> void:
	var delta: float = 1.0
	var target: Vector3 = Vector3(0.0, 0.0, -5.0)
	var stepped: Vector3 = Player.approach_velocity(Vector3.ZERO, target, 999.0, 999.0, delta)
	assert_vector(stepped).is_equal_approx(target, Vector3.ONE * 0.0001)


func test_reversing_direction_passes_through_zero_without_jumping() -> void:
	var delta: float = 1.0 / 120.0
	var velocity: Vector3 = Vector3(5.0, 0.0, 0.0)
	var target: Vector3 = Vector3(-5.0, 0.0, 0.0)
	var previous: float = velocity.x
	for i: int in 200:
		velocity = Player.approach_velocity(velocity, target, 50.0, 60.0, delta)
		var jump: float = absf(velocity.x - previous)
		assert_float(jump).override_failure_message(
			"Salto de %f m/s en un solo tick: eso es un tirón" % jump
		).is_less_equal(50.0 * delta + 0.0001)
		previous = velocity.x
	assert_float(velocity.x).is_equal_approx(-5.0, 0.0001)


## Jugando T-009: "no parpadea ni en rojo". Los perdigones no le daban a nada
## porque aim_source y shooter llegaban null: en player.tscn el nodo Weapon no
## tenía node_paths en la cabecera, y sin eso Godot no resuelve las rutas de un
## @export de tipo nodo ni avisa (la misma trampa de T-006). Las pruebas del
## arma lo montaban a mano y no lo veían.
func test_the_shotgun_is_wired_to_the_camera_and_the_body() -> void:
	var player: Player = _spawn()
	assert_object(player.weapon.aim_source).is_same(player.camera)
	assert_object(player.weapon.shooter).is_same(player)


func test_shotgun_responds_only_to_confirmed_shots_and_settles() -> void:
	var player := _spawn()
	player.set_physics_process(false)
	var view := player.get_node("Camera3D/ShotgunView") as ShotgunView
	assert_object(view.camera).is_same(player.camera)
	var aim := player.camera.global_transform
	var ammo := player.weapon.ammo
	assert_bool(player.weapon.try_fire()).is_true()
	var muzzle := view._flare.position.x
	var heat: float = view._flare.get_instance_shader_parameter(&"heat")
	assert_float(heat).is_equal(1.0)
	await get_tree().create_timer(0.08).timeout
	assert_float(view.rotation_degrees.x).is_greater(view.tilt.x + 3.0)
	assert_bool(player.camera.global_transform == aim).is_true()
	assert_bool(player.weapon.try_fire()).is_false()
	assert_float(view._flare.position.x).is_equal(muzzle)
	assert_int(player.weapon.ammo).is_equal(ammo - 1)
	await get_tree().create_timer(0.48).timeout
	assert_vector(view.rotation_degrees).is_equal_approx(view.tilt, Vector3.ONE * 0.001)
	heat = view._flare.get_instance_shader_parameter(&"heat")
	assert_float(heat).is_equal(0.0)
	player.weapon.refill()
	assert_bool(player.weapon.try_fire()).is_true()
	assert_float(view._flare.position.x).is_equal(-muzzle)


func test_walking_moves_the_prop_and_stopping_restores_it() -> void:
	var player := _spawn()
	var view := player.get_node("Camera3D/ShotgunView") as ShotgunView
	var aim := player.camera.transform
	Input.action_press("move_forward")
	var peak := 0.0
	for tick: int in 30:
		await get_tree().physics_frame
		peak = maxf(peak, absf(view.position.x - view.rest.x))
	Input.action_release("move_forward")
	assert_float(peak).is_greater(0.008)
	assert_bool(player.camera.transform == aim).is_true()
	await get_tree().create_timer(0.36).timeout
	assert_float(view.position.x).is_equal_approx(view.rest.x, 0.0001)
	assert_float(view.position.z).is_equal_approx(view.rest.z, 0.0001)
	assert_bool(player.camera.transform == aim).is_true()


func test_empty_shotgun_stays_at_rest() -> void:
	var player := _spawn()
	player.weapon.ammo = 0
	var view := player.get_node("Camera3D/ShotgunView") as ShotgunView
	assert_bool(player.weapon.try_fire()).is_false()
	assert_float(view._shot).is_equal(ShotgunView.RETURN_TIME)
	assert_int(player.weapon.ammo).is_equal(0)


func test_recapturing_the_mouse_does_not_fire() -> void:
	var player := _spawn()
	var initial := player.weapon.ammo
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	player._unhandled_input(click)
	Input.action_press("shoot")
	player._check_interaction()
	player._check_interaction()
	Input.action_release("shoot")
	assert_int(player.weapon.ammo).is_equal(initial)

	click.pressed = false
	player._unhandled_input(click)
	Input.action_press("shoot")
	player._check_interaction()
	Input.action_release("shoot")
	assert_int(player.weapon.ammo).is_equal(initial - 1)
