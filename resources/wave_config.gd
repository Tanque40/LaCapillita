class_name WaveConfig extends Resource
## Números de las oleadas. Igual que EnemyStats y WeaponStats: viven en un .tres
## (`resources/waves.tres`) para tocarlos sin abrir código.
##
## Escalan la cantidad y el ritmo de entrada. El daño y la vida no cambian.

## Zombis de la oleada 1.
@export_range(1, 100) var base_zombies: int = 4
## Cuántos zombis más trae cada oleada respecto a la anterior.
@export_range(0, 50) var extra_zombies_per_wave: int = 2
## Tope de zombis vivos a la vez. Los que faltan esperan a que muera alguno.
## 10 es lo que T-006 midió que aguanta la laptop a 60 fps.
@export_range(1, 50) var max_alive: int = 10
## Segundos entre la aparición de un zombi y el siguiente dentro de una oleada.
@export_range(0.1, 10.0, 0.1) var spawn_interval_seconds: float = 1.5
## Reducción del intervalo por oleada, con un límite para conservar margen de tiro.
@export_range(0.0, 1.0, 0.05) var interval_step: float = 0.0
@export_range(0.1, 10.0, 0.05) var minimum_interval: float = 0.1
## Presupuesto de cartuchos por enemigo. La capacidad base de la escopeta es el mínimo.
@export_range(0, 10) var shells_per_zombie: int = 0
## Segundos desde que arranca la partida hasta la oleada 1.
@export_range(0.0, 30.0, 0.5) var first_wave_delay_seconds: float = 3.0
## Respiro entre que muere el último zombi y empieza la siguiente oleada.
@export_range(0.0, 60.0, 0.5) var pause_seconds: float = 6.0
## Distancia mínima al jugador para aparecer, en metros. Que no esté a la vista
## no basta: detrás de ti a dos metros también es injusto.
@export var min_spawn_distance: float = 8.0


## Cuántos zombis trae la oleada `wave_number` (la primera es la 1).
## Pura: mismo número, mismo resultado. Es lo que prueba test_waves.gd sin
## instanciar ninguna escena.
func zombie_count(wave_number: int) -> int:
	if wave_number < 1:
		return 0
	return base_zombies + (wave_number - 1) * extra_zombies_per_wave


func spawn_interval(wave_number: int) -> float:
	return maxf(minimum_interval, spawn_interval_seconds - maxi(wave_number - 1, 0) * interval_step)
