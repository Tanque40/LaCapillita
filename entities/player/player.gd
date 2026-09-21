class_name Player extends CharacterBody3D
## Controlador en primera persona.
##
## Lo que se puede verificar — el recorte del cabeceo y la dirección de
## movimiento — vive en funciones separadas del input y está cubierto por
## pruebas. Lo que no se puede verificar automáticamente, que es si se SIENTE
## bien, se ajusta jugando y tocando los @export de abajo.

## Cuántos grados puede subir o bajar la cámara desde la horizontal.
## 89 y no 90: a 90 exactos la cámara puede voltearse por error de redondeo.
const PITCH_LIMIT_DEGREES: float = 89.0

@export_group("Feel")
## Velocidad máxima al caminar, en metros por segundo.
@export var speed: float = 5.0
## Radianes de giro por pixel de movimiento del ratón.
@export var mouse_sensitivity: float = 0.002
## Qué tan rápido alcanza la velocidad máxima. Más alto = más brusco.
@export var acceleration: float = 12.0

@onready var camera: Camera3D = $Camera3D

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	_capture_mouse()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			look_by(motion.relative * mouse_sensitivity)
	elif event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	elif event is InputEventMouseButton and Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
		_capture_mouse()


## Gira el cuerpo en horizontal y la cámara en vertical, en radianes.
## Separada del input a propósito: así se puede probar sin ratón.
func look_by(amount: Vector2) -> void:
	rotate_y(-amount.x)
	var limit: float = deg_to_rad(PITCH_LIMIT_DEGREES)
	camera.rotation.x = clampf(camera.rotation.x - amount.y, -limit, limit)


## Convierte el vector de entrada en una dirección de mundo relativa a hacia
## dónde mira el jugador. Pura: no lee ni modifica nada más.
func direction_from_input(input: Vector2) -> Vector3:
	var direction: Vector3 = transform.basis * Vector3(input.x, 0.0, input.y)
	direction.y = 0.0
	return direction.normalized()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var target: Vector3 = direction_from_input(input) * speed
	var step: float = acceleration * speed * delta
	velocity.x = move_toward(velocity.x, target.x, step)
	velocity.z = move_toward(velocity.z, target.z, step)

	move_and_slide()


func _capture_mouse() -> void:
	# En headless no hay ratón que capturar y la llamada ensucia el log.
	if DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
