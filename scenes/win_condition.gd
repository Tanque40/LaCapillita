class_name WinCondition extends RefCounted
## Encender la última veladora desbloquea la puerta. Solo cruzarla da la victoria.

var required: int
var won: bool = false
var _lit: Dictionary[int, bool] = {}


func _init(total: int) -> void:
	required = total


func light(index: int) -> void:
	_lit[index] = true


func count() -> int:
	return _lit.size()


func can_open() -> bool:
	return required > 0 and count() == required


func cross(door_open: bool) -> void:
	if can_open() and door_open:
		won = true
