class_name WebSession extends CanvasLayer
## Solo en Web. La primera pulsación pide permiso al navegador. El mundo
## espera la confirmación del bloqueo y que se suelte el botón de captura.

@onready var _action: Label = %Action
@onready var _document: JavaScriptObject = JavaScriptBridge.get_interface("document")
var _loading := false
var _finished := false
var _waiting := true
var _requested := false
var _held := false


func _ready() -> void:
	get_tree().paused = true


func is_loading() -> bool:
	return _loading


func prepare(game: Game) -> void:
	# El viewport raíz sobrevive a reload_current_scene, igual que el contexto WebGL.
	var root := get_tree().root
	if root.has_meta(&"web_warmed"):
		return
	_loading = true
	var shade := $Shade as ColorRect
	var tint := shade.color
	shade.color = Color(0.055, 0.008, 0.034, 1.0)
	_action.text = "WEB_LOADING"
	await WebWarmup.prepare(game)
	shade.color = tint
	_action.text = "WEB_START"
	root.set_meta(&"web_warmed", true)
	_loading = false


func _input(event: InputEvent) -> void:
	if _loading:
		return
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and key.physical_keycode == KEY_F:
			var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(
				DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN
			)
			get_viewport().set_input_as_handled()
	if _finished or not _waiting:
		return
	if event is InputEventMouseButton:
		var click := event as InputEventMouseButton
		if click.button_index != MOUSE_BUTTON_LEFT:
			return
		_held = click.pressed
		if _held:
			_requested = true
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not _finished and not _loading:
		_pause_session()


func _pause_session() -> void:
	_requested = false
	_held = false
	_waiting = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	_action.text = "WEB_RESUME"
	show()


func _process(_delta: float) -> void:
	if _loading:
		return
	# El navegador puede soltar el puntero con Esc sin entregar la tecla a Godot.
	var locked := _document.get("pointerLockElement") != null
	if not _waiting and not locked:
		_pause_session()
	elif _waiting and _requested and locked and not _held:
		_waiting = false
		_requested = false
		Input.action_release("shoot")
		hide()
		get_tree().paused = false


func finish() -> void:
	_finished = true
	set_process(false)
	hide()
