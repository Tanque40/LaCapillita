class_name WebWarmup extends RefCounted
## Compatibility prepara las variantes de WebGL al dibujarlas. Usar el mismo
## viewport de la partida, en pausa y detrás de la cubierta de WebSession.
## Ningún paso dispara el arma, enciende objetivos o reproduce audio.

static func prepare(game: Game) -> void:
	var camera := game.player.camera
	var spawn := camera.transform
	await RenderingServer.frame_post_draw
	await _combat(game, camera)
	await _candles(game, camera)
	# Compilar el polvo sin arrancar la secuencia ni emitir sonidos.
	game.fourth_bell.dust.show()
	await RenderingServer.frame_post_draw
	game.fourth_bell.dust.hide()
	await _exit(game, camera)
	camera.transform = spawn
	await RenderingServer.frame_post_draw


static func _combat(game: Game, camera: Camera3D) -> void:
	var actor := game.zombie_scene.instantiate() as Zombie
	actor.position = game.player.position + Vector3.FORWARD * 2.8
	actor.rotation.y = PI
	game.add_child(actor)
	var burst := actor.get_node("ImpactBurst") as ImpactBurst
	burst.burst(actor.global_position + Vector3(0, 1.38, 0.25), false)
	await RenderingServer.frame_post_draw
	_flash(camera, true)
	await RenderingServer.frame_post_draw
	_flash(camera, false)
	actor.queue_free()


static func _flash(camera: Camera3D, active: bool) -> void:
	var flare := camera.get_node("ShotgunView/Flare") as MeshInstance3D
	flare.set_instance_shader_parameter(&"heat", 1.0 if active else 0.0)
	(camera.get_node("MuzzleLight") as OmniLight3D).light_energy = 1.65 if active else 0.0


static func _candles(game: Game, camera: Camera3D) -> void:
	var candles := game.get_node("Candles").get_children()
	for child: Node in candles:
		var candle := child as Candle
		var distance := 3.0 if candle.requires_shot else 1.1
		var eye := candle.global_position + candle.basis.z.normalized() * distance
		eye.y += 0.5
		camera.look_at_from_position(eye, candle.global_position + Vector3.UP * 0.24)
		await RenderingServer.frame_post_draw
		candle.show_flame(true)
		if candle.requires_shot:
			var sparks := candle.get_node("Sparks").duplicate() as CPUParticles3D
			sparks.process_mode = Node.PROCESS_MODE_ALWAYS
			candle.add_child(sparks)
			sparks.restart()
			_flash(camera, true)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			_flash(camera, false)
			sparks.queue_free()
		await RenderingServer.frame_post_draw
	for child: Node in candles:
		(child as Candle).show_flame(false)


static func _exit(game: Game, camera: Camera3D) -> void:
	var door := game.exit_door
	var left := door.get_node("Left") as Node3D
	var right := door.get_node("Right") as Node3D
	var light := door.get_node("Sunlight") as OmniLight3D
	var center := door.global_position + Vector3.UP * 1.6
	camera.look_at_from_position(center + Vector3.FORWARD * 4.0, center)
	left.rotation.y = -PI / 2.0
	right.rotation.y = PI / 2.0
	light.light_energy = 4.0
	await RenderingServer.frame_post_draw
	# Preparar también el fondo, el emblema y las fuentes del final sin
	# conectar el botón de reinicio a la partida.
	var result := (preload("res://ui/end_screen.tscn") as PackedScene).instantiate() as EndScreen
	result.process_mode = Node.PROCESS_MODE_DISABLED
	game.add_child(result)
	result.show_victory()
	await RenderingServer.frame_post_draw
	result.show_defeat(1)
	await RenderingServer.frame_post_draw
	result.queue_free()
	left.rotation.y = 0.0
	right.rotation.y = 0.0
	light.light_energy = 0.0
