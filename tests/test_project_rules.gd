## Guarda las reglas del proyecto que, si alguien las afloja, harían que los
## errores dejaran de detectarse en silencio. Ver CLAUDE.md §4 y §8.
##
## Verificado a mano el 2026-09-21: un script con parámetros, retorno o
## variables sin tipo es rechazado con "Warning treated as error".
extends GdUnitTestSuite

const TREATED_AS_ERROR: int = 2


## ProjectSettings.get_setting() devuelve Variant. Asignarlo a una variable
## declarada con tipo es la forma correcta de estrecharlo aquí: convertirlo con
## int(...) sería un unsafe_call_argument y el proyecto lo trata como error.
func test_untyped_declarations_are_errors() -> void:
	var level: int = ProjectSettings.get_setting("debug/gdscript/warnings/untyped_declaration")
	assert_int(level).is_equal(TREATED_AS_ERROR)


func test_unsafe_access_is_an_error() -> void:
	var prop: int = ProjectSettings.get_setting("debug/gdscript/warnings/unsafe_property_access")
	var method: int = ProjectSettings.get_setting("debug/gdscript/warnings/unsafe_method_access")
	assert_int(prop).is_equal(TREATED_AS_ERROR)
	assert_int(method).is_equal(TREATED_AS_ERROR)


func test_both_locales_are_registered() -> void:
	var registered: PackedStringArray = ProjectSettings.get_setting("internationalization/locale/translations")
	assert_int(registered.size()).is_equal(2)
