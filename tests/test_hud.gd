## Cubre el HUD: que muestra vida, munición y oleada en los dos idiomas, y que
## dentro de la partida se actualiza por señales. Que se lea bien a 1280×720 se
## comprueba mirándolo.
extends GdUnitTestSuite

const HUD_SCENE: PackedScene = preload("res://ui/hud.tscn")
const GAME_SCENE: PackedScene = preload("res://scenes/game.tscn")

var _previous_locale: String = ""


func before_test() -> void:
	_previous_locale = TranslationServer.get_locale()


func after_test() -> void:
	TranslationServer.set_locale(_previous_locale)


func _spawn_hud() -> HUD:
	var hud: HUD = auto_free(HUD_SCENE.instantiate())
	add_child(hud)
	return hud


func _text(hud: HUD, label: String) -> String:
	return (hud.get_node(label) as Label).text


func test_every_hud_key_exists_in_both_languages() -> void:
	for key: String in ["HUD_HEALTH", "HUD_AMMO", "HUD_WAVE"]:
		TranslationServer.set_locale("en")
		var english: String = tr(key)
		TranslationServer.set_locale("es")
		var spanish: String = tr(key)
		assert_str(english).override_failure_message("Falta %s en inglés" % key).is_not_equal(key)
		assert_str(spanish).override_failure_message("Falta %s en español" % key).is_not_equal(key)
		assert_str(spanish).is_not_equal(english)


func test_escape_message_appears_with_the_last_candle_in_both_languages() -> void:
	var hud := _spawn_hud()
	var message := hud.get_node("EscapeMessage") as Label
	assert_bool(message.visible).is_false()
	hud.show_candles(2, 3)
	assert_bool(message.visible).is_false()
	hud.show_candles(3, 3)
	assert_bool(message.visible).is_true()
	TranslationServer.set_locale("es")
	assert_str(message.tr(message.text)).is_equal("ahora puedes escapar...")
	TranslationServer.set_locale("en")
	assert_str(message.tr(message.text)).is_equal("now you can escape...")
	hud.show_exit()
	assert_bool(message.visible).is_true()
	hud.show_candles(0, 3)
	assert_bool(message.visible).is_false()


func test_it_shows_the_numbers_in_english() -> void:
	TranslationServer.set_locale("en")
	var hud: HUD = _spawn_hud()
	hud.show_health(75, 100)
	hud.show_ammo(12, 24)
	hud.show_wave(3)
	assert_str(_text(hud, "HealthLabel")).is_equal("Health 75")
	assert_str(_text(hud, "AmmoLabel")).is_equal("Ammo 12/24")
	assert_str(_text(hud, "WaveLabel")).is_equal("Wave 3")


func test_it_shows_the_numbers_in_spanish() -> void:
	TranslationServer.set_locale("es")
	var hud: HUD = _spawn_hud()
	hud.show_health(75, 100)
	hud.show_ammo(12, 24)
	hud.show_wave(3)
	assert_str(_text(hud, "HealthLabel")).is_equal("Vida 75")
	assert_str(_text(hud, "AmmoLabel")).is_equal("Munición 12/24")
	assert_str(_text(hud, "WaveLabel")).is_equal("Oleada 3")


func test_there_is_no_wave_number_before_the_first_wave() -> void:
	var hud: HUD = _spawn_hud()
	assert_bool((hud.get_node("WaveLabel") as Label).visible).is_false()


func test_script_does_not_use_process() -> void:
	var methods: Array[String] = []
	for method: Dictionary in (load("res://ui/hud.gd") as Script).get_script_method_list():
		methods.append(method["name"])
	assert_array(methods).not_contains(["_process", "_physics_process"])


## En la partida real: el HUD arranca con los valores iniciales y cambia cuando
## el jugador recibe daño, dispara o empieza una oleada.
func test_in_the_game_it_follows_the_player_and_the_waves() -> void:
	TranslationServer.set_locale("en")
	var game: Game = auto_free(GAME_SCENE.instantiate())
	var waves: WaveConfig = (game.waves as WaveConfig).duplicate()
	waves.first_wave_delay_seconds = 0.1
	game.waves = waves
	add_child(game)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var hud: HUD = game.hud
	var magazine: int = game.player.weapon.stats.magazine_size
	assert_str(_text(hud, "HealthLabel")).is_equal("Health 100")
	assert_str(_text(hud, "AmmoLabel")).is_equal("Ammo %d/%d" % [magazine, magazine])

	game.player.health.apply_damage(25)
	assert_str(_text(hud, "HealthLabel")).is_equal("Health 75")

	for i: int in 30:
		await get_tree().physics_frame
	assert_str(_text(hud, "WaveLabel")).is_equal("Wave 1")
	assert_bool(game.player.weapon.try_fire()).is_true()
	assert_str(_text(hud, "AmmoLabel")).is_equal("Ammo %d/%d" % [magazine - 1, magazine])
