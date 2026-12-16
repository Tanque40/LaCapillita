class_name HUD extends Control
## Vida, munición, número de oleada, veladoras y mira.
##
## No conoce al jugador ni a la partida: expone métodos y quien los monta
## (Game) los conecta a las señales de Health, Weapon y la propia partida. Así
## se actualiza solo cuando algo cambia, nunca leyendo valores cada frame.
##
## El texto sale de claves HUD_* con formato, así que se traduce aquí con tr()
## y los Label tienen la traducción automática apagada: si no, Godot intentaría
## traducir "Vida 75" como si fuera una clave.

@onready var _health_label: Label = $HealthLabel
@onready var _ammo_label: Label = $AmmoLabel
@onready var _wave_label: Label = $WaveLabel
@onready var _candle_label: Label = $CandleLabel
@onready var _candle_prompt: Label = $CandlePrompt
@onready var _escape_message: Label = $EscapeMessage


func _ready() -> void:
	# Antes de la oleada 1 no hay número que mostrar.
	_wave_label.hide()


func show_health(current_health: int, _maximum: int) -> void:
	_health_label.text = tr("HUD_HEALTH") % [current_health]


func show_ammo(current: int, maximum: int) -> void:
	_ammo_label.text = tr("HUD_AMMO") % [current, maximum]


func show_wave(wave_number: int) -> void:
	_wave_label.text = tr("HUD_WAVE") % [wave_number]
	_wave_label.show()


func show_candles(current: int, total: int) -> void:
	_candle_label.text = tr("HUD_CANDLES") % [current, total]
	_escape_message.visible = total > 0 and current == total


func show_candle_prompt(available: bool) -> void:
	_candle_prompt.visible = available


func show_loft_hint() -> void:
	_candle_label.text += "\n" + tr("HUD_LOFT_HINT")


func show_exit() -> void:
	_candle_label.text = tr("HUD_EXIT")
