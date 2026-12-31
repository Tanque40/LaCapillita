class_name Zombie extends CharacterBody3D
## Persigue a su objetivo por la malla de navegación de la capilla.
##
## Reparto de trabajo, que es lo que hace que diez a la vez sigan siendo baratos:
## - El Timer decide CUÁNDO se recalcula la ruta (cada stats.repath_seconds).
## - _physics_process solo SIGUE la ruta ya calculada: pide el siguiente punto
##   al NavigationAgent3D y camina hacia él. No pide rutas nuevas.
##
## El objetivo se inyecta desde fuera (`target`), nunca se busca en el árbol:
## quien crea al zombi sabe a quién debe perseguir (CLAUDE.md §5a).
##
## Dos ajustes del NavigationAgent3D (en la escena) que costaron encontrar:
## - `path_height_offset = 0.2`: la navmesh horneada queda ~0.2 m sobre el
##   suelo, y el agente mide en 3D la distancia a cada punto de la ruta. Sin
##   restar esa altura, el zombi nunca "llega" a ningún punto; arriba de la
##   rampa 1 de la torre se quedaba oscilando para siempre.
## - `path_desired_distance = 0.25`, no 0.5: con 0.5 da por alcanzado cada
##   punto demasiado pronto, recorta esquinas y se empotra en los marcos.
## `test_a_horde_reaches_the_loft` y `test_climbs_the_tower_to_the_loft`
## los vigilan.
##
## Los zombis no chocan entre ellos (capa "enemies", máscara world + player):
## en los pasos estrechos de la torre se taponaban empujándose. A cambio, cada
## uno se aparta suavemente de los que tiene encima (`_separation_push`); sin
## eso acababan los diez fundidos en el mismo punto y parecían uno solo.
##
## Golpea a lo que entre en su AttackArea (máscara "player") y tenga vida: un
## golpe al tocarlo y otro cada stats.attack_cooldown_seconds mientras siga al
## alcance. Todo por señales del Area3D y del AttackTimer, nada por frame.
##
## Al morir deja de perseguir y de pegar en ese mismo instante, avisa con
## `died` y deja terminar la caída antes de retirar el modelo.

## La oleada registra la baja una sola vez, al empezar la caída.
signal died

## El ángulo áureo reparte las preferencias sin repetir parejas izquierda/derecha.
const GOLDEN_ANGLE: float = 2.39996323
## Distancia cubierta por un ciclo completo de dos pasos en el GLB.
const STRIDE_METERS: float = 2.0
const WORLD_MASK: int = 1
const FLAT_FLOOR_MIN_Y: float = 0.99

@export var stats: EnemyStats
## A quién persigue. Sin objetivo, se queda quieto.
@export var target: Node3D

## Franja central de la cápsula en metros. Los impactos a los lados
## hacen girar el hombro correspondiente.
const CENTER_HALF_WIDTH: float = 0.09

@onready var health: Health = $Health
@onready var _agent: NavigationAgent3D = $NavigationAgent3D
@onready var _repath_timer: Timer = $RepathTimer
@onready var _separation_area: Area3D = $SeparationArea
@onready var _attack_area: Area3D = $AttackArea
@onready var _attack_timer: Timer = $AttackTimer
@onready var _reaction: HitReaction = $Model/Harvest/Skeleton3D/HitReaction
@onready var _motion: AnimationPlayer = $Model/AnimationPlayer
@onready var _sensor: CollisionShape3D = $SeparationArea/CollisionShape3D

const SCUFFS := [preload("res://assets/audio/chapel/drag1.wav"), preload("res://assets/audio/chapel/drag2.wav")]
@onready var _foot: AudioStreamPlayer3D = $Foot
var _last_foot := -1
var _walking: bool = false
var _speed: float
var _side: float
var _room: float = 0.0
var _desired_room: float = 0.0
var _tight_spacing: float

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
## Otros zombis dentro del área de separación. Se mantiene con las señales del
## Area3D en vez de buscar en el árbol cada frame.
var _neighbors: Array[Zombie] = []
## Vidas al alcance del golpe, en el orden en que entraron.
var _prey: Array[Health] = []


