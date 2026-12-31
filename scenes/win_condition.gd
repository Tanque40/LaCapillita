class_name WinCondition extends RefCounted
## Cada partida tiene sus propias veladoras. Solo cruzar tras el repique da la victoria.

enum CandleState { PROTECTED, RELEASED, LIT }
enum Phase { RITUALS, RUNG, WON, LOST }

var required: int:
	get:
		return _candles.size()
var won: bool:
	get:
		return _phase == Phase.WON
var finished: bool:
	get:
		return won or _phase == Phase.LOST

var _candles: Dictionary[int, CandleState] = {}
var _lit_count: int = 0
var _phase: Phase = Phase.RITUALS


func _init(total: int) -> void:
	# Los identificadores de Candles en game.tscn empiezan en 1.
	for index: int in range(1, total + 1):
		_candles[index] = CandleState.PROTECTED


func release_candle(index: int) -> bool:
	if _phase != Phase.RITUALS or _candles.get(index) != CandleState.PROTECTED:
		return false
	_candles[index] = CandleState.RELEASED
	return true


func light(index: int) -> bool:
	if _phase != Phase.RITUALS or _candles.get(index) != CandleState.RELEASED:
		return false
	_candles[index] = CandleState.LIT
	_lit_count += 1
	return true


func count() -> int:
	return _lit_count


func can_ring() -> bool:
	return _phase == Phase.RITUALS and required > 0 and count() == required


func ring() -> bool:
	if not can_ring():
		return false
	_phase = Phase.RUNG
	return true


func can_open() -> bool:
	return _phase == Phase.RUNG


func cross(door_open: bool) -> bool:
	if not can_open() or not door_open:
		return false
	_phase = Phase.WON
	return true


func lose() -> bool:
	if finished:
		return false
	_phase = Phase.LOST
	return true
