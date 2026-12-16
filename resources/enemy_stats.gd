class_name EnemyStats extends Resource
## Números de balance de un enemigo. Viven en un .tres, no en el script, igual
## que WeaponStats: se tocan sin abrir código y un diff los muestra en texto.

## Vida al aparecer. La escopeta mete hasta damage * pellets por disparo.
@export var max_health: int = 20
## Velocidad de persecución en m/s. Menor que la del jugador (5) para que
## siempre se pueda escapar si no te acorralan.
@export var speed: float = 3.0
## Cada cuántos segundos se recalcula la ruta hacia el objetivo. Recalcular
## cada frame es el error clásico: con diez zombis se nota en los fps.
@export_range(0.05, 2.0, 0.05) var repath_seconds: float = 0.2
## Con qué velocidad máxima (m/s) se aparta de otros zombis que tiene encima.
## Los zombis no chocan entre sí (ADR-010); sin esto acaban todos fundidos en
## el mismo punto y parecen uno solo. Más alto = se reparten más, pero avanzan
## peor en los pasos estrechos.
@export_range(0.0, 5.0, 0.1) var separation_speed: float = 2.5

@export_group("Horde")
## Variación individual en m/s respecto a la velocidad base.
@export_range(0.0, 1.0, 0.05) var speed_variation: float = 0.2
## Distancia entre centros que activa la separación en terreno despejado.
@export_range(1.0, 3.0, 0.1) var open_spacing: float = 1.5
## Velocidad lateral máxima en m/s al salir de una fila.
@export_range(0.0, 2.0, 0.1) var spread_speed: float = 1.5

@export_group("Attack")
## Vida que quita cada golpe. El jugador tiene 100: con 25 aguanta cuatro.
@export var attack_damage: int = 25
## Segundos entre golpes mientras sigue al alcance. Es lo que evita que el
## contacto drene la vida cada frame.
@export_range(0.1, 5.0, 0.1) var attack_cooldown_seconds: float = 1.0