func _ready() -> void:
	# Health ya corrió su _ready con el valor por defecto (el hijo va antes que
	# el padre), así que se le pasa la vida del .tres y se reinicia.
	health.max_health = stats.max_health
	health.reset()
	_motion.get_animation(&"Idle").loop_mode = Animation.LOOP_LINEAR
	_motion.get_animation(&"Walk").loop_mode = Animation.LOOP_LINEAR
	_motion.animation_finished.connect(_on_motion_finished)
	_locomotion(0.0)

	# Al nacer basta el índice entre hermanos. Se guarda el resultado para
	# que eliminar un vecino no cambie de lado a los demás.
	_speed = maxf(0.0, stats.speed + randf_range(-stats.speed_variation, stats.speed_variation))
	_side = cos(get_index() * GOLDEN_ANGLE)
	_tight_spacing = (_sensor.shape as SphereShape3D).radius
	# La forma original es compartida por todas las instancias.
	var sensor_shape := SphereShape3D.new()
	sensor_shape.radius = stats.open_spacing
	_sensor.shape = sensor_shape

	# El sondeo de espacio libre debe consultar el mundo durante la física.
	_repath_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	_repath_timer.wait_time = stats.repath_seconds
	_repath_timer.timeout.connect(_on_repath_timer_timeout)
	_repath_timer.start()
	_on_repath_timer_timeout()

	_separation_area.body_entered.connect(_on_separation_area_body_entered)
	_separation_area.body_exited.connect(_on_separation_area_body_exited)

	_attack_timer.wait_time = stats.attack_cooldown_seconds
	_attack_timer.timeout.connect(_try_attack)
	_attack_area.body_entered.connect(_on_attack_area_body_entered)
	_attack_area.body_exited.connect(_on_attack_area_body_exited)

	health.died.connect(_on_health_died)
	health.wounded.connect(_on_wounded)
	health.damaged.connect(($ImpactBurst as ImpactBurst).burst)


func _physics_process(delta: float) -> void:
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= _gravity * delta

	# Suavizar la transición entre el paso estrecho y la zona abierta.
	_room = move_toward(_room, _desired_room, delta / stats.repath_seconds)
	var direction: Vector3 = _chase_direction()
	# La separación se suma a la persecución y el total se recorta a la
	# velocidad máxima: apartarse nunca hace al zombi más rápido.
	var horizontal: Vector3 = direction * _speed + _separation_push(direction)
	horizontal = horizontal.limit_length(_speed)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	move_and_slide()

	if not direction.is_zero_approx():
		look_at(global_position + direction, Vector3.UP)
	var travel := get_position_delta()
	_locomotion(Vector2(travel.x, travel.z).length() / delta)
	_footfall()


func _footfall() -> void:
	if _motion.current_animation != &"Walk" or not is_on_floor():
		_last_foot = -1
		return
	# Dos apoyos por ciclo, conservando el desfase de cada campesino.
	var foot := int(_motion.current_animation_position >= _motion.current_animation_length * 0.5)
	if _last_foot != -1 and _last_foot != foot and target != null \
			and global_position.distance_squared_to(target.global_position) < _foot.max_distance ** 2:
		_foot.stream = SCUFFS[foot]
		_foot.pitch_scale = 0.91 + 0.036 * (get_index() % 6)
		_foot.play()
	_last_foot = foot


## El desplazamiento lo gobierna el agente. El clip solo mueve el esqueleto.
func _locomotion(speed: float) -> void:
	_reaction.walking = speed > 0.24
	if _motion.current_animation in [&"Attack", &"Death"]:
		return
	# Histéresis para evitar alternar clips cuando empujan los vecinos.
	_walking = speed > (0.08 if _walking else 0.24)
	var clip: StringName = &"Walk" if _walking else &"Idle"
	if _motion.current_animation != clip:
		_motion.play(clip, 0.12)
		var phase := fposmod(get_index() * GOLDEN_ANGLE, TAU) / TAU
		_motion.seek(phase * _motion.current_animation_length)
	_motion.speed_scale = speed * _motion.current_animation_length / STRIDE_METERS if _walking else 1.0


func _play_once(clip: StringName) -> void:
	_motion.speed_scale = 1.0
	_motion.play(clip, 0.06)


func _on_motion_finished(clip: StringName) -> void:
	if clip == &"Death":
		queue_free()


## Dirección horizontal hacia el siguiente punto de la ruta, o cero si no hay
## objetivo o ya llegó. Horizontal a propósito: en las rampas de la torre la
## altura la resuelve move_and_slide pegándose al suelo, no el zombi.
func _chase_direction() -> Vector3:
	if target == null or _agent.is_navigation_finished():
		return Vector3.ZERO
	var next_point: Vector3 = _agent.get_next_path_position()
	var direction: Vector3 = next_point - global_position
	direction.y = 0.0
	return direction.normalized()


