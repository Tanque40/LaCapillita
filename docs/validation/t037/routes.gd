extends "res://docs/validation/t023/routes.gd"
## Mantener las seis rutas a pie de T-023. Con "early", romper los sellos desde
## la entrada durante los primeros pasos por la nave. Sin esa opción se dispara
## ya junto al altar. En ambos casos se conserva el orden de las veladoras.


func _play() -> void:
	AudioServer.set_bus_mute(0, true)
	if OS.get_cmdline_user_args().has("early"):
		var crypt_first := OS.get_cmdline_user_args()[0].begins_with("C")
		if crypt_first:
			player.rotation.y = atan2(-4.25, 1.6)
		Input.action_press("move_forward")
		await _shoot_seals(crypt_first)
		Input.action_release("move_forward")
		if not failure.is_empty():
			return
	await super._play()


func _wait_for_shot() -> void:
	for i: int in Engine.physics_ticks_per_second:
		if player.weapon.can_fire() or paused:
			break
		await _tick()


func _shoot_seals(right_first := false) -> void:
	var targets := game.altar_seals.get_children()
	if right_first:
		targets.reverse()
	for seal: WaxSeal in targets:
		await _wait_for_shot()
		player.camera.look_at(seal.global_position)
		Input.action_press("shoot")
		for i: int in 4:
			await _tick()
		Input.action_release("shoot")
		if not seal.is_broken:
			failure = "intact seal: %s" % seal.name
			return


func _light(index: int) -> void:
	if index == 0 and game._altar.is_protected and failure.is_empty():
		await _shoot_seals()
	if index == 2:
		await _wait_for_shot()
	await super._light(index)
