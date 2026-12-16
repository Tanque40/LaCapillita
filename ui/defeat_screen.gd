class_name DefeatScreen extends Control
## Sigue recibiendo entradas con el juego en pausa. Tanto la tecla como el
## botón pasan por la misma guarda para solicitar un solo reinicio.

signal restart_requested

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
	_wave.text = tr("UI_DEFEAT_WAVE") % [wave_number]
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
