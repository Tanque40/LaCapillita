## Verifica que la localización está montada y que las dos lenguas responden.
## Si esta prueba falla, el CSV no se importó o no está registrado en
## Project Settings -> Localization -> Translations.
extends GdUnitTestSuite


func test_greeting_differs_between_locales() -> void:
	var previous: String = TranslationServer.get_locale()

	TranslationServer.set_locale("en")
	var english: String = tr("TEST_GREETING")

	TranslationServer.set_locale("es")
	var spanish: String = tr("TEST_GREETING")

	TranslationServer.set_locale(previous)

	assert_str(english).is_equal("Hello")
	assert_str(spanish).is_equal("Hola")


func test_missing_key_returns_the_key() -> void:
	assert_str(tr("KEY_THAT_DOES_NOT_EXIST")).is_equal("KEY_THAT_DOES_NOT_EXIST")
