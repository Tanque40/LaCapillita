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
