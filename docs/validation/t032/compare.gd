extends SceneTree
## T-032. Ejecutar con los argumentos del README. No modificar el renderizador
## del proyecto. Las capturas y las mediciones se hacen en procesos distintos.

const GAME := preload("res://scenes/game.tscn")
const SIZE := Vector2i(1280, 720)
const OUT := "res://docs/validation/t032/"
const DURATION_US := 6_000_000
var game: Game
var method: String
var failed := false
var pilot := false
var drawn := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	method = RenderingServer.get_current_rendering_method()
	TranslationServer.set_locale("es")
	print("RENDER ", method, " ", RenderingServer.get_video_adapter_name(), " ", root.size)
	if root.size != SIZE or RenderingServer.is_render_loop_enabled():
		push_error("Use --resolution 1280x720 --disable-render-loop")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if args.size() == 1 and args[0] in ["capture", "pilot"]:
		pilot = args[0] == "pilot"
		if pilot and method != "gl_compatibility":
			push_error("The pilot requires Compatibility")
			quit(1)
			return
		await _capture()
	elif args.size() == 2 and args[0] == "bench" and args[1].is_valid_int():
		await _bench(args[1].to_int())
	else:
		push_error("Select capture or bench <trial>")
		failed = true
	paused = false
	if is_instance_valid(game):
		# El dispositivo de audio sigue el reloj real incluso con --fixed-fps.
		for i: int in 8:
			OS.delay_msec(12)
			await process_frame
		for sound: Node in game.find_children("*", "AudioStreamPlayer", true, false):
			(sound as AudioStreamPlayer).stop()
		for i: int in 15:
			OS.delay_msec(12)
			await process_frame
		game.queue_free()
	for i: int in 12:
		await process_frame
	quit(1 if failed else 0)


func _start() -> void:
	seed(3219)
	game = GAME.instantiate() as Game
	root.add_child(game)
	(game.get_node("PauseTimer") as Timer).stop()
	game.player.weapon._rng.seed = 32
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	game.player.health.max_health = 10000
	game.player.health.reset()
	await _draw(10)


func _draw(frames: int) -> void:
	for i: int in frames:
		await process_frame
		RenderingServer.force_draw(true, 1.0 / 60.0)


func _zombie(point: Vector3, chase: bool) -> Zombie:
	var actor := game.zombie_scene.instantiate() as Zombie
	actor.position = point
	actor.rotation.y = PI
	if chase:
		actor.target = game.player
	(game.get_node("Zombies") as Node3D).add_child(actor)
	(actor.get_node("ImpactBurst") as ImpactBurst)._rng.seed = 32
	return actor


func _save(label: String) -> void:
	var image := root.get_texture().get_image()
	var prefix := "pilot" if pilot else method
	if image.get_size() != SIZE or image.save_png(OUT + prefix + "_" + label + ".png") != OK:
		push_error("Capture failed: " + label)
		failed = true
	print("VIEW ", label, " ", game.player.camera.global_transform)


func _view(label: String, eye: Vector3, target: Vector3, fov: float = 75.0) -> void:
	var player := game.player
	player.position = eye - Vector3.UP * 1.6
	player.camera.look_at(target)
	player.camera.fov = fov
	await _draw(4)
	_save(label)


## Ensayo de color en memoria. Cargar los materiales de la escena antes de
## modificar sus recursos. Este proceso termina sin guardar escenas ni shaders.
func _adjust_preview() -> void:
	var sun := game.get_node("Chapel/Sun") as DirectionalLight3D
	var world := game.get_node("Chapel/WorldEnvironment") as WorldEnvironment
	world.environment.ambient_light_energy = 0.54
	sun.light_energy = 1.30
	var flare := load("res://entities/player/shotgun/flare.gdshader") as Shader
	flare.code = flare.code.replace("ALPHA = heat *", "ALPHA = 1.0; ALBEDO *= heat *")
	for path: String in ["assets/chapel/limewash", "assets/chapel/pigment",
			"entities/player/shotgun/finish", "entities/candle/enamel", "entities/zombie/farmhand"]:
		var material := load("res://" + path + ".gdshader") as Shader
		var end := material.code.rfind("}")
		material.code = material.code.left(end) + """
	ALBEDO = sqrt(max(ALBEDO, vec3(0.0)));
	EMISSION = sqrt(max(EMISSION, vec3(0.0)));
}"""


func _capture() -> void:
	await _start()
	if pilot:
		_adjust_preview()
	var player := game.player
	player.set_physics_process(false)
	player._shotgun.set_physics_process(false)
	player.health.max_health = 100
	player.health.reset()
	var actor := _zombie(Vector3(-1.2, 0.03, 8.1), false)
	await _draw(5)
	actor._motion.pause()
	for state: String in ["off", "on"]:
		if state == "on":
			for child: Node in game.get_node("Candles").get_children():
				(child as Candle).ignite()
			await _draw(133)
		await _view("entry_" + state, Vector3(0, 1.6, 11.5), Vector3(0, 1.35, -11.83))
		await _view("loft_" + state, Vector3(2.6, 5.1, 10.0), Vector3(2.6, 5.35, 7))
		await _view("crypt_" + state, Vector3(6.10, 1.6, -0.95), Vector3(7.4, 1.04, -0.95))
		await _view("altar_" + state, Vector3(0, 1.6, -10.48), Vector3(0, 1.44, -11.83))
		await _view("exit_" + state, Vector3(0, 1.6, 9.4), Vector3(0, 1.84, 14.25))
	if not game.exit_door.is_open or game.candles_lit != 3:
		push_error("Door failed to open")
		failed = true
	actor.position = Vector3(0, 0.01, 7.47)
	actor._motion.play(&"Idle")
	await _view("eyes", Vector3(0, 1.6, 9.7), Vector3(0, 1.467, 7.47), 26.0)
	player._shotgun.set_physics_process(true)
	var fired := player.weapon.try_fire()
	await _draw(3)
	_save("impact")
	print("SHOT ", fired, " HP ", actor.health.current, " AMMO ", player.weapon.ammo)
	if not fired or actor.health.current != 8:
		failed = true
	actor.queue_free()
	player.camera.fov = 75.0
	player.camera.rotation = Vector3.ZERO
	player.rotation.y = PI
	player.position = Vector3(0, 0.03, 12.5)
	player.set_physics_process(true)
	Input.action_press("move_forward")
	await _draw(60)
	Input.action_release("move_forward")
	print("EXIT ", game.exit_door.is_open, " VICTORY ", game.end_screen.visible and paused)
	if not game.end_screen.visible or not paused:
		failed = true


func _bench(trial: int) -> void:
	await _start()
	# Activar antes de medir los materiales del personaje y la animación.
	var warmup := _zombie(Vector3(0, 0.03, 7), true)
	await _draw(120)
	warmup.queue_free()
	await _draw(8)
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
		if is_instance_valid(actor) and actor.health.is_alive():
			alive += 1
	if alive != 10 or paused:
		failed = true
	var csv := FileAccess.open(OUT + method + "_%d.csv" % trial, FileAccess.WRITE)
	csv.store_line("frame_us")
	for interval: int in times:
		csv.store_line(str(interval))
	csv.close()
	times.sort()
	print("BENCH ", method, " trial=", trial, " active=", alive, " frames=", times.size(),
			" fps=", times.size() * 1e6 / (last - start), " p95_ms=",
			times[ceili(times.size() * 0.95) - 1] / 1000.0, " hp=", game.player.health.current)


func _count_frame() -> void:
	drawn += 1
