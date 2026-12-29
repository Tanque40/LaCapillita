class_name ShotgunView extends Node3D
## La cámara y los rayos siguen bajo el control del jugador. Solo desplazamos
## la utilería según la distancia recorrida y la señal de disparo confirmado.

const STRIDE := 3.3
const RETURN_TIME := 0.46
@export var camera: Camera3D
@export var rest := Vector3(0.154, -0.167, -0.353)
@export var tilt := Vector3(3.0, 5.3, -4.0)

@onready var _steel: MeshInstance3D = $Model/Shotgun
@onready var _flare: MeshInstance3D = $Flare
var _stride := 0.0
var _weight := 0.0
var _time := 0.0
var _shot := RETURN_TIME
var _side := 1.0
var _sway := Vector2.ZERO


func _ready() -> void:
	if camera == null:
		set_physics_process(false)
		position = rest
		rotation_degrees = tilt
		return
	_pose()


func turn(amount: Vector2) -> void:
	_sway = (_sway + amount * 0.21).limit_length(0.022)


func step(speed: float, fraction: float, delta: float) -> void:
	_stride = fmod(_stride + TAU * speed * delta / STRIDE, TAU)
	_weight = move_toward(_weight, fraction, delta * 6.0)


func fire(_hits: int) -> void:
	_shot = 0.0
	_side = -_side
	_flare.position.x = _side * 0.029
	_pose()


func _physics_process(delta: float) -> void:
	visible = camera.is_current()
	_time = fmod(_time + delta * 1.7, TAU)
	_sway *= exp(-10.0 * delta)
	_shot = minf(_shot + delta, RETURN_TIME)
	_pose()


func _pose() -> void:
	var lift := smoothstep(0.0, 0.062, _shot) * (1.0 - smoothstep(0.062, 0.265, _shot))
	var settle := smoothstep(0.20, 0.29, _shot) * (1.0 - smoothstep(0.29, RETURN_TIME, _shot))
	var recoil := lift - 0.2 * settle
	var roll := sin(_stride) * _weight
	var bounce := cos(2.0 * _stride) * _weight
	# El desplazamiento óptico de T-014 no debe empujar la culata fuera de cuadro.
	position = rest + Vector3(camera.h_offset, camera.v_offset, 0.0)
	position.x += 0.014 * roll - _sway.x + _side * recoil * 0.007
	position.y += 0.0022 * sin(_time) - 0.009 * bounce + _sway.y - 0.008 * lift
	position.z += 0.005 * bounce + 0.049 * recoil
	rotation_degrees = tilt + Vector3(
		8.6 * recoil + 0.66 * bounce, 0.7 * roll, 1.6 * roll + 2.2 * _side * recoil
	)
	var heat := 1.0 - smoothstep(0.022, 0.094, _shot)
	_flare.set_instance_shader_parameter(&"heat", heat)
	_steel.set_instance_shader_parameter(&"heat", heat)
