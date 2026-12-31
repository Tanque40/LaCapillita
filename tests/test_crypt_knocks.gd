extends GdUnitTestSuite

const GAME := preload("res://scenes/game.tscn")
const GRAVE := Vector3(5.97, 0.01, -0.8)
const AISLE := Vector3(4.1, 0.01, -0.8)

var game: Game
var knocks: CryptKnocks
var candle: Candle


func before_test() -> void:
	game = auto_free(GAME.instantiate())
	add_child(game)
	game._pause_timer.stop()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	knocks = game.crypt_knocks
	knocks.initial_delay = 0.2
	candle = game.get_node("Candles/Crypt") as Candle


func after_test() -> void:
	knocks.silence()
	get_tree().paused = false


func _visit(point: Vector3, seconds: float) -> void:
	game.player.position = point
	game.player.velocity = Vector3.ZERO
	await get_tree().create_timer(seconds).timeout


func test_leaving_cancels_both_a_pending_and_an_active_sequence() -> void:
	await _visit(GRAVE, 0.08)
	assert_bool(knocks.wait_timer.is_stopped()).is_false()
	assert_bool(knocks.sound.playing).is_false()
	await _visit(AISLE, 0.32)
	assert_bool(knocks.wait_timer.is_stopped()).is_true()
	assert_bool(knocks.sound.playing).is_false()
	await _visit(GRAVE, 0.32)
	assert_bool(knocks.sound.playing).is_true()
	assert_bool(knocks.wait_timer.is_stopped()).is_true()
	await _visit(AISLE, 0.08)
	assert_bool(knocks.sound.playing).is_false()
	await _visit(GRAVE, 0.08)
	assert_bool(knocks.sound.playing).is_false()
	await get_tree().create_timer(0.25).timeout
	assert_bool(knocks.sound.playing).is_true()
	assert_int(knocks.sound.max_polyphony).is_equal(1)


func test_only_crypt_candle_stops_an_active_sequence() -> void:
	await _visit(GRAVE, 0.32)
	for seal: WaxSeal in game.altar_seals.get_children():
		seal.shatter()
	(game.get_node("Candles/Altar") as Candle).ignite()
	(game.get_node("Candles/Loft") as Candle).ignite()
	assert_int(game.candles_lit).is_equal(2)
	assert_bool(knocks.sound.playing).is_true()
	candle.ignite()
	assert_bool(knocks.sound.playing).is_false()
	assert_bool(knocks.silenced).is_true()
	assert_bool(game.exit_door._sound.playing).is_true()
	await _visit(AISLE, 0.08)
	await _visit(GRAVE, 0.32)
	assert_bool(knocks.sound.playing or not knocks.wait_timer.is_stopped()).is_false()


func test_lighting_crypt_first_cancels_the_initial_delay() -> void:
	await _visit(GRAVE, 0.08)
	candle.ignite()
	assert_int(game.candles_lit).is_equal(1)
	assert_bool(knocks.wait_timer.is_stopped()).is_true()
	await get_tree().create_timer(0.32).timeout
	assert_bool(knocks.sound.playing).is_false()
	assert_bool(game.ambience.wind.playing).is_true()


func test_completed_sequence_waits_before_repeating() -> void:
	await _visit(GRAVE, 0.32)
	assert_bool(knocks.sound.playing).is_true()
	await get_tree().create_timer(6.8).timeout
	assert_bool(knocks.sound.playing).is_false()
	assert_float(knocks.wait_timer.time_left).is_between(8.0, 18.0)
	candle.ignite()
	assert_bool(knocks.wait_timer.is_stopped()).is_true()
