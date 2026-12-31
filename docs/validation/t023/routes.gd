extends "res://docs/validation/t020/walk.gd"
## Recorridos a pie sin audio. A = altar, C = cripta, L = veladora del coro.
func _play() -> void:
	AudioServer.set_bus_mute(0, true)
	var args := OS.get_cmdline_user_args()
	var order := args[0]
	var trial := args[1].to_int()
	seed(trial)
	game._rng.seed = trial
	player.weapon._rng.seed = trial
	var last := 0
	var rate := float(Engine.physics_ticks_per_second)
	var near_crypt := order.begins_with("C")
	if near_crypt:
		await _walk(4.25, 9.9)
		await _walk(4.5, -0.95)
		await _walk(5.97, -0.8)
	else:
		await _walk(0, -10.8)
	for i: int in order.length():
		if order[i] == "C":
			if not near_crypt:
				await _walk(4.55, -7.75)
				await _walk(4.52, -2.3)
				await _walk(6.46, -0.95)
			near_crypt = true
			await _light(1)
		else:
			if near_crypt:
				await _walk(4.5, -2.2)
				await _walk(4.5, -8.0)
				await _walk(0, -10.8)
			near_crypt = false
			await _light(0 if order[i] == "A" else 2)
		if not failure.is_empty():
			return
		last = ticks
		print("LIGHT ", order[i], " t=", ticks / rate)
	if near_crypt:
		await _walk(4.36, 1.95)
		await _walk(4.25, 7.94)
		await _walk(3.97, 10.12)
		await _walk(0, 11.4)
	await _walk(0, 15.6)
	if failure.is_empty() and not (game.candles_lit == 3 and game._goal.won and paused):
		failure = "no victory"
	# _light espera doce pasos después de la entrada.
	var elapsed := (ticks - last + 12) / rate
	if failure.is_empty() and (elapsed >= 10.0 or not AudioServer.is_bus_mute(0)):
		failure = "expected muted exit before the fourth bell"
	print("ROUTE ", order, " seed=", trial, " t=", ticks / rate, " after_last=", elapsed)
