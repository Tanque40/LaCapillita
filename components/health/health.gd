class_name Health extends Node
## Vida de una entidad. Se cuelga como hijo de cualquier cosa que pueda morir:
## el jugador y los zombis usan este mismo componente sin heredar de nada.
##
## Esto es composición sobre herencia (CLAUDE.md §5b). No existe una clase base
## "cosa con vida"; existe un nodo que se enchufa a lo que sea.

## Se emite en cada cambio, incluido el que llega a cero.
signal health_changed(current_health: int, maximum: int)
## Se emite UNA sola vez por vida, cuando llega a cero.
signal died
## Daño no letal. Un golpe sin punto de contacto se interpreta como frontal.
signal wounded(world_point: Vector3)
## Incluye el golpe final. Restaurar vida no produce un impacto.
signal damaged(world_point: Vector3, lethal: bool)

@export var max_health: int = 10

var current: int = 0

var _has_died: bool = false


func _ready() -> void:
	_restore()


## Vuelve a dejar la vida al máximo y permite volver a morir. Lo necesita el
## reinicio de partida (T-011).
func reset() -> void:
	_restore()
	health_changed.emit(current, max_health)


func is_alive() -> bool:
	return not _has_died


## Resta daño. Ignora cantidades no positivas y nunca baja de cero.
## Después de morir no acepta más daño, así que `died` no se puede emitir dos
## veces aunque lleguen dos golpes letales en el mismo frame.
func apply_damage(amount: int, world_point: Vector3 = Vector3.INF) -> void:
	if amount <= 0 or _has_died:
		return

	current = maxi(current - amount, 0)
	health_changed.emit(current, max_health)

	_has_died = current == 0
	damaged.emit(world_point, _has_died)
	if _has_died:
		died.emit()
	else:
		wounded.emit(world_point)


# _ready() NO emite health_changed a propósito: en Godot el _ready de un hijo
# corre ANTES que el del padre, así que quien fuera a escuchar todavía no se ha
# conectado y la señal se perdería. Quien necesite el valor inicial lo lee de
# `current` al conectarse.
func _restore() -> void:
	current = maxi(max_health, 1)
	_has_died = false
