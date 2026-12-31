class_name Game extends Node
## Coordina las oleadas, las veladoras, el HUD y el fin de la partida.
##
## Ciclo de una oleada:
## 1. PauseTimer termina → empieza la oleada N con waves.zombie_count(N) zombis.
## 2. SpawnTimer saca uno cada waves.spawn_interval(), sin pasar de
##    waves.max_alive vivos a la vez, en un punto que el jugador no está viendo.
## 3. Cuando muere el último y no queda ninguno por salir, la oleada termina y
##    arranca PauseTimer con waves.pause_seconds.
## Al empezar cada oleada se rellena la escopeta del jugador.
## Todo por señales y timers; nada por frame.

## Empezó una oleada. El HUD (T-010) la escucha para mostrar el número.
signal wave_started(wave_number: int)
## Murió el último zombi de la oleada. Empieza la pausa.
signal wave_cleared(wave_number: int)

## Capa de física "world" (ADR-010): lo único que tapa la vista para decidir si
## un punto de aparición está oculto. Ni zombis ni jugador cuentan.
const WORLD_MASK: int = 1
## Alturas sobre el suelo que se comprueban para decidir si un zombi recién
## aparecido se vería: los pies y la cabeza. Si cualquiera se ve, se ve.
const LOOK_HEIGHTS: Array[float] = [0.3, 1.6]

@export var waves: WaveConfig
@export var zombie_scene: PackedScene

## Número de la oleada en curso; 0 antes de la primera.
var wave_number: int = 0
var candles_lit: int:
	get:
		return _goal.count()

var _goal: WinCondition
var _session: WebSession

@onready var exit_door: ExitDoor = $Chapel/ExitDoor
@onready var altar_seals: Node3D = $Chapel/AltarSeals
@onready var _altar: Candle = $Candles/Altar
@onready var _candles: Node3D = $Candles
@onready var player: Player = $Player
@onready var fourth_bell: FourthBell = $Chapel/FourthBell
@onready var crypt_knocks: CryptKnocks = $Chapel/CryptKnocks
@onready var ambience: ChapelAudio = $ChapelAudio
@onready var hud: HUD = $HUD
@onready var end_screen: EndScreen = $EndScreen
@onready var _spawn_points: Node3D = $SpawnPoints
@onready var _zombies: Node3D = $Zombies
@onready var _pause_timer: Timer = $PauseTimer
@onready var _spawn_timer: Timer = $SpawnTimer

var _left_to_spawn: int = 0
var _alive: int = 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_pause_timer.timeout.connect(_start_next_wave)
	_spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	player.health.died.connect(_on_player_died)
	end_screen.restart_requested.connect(_restart, CONNECT_DEFERRED)
	($Candles/Crypt as Candle).lit.connect(crypt_knocks.silence.unbind(1))
	_goal = WinCondition.new(_candles.get_child_count())
	exit_door.crossed.connect(_on_exit_crossed)
	for seal: WaxSeal in altar_seals.get_children():
		seal.broken.connect(_on_seal_broken)
	for child: Node in _candles.get_children():
		var candle := child as Candle
		# La cripta y el coro conservan su acceso hasta T-038 y T-039.
		if candle != _altar:
			_release_candle(candle)
		candle.lit.connect(_on_candle_lit)
	_connect_hud()
	if OS.has_feature("web"):
		_session = (preload("res://ui/web_session.tscn") as PackedScene).instantiate() as WebSession
		add_child(_session)
		_session.prepare(self)
	_start_pause(waves.first_wave_delay_seconds)


func _on_seal_broken() -> void:
	for seal: WaxSeal in altar_seals.get_children():
		if not seal.is_broken:
			return
	_release_candle(_altar)


func _release_candle(candle: Candle) -> void:
	if _goal.release_candle(candle.index):
		candle.is_protected = false


func _on_candle_lit(index: int) -> void:
	if not _goal.light(index):
		return
	hud.show_candles(candles_lit, _goal.required)
	# T-040 trasladará esta llamada a la cadena del campanario.
	if _goal.can_ring():
		_ring_bell()


func _ring_bell() -> void:
	if not _goal.ring():
		return
	ambience.clear_for_door()
	exit_door.open()
	fourth_bell.start(_candles)


func _on_exit_crossed() -> void:
	if _goal.cross(exit_door.is_open):
		_finish()


func _on_player_died() -> void:
	if _goal.lose():
		_finish()


func _finish() -> void:
	if _session != null:
		_session.finish()
	get_tree().paused = true
	fourth_bell.cancel()
	exit_door.stop_chime()
	crypt_knocks.silence()
	ambience.finish(_goal.won)
	hud.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_show_result()


func _show_result() -> void:
	if _goal.won:
		end_screen.show_victory()
	else:
		end_screen.show_defeat(wave_number)


## La señal diferida deja terminar el evento de entrada antes de retirar
## la escena. En Web se vuelve a pedir el clic de entrada.
func _restart() -> void:
	var tree: SceneTree = get_tree()
	var error: Error = tree.reload_current_scene()
	if error == OK:
		tree.paused = false
	else:
		_show_result()
		push_error("Could not reload the game scene: %s" % error_string(error))


