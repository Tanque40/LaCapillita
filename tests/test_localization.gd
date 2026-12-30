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


func test_offering_keeps_the_family_and_date_in_both_languages() -> void:
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	var thanks_es := tr("OFFERING_THANKS").replace("\n", " ")
	var signature_es := tr("OFFERING_SIGNATURE")
	TranslationServer.set_locale("en")
	var thanks_en := tr("OFFERING_THANKS").replace("\n", " ")
	var signature_en := tr("OFFERING_SIGNATURE")
	TranslationServer.set_locale(previous)

	assert_str(thanks_es).is_equal("Doy gracias por haber visto salir el sol " +
			"después de tres días de oscuridad y por haber regresado con vida de la sierra.")
	assert_str(signature_es).is_equal("La familia Ortega · 19 de octubre de 1922")
	assert_str(thanks_en).is_equal("I give thanks for seeing the sun rise " +
			"after three days of darkness and for returning alive from the mountains.")
	assert_str(signature_en).is_equal("The Ortega family · October 19, 1922")
