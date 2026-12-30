extends SceneTree
## Precalcula la luz difusa con la geometría visible de la capilla cerrada.
## Ejecutar en escritorio con GPU. El juego sólo lee la textura resultante.

const OUTPUT := "res://assets/chapel/atmosphere/daylight.res"
const STEP := 0.25
const ORIGIN := Vector3(-11, 0, -14.5)
const SIZE := Vector3i(88, 42, 124)
const SAMPLES := 2
const REACH := 12.0

var shell := TriangleMesh.new()
var patches: Array[Patch] = []


class Patch:
	var point: Vector3
	var normal: Vector3
	var power: float

	func _init(p: Vector3, n: Vector3, flux: float) -> void:
		point = p
		normal = n
		power = flux


func _initialize() -> void:
	_bake.call_deferred()


func _bake() -> void:
	var chapel := (load("res://scenes/chapel.tscn") as PackedScene).instantiate()
	root.add_child(chapel)
	var sun := -(chapel.get_node("Sun") as DirectionalLight3D).basis.z
	var triangles := PackedVector3Array()
	var panes: Array[MeshInstance3D] = []
	for mesh: MeshInstance3D in chapel.find_children("*", "MeshInstance3D", true, false):
		if not mesh.is_visible_in_tree():
			continue
		if mesh.name.begins_with("window_") or mesh.name in [&"FontGlass", &"TowerGlass"]:
			panes.append(mesh)
		elif mesh.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			triangles.append_array(mesh.global_transform * mesh.mesh.get_faces())
	if not shell.create_from_faces(triangles):
		quit(1)
		return
	for pane: MeshInstance3D in panes:
		_sample_glass(pane, sun)
	print("Panes ", panes.size(), ", patches ", patches.size())
	var slices: Array[Image] = []
	for z: int in SIZE.z:
		var slice := Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
		for y: int in SIZE.y:
			for x: int in SIZE.x:
				var p := ORIGIN + (Vector3(x, y, z) + Vector3.ONE * 0.5) * STEP
				slice.set_pixel(x, y, _irradiance(p))
		slices.append(slice)
		if z % 16 == 0:
			print("Slice ", z, " / ", SIZE.z)
			await process_frame
	var volume := ImageTexture3D.new()
	var result := volume.create(Image.FORMAT_RGBA8, SIZE.x, SIZE.y, SIZE.z, false, slices)
	if result == OK:
		result = ResourceSaver.save(volume, OUTPUT, ResourceSaver.FLAG_COMPRESS)
	print("Saved ", OUTPUT, " ", error_string(result))
	quit(0 if result == OK else 1)


func _sample_glass(pane: MeshInstance3D, sun: Vector3) -> void:
	var box := pane.global_transform * pane.get_aabb()
	var west := pane.name.begins_with("window_west_")
	var side := west or pane.name.begins_with("window_east_")
	var normal := Vector3.RIGHT if west else Vector3.LEFT
	if not side:
		normal = Vector3.BACK if pane.name == &"FontGlass" else Vector3.FORWARD
	var span := Vector3.BACK * box.size.z if side else Vector3.RIGHT * box.size.x
	var area := span.length() * box.size.y / (SAMPLES * SAMPLES)
	for i: int in SAMPLES:
		for j: int in SAMPLES:
			var p := box.get_center() + span * ((i + 0.5) / SAMPLES - 0.5)
			p.y = box.position.y + box.size.y * (j + 0.5) / SAMPLES
			patches.append(Patch.new(p, normal, area))
			if not west or not shell.intersect_ray(p, -sun).is_empty():
				continue
			var hit := shell.intersect_ray(p, sun)
			if hit.is_empty():
				continue
			var surface: Vector3 = hit.position
			var n: Vector3 = hit.normal
			# Primer rebote difuso de la huella solar sobre la superficie alcanzada.
			patches.append(Patch.new(surface + n * 0.015, n, area * sun.x * 1.6))


func _irradiance(p: Vector3) -> Color:
	var flux := 0.0
	var direction := Vector3.ZERO
	for patch: Patch in patches:
		var delta := patch.point - p
		var d2 := delta.length_squared()
		if d2 > REACH * REACH or delta.dot(patch.normal) >= 0.0:
			continue
		var ray := delta.normalized()
		var amount := -patch.normal.dot(ray) * patch.power / (d2 + 0.85)
		amount *= 1.0 - smoothstep(0.65 * REACH, REACH, sqrt(d2))
		if amount < 0.0001 or not shell.intersect_segment(p, patch.point).is_empty():
			continue
		direction += ray * amount
		flux += amount
	# Dirección media en RGB y raíz del flujo en alfa para conservar las penumbras.
	var rgb := Vector3.ONE * 0.5 + 0.5 * direction / maxf(flux, 0.0001)
	return Color(rgb.x, rgb.y, rgb.z, minf(1.0, sqrt(flux * 0.5)))
