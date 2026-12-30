extends "res://docs/validation/t032/compare.gd"
## Persecución de T-032 con tres veladoras y puerta abierta. Usar reloj real.


func _run() -> void:
	TranslationServer.set_locale("es")
	method = RenderingServer.get_current_rendering_method()
	print("RENDER ", method, " ", RenderingServer.get_video_adapter_name(), " ", root.size)
	if root.size != SIZE or RenderingServer.is_render_loop_enabled():
		quit(1)
		return
	await _start()
	for child: Node in game.get_node("Candles").get_children():
		(child as Candle).ignite()
	var warmup := _zombie(Vector3(0, 0.03, 7), true)
	while not game.exit_door.is_open:
		await _draw(1)
	warmup.queue_free()
	await _draw(12)
	var actors: Array[Zombie] = []
	seed(3201)
	for i: int in 10:
		var point := Vector3((i % 2 - 0.5) * 1.25, 0.04, 6.0 - 2.1 * floorf(i / 2.0))
		actors.append(_zombie(point, true))
	await _draw(3)
	var times := PackedInt64Array()
	# Con el bucle automático apagado, contamos las señales de dibujo real.
	RenderingServer.frame_post_draw.connect(_count_frame)
	var start := Time.get_ticks_usec()
	var last := start
	while last - start < DURATION_US:
		await process_frame
		RenderingServer.force_draw(true, game.player.get_process_delta_time())
		var now := Time.get_ticks_usec()
		times.append(now - last)
		last = now
	RenderingServer.frame_post_draw.disconnect(_count_frame)
	print("DRAWN ", drawn, " / ", times.size(), " LIMIT ", Engine.max_fps)
	if drawn != times.size():
		failed = true
	var alive := 0
	for actor: Zombie in actors:
		if is_instance_valid(actor) and actor.health.is_alive() and actor.is_physics_processing():
			alive += 1
	if alive != 10 or paused or game.candles_lit != 3:
		failed = true
	var csv := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	csv.store_line("frame_us")
	for interval: int in times:
		csv.store_line(str(interval))
	csv.close()
	times.sort()
	print("BENCH ", method, " active=", alive, " frames=", times.size(),
			" fps=", times.size() * 1e6 / (last - start), " p95_ms=",
			times[ceili(times.size() * 0.95) - 1] / 1000.0, " hp=", game.player.health.current)
	game.queue_free()
	for i: int in 12:
		await process_frame
	quit(1 if failed else 0)
