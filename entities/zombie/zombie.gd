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
## `died` y se borra del árbol al final del frame.

## Se emite una vez, al morir, justo antes de borrarse. Las oleadas (T-009)
## la escuchan para saber cuántos quedan.
signal died

@export var stats: EnemyStats
## A quién persigue. Sin objetivo, se queda quieto.
@export var target: Node3D

@export_group("Feel")
## Cuánto dura el destello al recibir un impacto. Es lo único que dice que le
## diste hasta que haya sonido y partículas (T-014).
@export var hit_flash_seconds: float = 0.12
## Material del destello. Tiene que usar las MISMAS opciones que la piel (solo
## color, sin emisión ni nada más) para que Godot reutilice el shader que ya
## compiló: con emisión, el primer impacto de la partida congelaba el juego
## ~0.8 s compilando un shader nuevo.
@export var hit_flash_material: StandardMaterial3D

@onready var health: Health = $Health
@onready var _agent: NavigationAgent3D = $NavigationAgent3D
@onready var _repath_timer: Timer = $RepathTimer
@onready var _separation_area: Area3D = $SeparationArea
@onready var _attack_area: Area3D = $AttackArea
@onready var _attack_timer: Timer = $AttackTimer
@onready var _mesh: MeshInstance3D = $MeshInstance3D
@onready var _flash_timer: Timer = $FlashTimer
@onready var _separation_radius: float = (($SeparationArea/CollisionShape3D as CollisionShape3D).shape as SphereShape3D).radius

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
	health.health_changed.connect(_on_health_changed)
	_flash_timer.wait_time = hit_flash_seconds
	_flash_timer.timeout.connect(_on_flash_timer_timeout)


func _physics_process(delta: float) -> void:
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= _gravity * delta

	var direction: Vector3 = _chase_direction()
	# La separación se suma a la persecución y el total se recorta a la
	# velocidad máxima: apartarse nunca hace al zombi más rápido.
	var horizontal: Vector3 = direction * stats.speed + _separation_push()
	horizontal = horizontal.limit_length(stats.speed)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	move_and_slide()

	if not direction.is_zero_approx():
		look_at(global_position + direction, Vector3.UP)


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
func _separation_push() -> Vector3:
	var push: Vector3 = Vector3.ZERO
	for other: Zombie in _neighbors:
		var offset: Vector3 = global_position - other.global_position
		if absf(offset.y) > 1.0:
			continue
		offset.y = 0.0
		var distance: float = offset.length()
		if distance >= _separation_radius:
			continue
		if distance < 0.001:
			# Exactamente encima: no hay dirección de huida, así que cada uno
			# elige una distinta a partir de su id, estable entre frames.
			var angle: float = float(get_instance_id() % 360) * TAU / 360.0
			offset = Vector3(cos(angle), 0.0, sin(angle))
			distance = 0.0
		push += offset.normalized() * (1.0 - distance / _separation_radius)
	return push.limit_length(1.0) * stats.separation_speed


func _on_separation_area_body_entered(body: Node3D) -> void:
	if body != self and body is Zombie:
		_neighbors.append(body as Zombie)


func _on_separation_area_body_exited(body: Node3D) -> void:
	if body is Zombie:
		_neighbors.erase(body as Zombie)


func _on_repath_timer_timeout() -> void:
	if target != null:
		_agent.target_position = target.global_position


## Golpea a la primera presa al alcance, si el enfriamiento lo permite. Lo
## llaman la entrada de una presa y el fin del enfriamiento; así, si sigue
## pegado, el siguiente golpe cae justo al terminar el AttackTimer.
func _try_attack() -> void:
	if _prey.is_empty() or not _attack_timer.is_stopped():
		return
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


## Destello al recibir daño: un material encima del normal durante
## hit_flash_seconds. Los seis perdigones de un tiro llegan en el mismo frame y
## solo reinician el mismo destello.
func is_flashing() -> bool:
	return _mesh.material_override != null


func _on_health_changed(_current_health: int, _maximum: int) -> void:
	_mesh.material_override = hit_flash_material
	_flash_timer.start()


func _on_flash_timer_timeout() -> void:
	_mesh.material_override = null


## Apaga todo lo que podría seguir actuando en lo que queda del frame (un golpe
## del AttackTimer, un paso de física) antes de avisar y borrarse.
func _on_health_died() -> void:
	set_physics_process(false)
	_attack_timer.stop()
	_prey.clear()
	_attack_area.set_deferred("monitoring", false)
	died.emit()
	queue_free()
