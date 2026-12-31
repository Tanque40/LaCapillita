extends "res://docs/validation/t023/play.gd"
## Partida con oleadas a 30 FPS. Apuntar a cada sello antes de pulsar E.


func _light(index: int) -> void:
	if not failed and not paused and index == 0:
		for seal: WaxSeal in game.altar_seals.get_children():
			for i: int in 75:
				if _aim(seal.global_position, 0.085) and player.weapon.can_fire():
					break
				await _tick()
			Input.action_press("shoot")
			await _tick()
			Input.action_release("shoot")
			await _tick()
			print("SEAL ", seal.name, " broken=", seal.is_broken, " frame=", frame)
			if not seal.is_broken:
				failed = true
				return
	await super._light(index)
