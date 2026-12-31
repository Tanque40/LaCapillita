class_name Weapon extends Node3D
## Arma de perdigones. Dispara varios rayos desde donde MIRA la cámara, no desde
## donde apunta un modelo: si el jugador ve la mira sobre un zombi, el disparo
## tiene que ir ahí.
##
## Todos los números viven en `stats` (un .tres). Aquí no hay balance.

## Se emite en cada disparo con cuántos perdigones impactaron algo.
signal fired(pellets_hit: int)
## Una respuesta sonora por descarga. En impactos mixtos predomina el cuerpo.
signal impacted(hit_body: bool)
## Se emite cuando cambia la munición. Lo va a consumir el HUD (T-010).
signal ammo_changed(current: int, maximum: int)

@export var stats: WeaponStats
## Desde dónde sale el rayo y hacia dónde. Es la cámara, y se asigna en el
## inspector en vez de buscarla con get_parent(): CLAUDE.md §5a.
@export var aim_source: Node3D
## Cuerpo del tirador, para que los perdigones no le peguen a él mismo.
@export var shooter: CollisionObject3D

var ammo: int = 0
var capacity: int = 0
var _empty_wait := 0.0

var _cooldown: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	refill()


func _physics_process(delta: float) -> void:
	if _empty_wait > 0.0:
		_empty_wait = maxf(0.0, _empty_wait - delta)
		if _empty_wait == 0.0 and ammo == 0:
			ammo = mini(capacity, stats.emergency_shells)
			ammo_changed.emit(ammo, capacity)
	if _cooldown > 0.0:
		_cooldown = maxf(_cooldown - delta, 0.0)


func can_fire() -> bool:
	return stats != null and ammo > 0 and _cooldown <= 0.0


## Dispara si se puede. Devuelve true si salió el tiro.
func try_fire() -> bool:
	if not can_fire():
		return false

	ammo -= 1
	if ammo == 0 and stats.emergency_shells > 0:
		_empty_wait = stats.emergency_delay_seconds
	_cooldown = 1.0 / stats.shots_per_second
	ammo_changed.emit(ammo, capacity)
	fired.emit(_shoot_pellets())
	return true


## Cada partida conserva su propia reserva sin modificar el recurso compartido.
func refill(budget: int = 0) -> void:
	if stats == null:
		return
	capacity = maxi(stats.magazine_size, budget)
	ammo = capacity
	_empty_wait = 0.0
	_cooldown = 0.0
	ammo_changed.emit(ammo, capacity)


## Reparte los perdigones dentro de un cono alrededor de `forward`.
##
## Pura respecto al `rng` que se le pasa, así que con semilla fija es
## determinista y se puede probar sin disparar nada.
##
## El radio usa sqrt(aleatorio) a propósito: sin eso los perdigones se apelotonan
## en el centro del cono, porque un disco tiene más área cuanto más lejos del
## centro. Con sqrt quedan repartidos parejo, que es lo que se espera de una
## escopeta.
static func spread_directions(
	forward: Vector3, count: int, spread_degrees: float, rng: RandomNumberGenerator
) -> Array[Vector3]:
	var directions: Array[Vector3] = []
	var straight: Vector3 = forward.normalized()
	if straight.is_zero_approx() or count <= 0:
		return directions

	# Una base perpendicular cualquiera; da igual cuál mientras sea consistente.
	var reference: Vector3 = Vector3.UP if absf(straight.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
	var right: Vector3 = straight.cross(reference).normalized()
	var up: Vector3 = right.cross(straight).normalized()
	var limit: float = tan(deg_to_rad(spread_degrees))

	for i: int in count:
		var angle: float = rng.randf_range(0.0, TAU)
		var radius: float = sqrt(rng.randf()) * limit
		var offset: Vector3 = (right * cos(angle) + up * sin(angle)) * radius
		directions.append((straight + offset).normalized())

	return directions


## Busca el componente de vida de lo que se impactó. Por tipo y no por nombre,
## para que renombrar un nodo no rompa el daño en silencio.
static func health_of(body: Node) -> Health:
	for child: Node in body.get_children():
		if child is Health:
			return child as Health
	return null


func _shoot_pellets() -> int:
	if aim_source == null:
		return 0

	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var origin: Vector3 = aim_source.global_position
	var forward: Vector3 = -aim_source.global_basis.z
	var excluded: Array[RID] = []
	if shooter != null:
		excluded.append(shooter.get_rid())

	# Una sola reacción por blanco, centrada en los perdigones que lo alcanzaron.
	var impacts: Dictionary[Health, Array] = {}
	var hits: int = 0
	for direction: Vector3 in spread_directions(forward, stats.pellets, stats.spread_degrees, _rng):
		var query := PhysicsRayQueryParameters3D.create(
			origin, origin + direction * stats.range_meters
		)
		query.exclude = excluded
		var result: Dictionary = space.intersect_ray(query)
		if result.is_empty():
			continue

		hits += 1
		var collider: Node = result.get("collider") as Node
		if collider == null:
			continue
		var health: Health = health_of(collider)
		if health != null:
			if not impacts.has(health):
				impacts[health] = []
			var point: Vector3 = result.position
			impacts[health].append(point)

	for victim: Health in impacts:
		var points: Array = impacts[victim]
		var center := Vector3.ZERO
		for point: Vector3 in points:
			center += point
		victim.apply_damage(stats.damage * points.size(), center / points.size())

	if hits > 0:
		impacted.emit(not impacts.is_empty())
	return hits
