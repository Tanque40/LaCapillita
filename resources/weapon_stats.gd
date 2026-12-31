class_name WeaponStats extends Resource
## Números de balance de un arma. Viven en un .tres, no en el script, para que
## se puedan tocar sin recompilar nada y para que un diff los muestre en texto.

## Daño de UN perdigón. Un disparo a bocajarro mete casi todos, así que el daño
## real por disparo es damage * pellets.
@export var damage: int = 2
## Cuántos rayos salen por disparo.
@export var pellets: int = 6
## Medio ángulo del cono de dispersión, en grados.
@export_range(0.0, 45.0, 0.5) var spread_degrees: float = 6.0
## Disparos por segundo. La cadencia sale de aquí: 1 / shots_per_second.
@export_range(0.1, 20.0, 0.1) var shots_per_second: float = 1.2
@export var magazine_size: int = 8
## Al agotar la reserva quedan unos segundos de vulnerabilidad. Cero desactiva la ayuda.
@export_range(0, 10) var emergency_shells: int = 0
@export_range(0.1, 10.0, 0.1) var emergency_delay_seconds: float = 3.0
## Alcance en metros. Más allá, el perdigón no impacta nada.
@export var range_meters: float = 40.0
