extends "res://docs/validation/t020/walk.gd"
## Visita a pie desde el inicio. Usa los controles del jugador y aplaza las oleadas.


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var locale := args[0]
	TranslationServer.set_locale(locale)
	game = (load("res://scenes/game.tscn") as PackedScene).instantiate() as Game
	root.add_child(game)
	game._pause_timer.stop()
	player = game.player
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for i: int in 4:
		await physics_frame
	await _walk(-4.3, 7.65)
	await _walk(-4.48, -4.79)
	await _walk(-8.22, -4.79)
	var plaque := game.get_node("Chapel/Offering") as MeshInstance3D
	player.camera.look_at(plaque.global_position - Vector3.UP * 0.35)
	for i: int in 12:
		await process_frame
		RenderingServer.force_draw(true, 1.0 / 30.0)
	var img := root.get_texture().get_image()
	if img.save_png(args[1].path_join(locale + ".png")) != OK:
		failure = "capture"
	print(locale, " fov=", player.camera.fov, " camera=", player.camera.global_position)
	await _walk(-4.48, -4.79)
	await _walk(-4.3, 7.65)
	await _walk(0, 11.50)
	# Aislar el punto del confesionario del sorteo que hace cada oleada.
	var marker := game.get_node("SpawnPoints/Confessional") as Marker3D
	var zombie := game.zombie_scene.instantiate() as Zombie
	zombie.target = player
	zombie.position = marker.global_position
	game.get_node("Zombies").add_child(zombie)
	for i: int in 8 * Engine.physics_ticks_per_second:
		await physics_frame
		if zombie.global_position.x > -5.5:
			break
	print("Zombie ", marker.global_position, " -> ", zombie.global_position)
	if zombie.global_position.x <= -5.5:
		failure = "blocked spawn"
	print("RESULT ", "OK" if failure.is_empty() else failure)
	game.queue_free()
	for i: int in 6:
		await process_frame
	quit(0 if failure.is_empty() else 1)
