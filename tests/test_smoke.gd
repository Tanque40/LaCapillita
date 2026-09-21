## Prueba de humo: verifica que el runner de GdUnit4 funciona en headless.
extends GdUnitTestSuite


func test_runner_works() -> void:
	assert_bool(true).is_true()
