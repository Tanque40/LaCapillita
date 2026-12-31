class_name Player extends CharacterBody3D
## Controlador en primera persona.
##
## Lo que se puede verificar — el recorte del cabeceo, la dirección de
## movimiento y la curva de aceleración — vive en funciones separadas del input
## y está cubierto por pruebas. Lo que no se puede verificar automáticamente,
## que es si se SIENTE bien, se ajusta jugando y tocando los @export de abajo.

signal candle_prompt_changed(available: bool)

## Cuántos grados puede subir o bajar la cámara desde la horizontal.
## 89 y no 90: a 90 exactos la cámara puede voltearse por error de redondeo.
const PITCH_LIMIT_DEGREES: float = 89.0

@export_group("Feel")
## Velocidad máxima al caminar, en metros por segundo.
@export var speed: float = 5.0
## Radianes de giro por pixel de movimiento del ratón.
@export var mouse_sensitivity: float = 0.002
## Cuántos m/s ganas por segundo al arrancar. speed/acceleration = segundos
## hasta la velocidad máxima. 50 con speed 5 son 0.1 s: seco y responsivo.
@export var acceleration: float = 50.0
## Cuántos m/s pierdes por segundo al soltar las teclas. Más alto que
## acceleration hace que frenes antes de lo que arrancas, y eso se siente
## preciso en vez de resbaloso.
@export var deceleration: float = 60.0

@onready var camera: Camera3D = $Camera3D
@onready var weapon: Weapon = $Weapon
@onready var health: Health = $Health
@onready var _shotgun: ShotgunView = $Camera3D/ShotgunView
@onready var _interaction_ray: RayCast3D = $Camera3D/InteractionRay

var _capture_click := false
var _interact_requested: bool = false
var _can_light: bool = false
var _reach: float
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	# Un mismo rayo conserva los obstáculos para ambos tipos de interacción.
	_reach = _interaction_ray.target_position.length()
	_interaction_ray.target_position = Vector3.FORWARD * weapon.stats.range_meters
	if not OS.has_feature("web"):
		_capture_mouse()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			look_by(motion.relative * mouse_sensitivity)
	elif event.is_action_pressed("interact"):
		_interact_requested = true
	elif event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	elif event is InputEventMouseButton:
		var click := event as InputEventMouseButton
		if click.button_index != MOUSE_BUTTON_LEFT:
			return
		if not click.pressed:
			_capture_click = false
		elif Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not OS.has_feature("web"):
			_capture_click = true
			_capture_mouse()


## Gira el cuerpo en horizontal y la cámara en vertical, en radianes.
## Separada del input a propósito: así se puede probar sin ratón.
func look_by(amount: Vector2) -> void:
	_shotgun.turn(amount)
	rotate_y(-amount.x)
	var limit: float = deg_to_rad(PITCH_LIMIT_DEGREES)
	camera.rotation.x = clampf(camera.rotation.x - amount.y, -limit, limit)


## Convierte el vector de entrada en una dirección de mundo relativa a hacia
## dónde mira el jugador. Pura: no lee ni modifica nada más.
func direction_from_input(input: Vector2) -> Vector3:
	var direction: Vector3 = transform.basis * Vector3(input.x, 0.0, input.y)
	direction.y = 0.0
	return direction.normalized()


## Acerca la velocidad horizontal a la deseada tratando la velocidad como un
## VECTOR, no eje por eje.
##
## Eje por eje parece equivalente y no lo es: si aplicas el mismo paso a X y a
## Z por separado, moverte en diagonal respecto a los ejes del mundo te acelera
## hasta un 41% más rápido que moverte alineado con uno. El resultado es que el
## juego cambia de agarre según hacia dónde estés mirando, que es justo lo que
## se sentía mal. La prueba `test_acceleration_does_not_depend_on_facing` existe
## para que esto no vuelva a colarse.
static func approach_velocity(
	current: Vector3, target: Vector3, accel: float, decel: float, delta: float
) -> Vector3:
	var rate: float = accel if not target.is_zero_approx() else decel
	return current.move_toward(target, rate * delta)


func _physics_process(delta: float) -> void:
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= _gravity * delta

	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var target: Vector3 = direction_from_input(input) * speed
	var horizontal: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var result: Vector3 = approach_velocity(horizontal, target, acceleration, deceleration, delta)
	velocity.x = result.x
	velocity.z = result.z

	move_and_slide()
	var motion := get_real_velocity()
	var pace := Vector2(motion.x, motion.z).length()
	_shotgun.step(pace, clampf(pace / speed, 0.0, 1.0) if speed > 0.0 else 0.0, delta)
	_check_interaction()


func _focused_candle(candle: Candle) -> Candle:
	if candle == null or candle.is_protected or candle.is_lit:
		return null
	if not candle.requires_shot:
		var hit: Vector3 = _interaction_ray.get_collision_point()
		if camera.global_position.distance_to(hit) > _reach:
			return null
	return candle


func _check_interaction() -> void:
	# Consultar la mira antes del disparo, por si desaparece un obstáculo.
	_interaction_ray.force_raycast_update()
	var target := _interaction_ray.get_collider()
	var candle := _focused_candle(target as Candle)
	var empty: bool = weapon.ammo == 0
	var fired: bool = not _capture_click and Input.is_action_pressed("shoot") and weapon.try_fire()
	# La chispa solo vale con un clic nuevo en vacío y respeta el primer obstáculo.
	var spark := empty and not _capture_click and Input.is_action_just_pressed("shoot")
	if target is WaxSeal and (fired or spark):
		(target as WaxSeal).shatter()
	elif candle != null:
		if candle.requires_shot and (fired or spark):
			candle.ignite()
		elif not candle.requires_shot and _interact_requested:
			candle.ignite()
	_interact_requested = false
	# Solo las veladoras de mano anuncian E. La colgante no revela la acción.
	var available: bool = candle != null and not candle.requires_shot and not candle.is_lit
	if available != _can_light:
		_can_light = available
		candle_prompt_changed.emit(available)


func _capture_mouse() -> void:
	# En headless no hay ratón que capturar y la llamada ensucia el log.
	if DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
