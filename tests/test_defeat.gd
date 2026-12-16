## T-011. El reinicio completo se prueba aparte para no recargar el propio
## ejecutor de GdUnit cuando se reemplaza la escena principal.
extends GdUnitTestSuite

const GAME: PackedScene = preload("res://scenes/game.tscn")
const SCREEN: PackedScene = preload("res://ui/defeat_screen.tscn")

var _previous_locale: String


func before_test() -> void:
	_previous_locale = TranslationServer.get_locale()


func after_test() -> void:
	get_tree().paused = false
	TranslationServer.set_locale(_previous_locale)


func test_only_lethal_damage_pauses_the_game_and_replaces_the_hud() -> void:
	var game: Game = auto_free(GAME.instantiate())
	add_child(game)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	game.wave_number = 7
	game.player.health.apply_damage(game.player.health.current - 1)
	assert_bool(get_tree().paused).is_false()
	assert_bool(game.hud.visible).is_true()
	assert_bool(game.defeat_screen.visible).is_false()

	game.player.health.apply_damage(1)
	assert_bool(get_tree().paused).is_true()
	assert_bool(game.player.can_process()).is_false()
	assert_bool(game.get_node("SpawnTimer").can_process()).is_false()
	assert_bool(game.get_node("PauseTimer").can_process()).is_false()
	assert_bool(game.hud.visible).is_false()
	assert_bool(game.defeat_screen.is_visible_in_tree()).is_true()
	assert_bool(game.defeat_screen.can_process()).is_true()
	var wave: Label = game.defeat_screen.get_node("%Wave") as Label
	assert_str(wave.text).is_equal(tr("UI_DEFEAT_WAVE") % [7])


func test_defeat_is_localized_in_both_languages() -> void:
	var screen: DefeatScreen = auto_free(SCREEN.instantiate())
	add_child(screen)
	var wave: Label = screen.get_node("%Wave") as Label
	TranslationServer.set_locale("es")
	screen.show_defeat(12)
	assert_str(wave.text).is_equal("Oleada alcanzada  ·  12")
	assert_str(screen.tr("UI_DEFEAT")).is_equal("Moriste")
	assert_str(screen.tr("UI_RETRY")).is_equal("Reintentar")
	TranslationServer.set_locale("en")
	screen.show_defeat(12)
	assert_str(wave.text).is_equal("Wave reached  ·  12")
	assert_str(screen.tr("UI_DEFEAT")).is_equal("You died")
	assert_str(screen.tr("UI_RETRY")).is_equal("Try again")


func test_restart_requires_defeat_and_ignores_duplicate_input() -> void:
	var screen: DefeatScreen = auto_free(SCREEN.instantiate())
	add_child(screen)
	var requests: Array[bool] = []
	screen.restart_requested.connect(func() -> void: requests.append(true))
	var key := InputEventKey.new()
	key.physical_keycode = KEY_R
	key.pressed = true
	assert_bool(key.is_action_pressed(&"restart")).is_true()
	screen._unhandled_input(key)
	assert_int(requests.size()).is_equal(0)
	screen.show_defeat(1)
	key.echo = true
	screen._unhandled_input(key)
	assert_int(requests.size()).is_equal(0)
	key.echo = false
	screen._unhandled_input(key)
	screen._unhandled_input(key)
	(screen.get_node("%Retry") as Button).pressed.emit()
	assert_int(requests.size()).is_equal(1)