## El HUD no conoce al jugador: la partida, que tiene a los dos de hijos, conecta
## las señales al HUD. Los valores iniciales se pasan a mano porque Health y
## Weapon no emiten en su _ready (ver components/health/health.gd).
func _connect_hud() -> void:
	player.candle_prompt_changed.connect(hud.show_candle_prompt)
	hud.show_candles(candles_lit, _goal.required)
	player.health.health_changed.connect(hud.show_health)
	player.weapon.ammo_changed.connect(hud.show_ammo)
	wave_started.connect(hud.show_wave)
	hud.show_health(player.health.current, player.health.max_health)
	hud.show_ammo(player.weapon.ammo, player.weapon.capacity)


## Zombis vivos ahora mismo.
func zombies_alive() -> int:
	return _alive


## Zombis de la oleada en curso que todavía no han salido.
func zombies_left_to_spawn() -> int:
	return _left_to_spawn


## Si el jugador vería a un zombi parado en `point` (sus pies): dentro del
## campo de visión de la cámara y sin pared de por medio.
func is_visible_to_player(point: Vector3) -> bool:
	var camera: Camera3D = player.camera
	var space: PhysicsDirectSpaceState3D = camera.get_world_3d().direct_space_state
	for height: float in LOOK_HEIGHTS:
		var spot: Vector3 = point + Vector3.UP * height
		if not camera.is_position_in_frustum(spot):
			continue
		var query := PhysicsRayQueryParameters3D.create(camera.global_position, spot, WORLD_MASK)
		if space.intersect_ray(query).is_empty():
			return true
	return false


## Elige dónde aparece el siguiente zombi. Preferencia:
## 1. Fuera de la vista y a más de waves.min_spawn_distance del jugador.
## 2. Fuera de la vista, aunque esté cerca.
## 3. Si todos se ven (no debería pasar con los puntos en los nichos), el más
##    lejano: mejor verlo aparecer lejos que encima.
func pick_spawn_point() -> Marker3D:
	var hidden_far: Array[Marker3D] = []
	var hidden_near: Array[Marker3D] = []
	var farthest: Marker3D = null
	var farthest_distance: float = -1.0
	for child: Node in _spawn_points.get_children():
		var marker: Marker3D = child as Marker3D
		if marker == null:
			continue
		var distance: float = marker.global_position.distance_to(player.global_position)
		if distance > farthest_distance:
			farthest = marker
			farthest_distance = distance
		if is_visible_to_player(marker.global_position):
			continue
		if distance >= waves.min_spawn_distance:
			hidden_far.append(marker)
		else:
			hidden_near.append(marker)
	if not hidden_far.is_empty():
		return hidden_far[_rng.randi_range(0, hidden_far.size() - 1)]
	if not hidden_near.is_empty():
		return hidden_near[_rng.randi_range(0, hidden_near.size() - 1)]
	return farthest


func _start_pause(seconds: float) -> void:
	# Timer.start() no acepta 0: sin pausa, la oleada empieza ya.
	if seconds <= 0.0:
		_start_next_wave()
	else:
		_pause_timer.start(seconds)


func _start_next_wave() -> void:
	wave_number += 1
	# No hay recarga (03-SCOPE): la escopeta se rellena entera al empezar cada
	# oleada. Sin esto, a los pocos zombis el clic ya no hace nada.
	_left_to_spawn = waves.zombie_count(wave_number)
	_spawn_timer.wait_time = waves.spawn_interval(wave_number)
	player.weapon.refill(_left_to_spawn * waves.shells_per_zombie)
	wave_started.emit(wave_number)
	_spawn_timer.start()
	_on_spawn_timer_timeout()


func _on_spawn_timer_timeout() -> void:
	if _left_to_spawn > 0 and _alive < waves.max_alive:
		_spawn_zombie()
	if _left_to_spawn == 0:
		_spawn_timer.stop()


func _spawn_zombie() -> void:
	var marker: Marker3D = pick_spawn_point()
	var zombie: Zombie = zombie_scene.instantiate()
	zombie.target = player
	# Zombies está en el origen sin rotar, así que su posición local es la
	# global. Se pone ANTES de entrar al árbol para que no pase ni un frame en
	# el origen, donde sus áreas podrían tocar a alguien.
	zombie.position = marker.global_position
	zombie.died.connect(_on_zombie_died)
	_zombies.add_child(zombie)
	_left_to_spawn -= 1
	_alive += 1


func _on_zombie_died() -> void:
	_alive -= 1
	if _goal.finished or _alive != 0 or _left_to_spawn != 0:
		return
	# La vida se recupera al terminar la oleada, antes del descanso.
	var health := player.health
	if health.is_alive() and health.current < health.max_health:
		health.reset()
	wave_cleared.emit(wave_number)
	_start_pause(waves.pause_seconds)
