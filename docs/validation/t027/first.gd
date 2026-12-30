extends "res://docs/validation/t020/walk.gd"
## Variante de la ruta de victoria que empieza en la cripta.


func _play() -> void:
	await _walk(4.25, 9.9)
	await _walk(4.5, -0.95)
	await _walk(5.97, -0.8)
	await _light(1)
	await _walk(4.5, -2.2)
	await _walk(4.5, -8.0)
	await _walk(0, -10.8)
	await _light(0)
	await _light(2)
	await _walk(4.5, -8.0)
	await _walk(4.35, 9.85)
	await _walk(0, 11.4)
	await _walk(0, 15.6)
	if failure.is_empty() and not (game.candles_lit == 3 and game.exit_door.is_open
			and game._goal.won and game.end_screen.visible and paused and game.wave_number > 0):
		failure = "no victory"
