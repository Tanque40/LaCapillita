class_name EndScreen extends Control
## Sigue recibiendo entradas con el juego en pausa. Tanto la tecla como el
## botón pasan por la misma guarda para solicitar un solo reinicio.

signal restart_requested

const VICTORY := preload("res://ui/victory_emblem.svg")
const DEFEAT := preload("res://ui/defeat_emblem.svg")

@onready var _title: Label = %Title
@onready var _action: Label = %Action
@onready var _emblem: TextureRect = %Emblem
@onready var _backdrop: ColorRect = %Backdrop
@onready var _wave: Label = %Wave
@onready var _retry: Button = %Retry
@onready var _key_label: Label = %Key


func _ready() -> void:
	_key_label.hide()
	for event: InputEvent in InputMap.action_get_events(&"restart"):
		if event is InputEventKey:
			var key := event as InputEventKey
			var code: Key = key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode
			_key_label.text = OS.get_keycode_string(code)
			_key_label.show()
			break
	_retry.pressed.connect(_request_restart)


func show_defeat(wave_number: int) -> void:
	_show_result(false, tr("UI_DEFEAT_WAVE") % [wave_number])


func show_victory() -> void:
	_show_result(true, tr("UI_VICTORY_RESULT"))


func _show_result(won: bool, subtitle: String) -> void:
	(_backdrop.material as ShaderMaterial).set_shader_parameter("victory", won)
	_title.text = "UI_VICTORY" if won else "UI_DEFEAT"
	_action.text = "UI_PLAY_AGAIN" if won else "UI_RETRY"
	_emblem.texture = VICTORY if won else DEFEAT
	_wave.text = subtitle
	_retry.disabled = false
	show()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"restart"):
		get_viewport().set_input_as_handled()
		_request_restart()


func _request_restart() -> void:
	if _retry.disabled:
		return
	_retry.disabled = true
	restart_requested.emit()