## Empuje horizontal para alejarse de los vecinos: más fuerte cuanto más cerca,
## nulo en el borde del área. Solo cuenta a los que están a una altura parecida,
## para que un zombi en el coro no aparte a otro que pasa por debajo.
func _separation_push(direction: Vector3) -> Vector3:
	var spacing: float = lerpf(_tight_spacing, stats.open_spacing, _room)
	var push: Vector3 = Vector3.ZERO
	var crowding: float = 0.0
	for other: Zombie in _neighbors:
		var offset: Vector3 = global_position - other.global_position
		if absf(offset.y) > 1.0:
			continue
		offset.y = 0.0
		var distance: float = offset.length()
		if distance >= spacing:
			continue
		if distance < 0.001:
			# Exactamente encima: no hay dirección de huida, así que cada uno
			# elige una distinta a partir de su id, estable entre frames.
			var angle: float = float(get_instance_id() % 360) * TAU / 360.0
			offset = Vector3(cos(angle), 0.0, sin(angle))
			distance = 0.0
		var weight: float = 1.0 - distance / spacing
		push += offset.normalized() * weight
		crowding = maxf(crowding, weight)
	# Solo se desvía si hay vecinos. Al abrirse la fila se apaga el empuje
	# lateral, y al detenerse permanece la separación normal de contacto.
	var lateral: Vector3 = direction.cross(Vector3.UP) * _side * stats.spread_speed
	return push.limit_length(1.0) * stats.separation_speed + lateral * _room * sqrt(crowding)


## Comprobar el lado elegido a la altura de la cintura. Si hay una pared
## en ese lado o se está en una rampa, mantener la separación de T-006.
func _side_clearance() -> float:
	if stats.open_spacing <= _tight_spacing or _neighbors.is_empty():
		return 0.0
	if not is_on_floor() or get_floor_normal().y < FLAT_FLOOR_MIN_Y:
		return 0.0
	var forward: Vector3 = -global_basis.z
	var origin: Vector3 = _sensor.global_position
	var side: Vector3 = forward.cross(Vector3.UP) * signf(_side)
	var end: Vector3 = origin + side * stats.open_spacing
	var ray := PhysicsRayQueryParameters3D.create(origin, end, WORLD_MASK)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty():
		return 1.0
	var point: Vector3 = hit.position
	return smoothstep(_tight_spacing, stats.open_spacing, origin.distance_to(point))


func _on_separation_area_body_entered(body: Node3D) -> void:
	if body != self and body is Zombie:
		_neighbors.append(body as Zombie)


func _on_separation_area_body_exited(body: Node3D) -> void:
	if body is Zombie:
		_neighbors.erase(body as Zombie)


func _on_repath_timer_timeout() -> void:
	if target != null:
		_agent.target_position = target.global_position
		_desired_room = _side_clearance()


## Golpea a la primera presa al alcance, si el enfriamiento lo permite. Lo
## llaman la entrada de una presa y el fin del enfriamiento; así, si sigue
## pegado, el siguiente golpe cae justo al terminar el AttackTimer.
func _try_attack() -> void:
	if not health.is_alive() or _prey.is_empty() or not _attack_timer.is_stopped():
		return
	_play_once(&"Attack")
	_prey[0].apply_damage(stats.attack_damage)
	_attack_timer.start()


func _on_attack_area_body_entered(body: Node3D) -> void:
	# Weapon.health_of busca el componente por tipo; se reutiliza en vez de
	# duplicarlo. Si aparece un tercer usuario, conviene moverlo a Health.
	var prey: Health = Weapon.health_of(body)
	if prey != null and not _prey.has(prey):
		_prey.append(prey)
		_try_attack()


func _on_attack_area_body_exited(body: Node3D) -> void:
	var prey: Health = Weapon.health_of(body)
	if prey != null:
		_prey.erase(prey)


func _on_wounded(world_point: Vector3) -> void:
	var side := to_local(world_point).x if world_point.is_finite() else 0.0
	var clip: StringName = &"Hit"
	if side > CENTER_HALF_WIDTH:
		clip = &"HitLeft"
	elif side < -CENTER_HALF_WIDTH:
		clip = &"HitRight"
	_reaction.play(_motion.get_animation(clip))


## El cadáver ya no puede recibir disparos, bloquear al jugador ni separar
## vecinos. Las formas cambian de manera diferida durante una consulta física.
func _on_health_died() -> void:
	set_physics_process(false)
	velocity = Vector3.ZERO
	_repath_timer.stop()
	_attack_timer.stop()
	_prey.clear()
	_neighbors.clear()
	_attack_area.set_deferred("monitoring", false)
	_separation_area.set_deferred("monitoring", false)
	($CollisionShape3D as CollisionShape3D).set_deferred("disabled", true)
	_foot.stop()
	_reaction.stop()
	_play_once(&"Death")
	died.emit()
