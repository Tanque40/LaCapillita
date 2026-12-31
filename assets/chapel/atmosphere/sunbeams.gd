@tool
extends Node3D
## Dos lotes para toda la nave. La GPU anima el polvo sin simular partículas
## ni consultar la profundidad de pantalla en WebGL.

const LAYERS := 16
const MOTES := 84
const RAYS := preload("res://assets/chapel/atmosphere/rays.gdshader")
const DUST := preload("res://assets/chapel/atmosphere/dust.gdshader")


func _batch(count: int, shader: Shader) -> MultiMesh:
	var material := ShaderMaterial.new()
	material.shader = shader
	var quad := QuadMesh.new()
	quad.material = material
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = quad
	batch.instance_count = count
	return batch


## Intersección de los dos huecos de la jamba proyectados a la cara interior.
static func opening(pane: AABB, wall: AABB, sun: Vector3) -> AABB:
	var shift := sun * (wall.size.x / sun.x)
	var lower := pane.position.max(pane.position + shift)
	var upper := pane.end.min(pane.end + shift)
	lower.x = wall.end.x
	upper.x = wall.end.x
	return AABB(lower, upper - lower)


static func _travel(start: Vector3, sun: Vector3, obstacles: TriangleMesh) -> Vector3:
	var end := start + sun * (start.y / -sun.y)
	var hit := obstacles.intersect_segment(start, end)
	var target: Vector3 = hit.get("position", end)
	return target - start


static func layer_transform(hole: AABB, sun: Vector3, obstacles: TriangleMesh, layer: int) -> Transform3D:
	var vertical := layer % 2 == 0
	var across := Vector3.UP * hole.size.y if vertical else Vector3.BACK * hole.size.z
	var offset := Vector3.BACK * hole.size.z if vertical else Vector3.UP * hole.size.y
	var start := hole.get_center() + offset * ((layer - layer % 2 + 1.0) / LAYERS - 0.5)
	var beam := _travel(start, sun, obstacles)
	var axes := Basis(across, -beam, sun.cross(across).normalized())
	return Transform3D(axes, start + beam * 0.5)


func arrange(windows: Array[MeshInstance3D], wall: MeshInstance3D,
		blockers: Array[MeshInstance3D], sun: Vector3, window_gain: float) -> void:
	var faces := PackedVector3Array()
	for part: MeshInstance3D in blockers:
		faces.append_array(part.transform * part.mesh.get_faces())
	var obstacles := TriangleMesh.new()
	obstacles.create_from_faces(faces)
	var rays := _batch(windows.size() * LAYERS, RAYS)
	var shaft := (rays.mesh as QuadMesh).material as ShaderMaterial
	shaft.set_shader_parameter("window_gain", window_gain)
	var dust := _batch(windows.size() * MOTES, DUST)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2100
	for i: int in windows.size():
		var pane := windows[i]
		var hole := opening(pane.transform * pane.get_aabb(), wall.transform * wall.get_aabb(), sun)
		var start := hole.get_center()
		# Dos familias de planos para ver el polvo también de perfil.
		# Cada eje se detiene en la primera superficie que encuentra.
		for layer: int in LAYERS:
			var ray := layer_transform(hole, sun, obstacles, layer)
			rays.set_instance_transform(i * LAYERS + layer, ray)
		for j: int in MOTES:
			start.y = hole.position.y + hole.size.y * rng.randf_range(0.15, 0.85)
			start.z = hole.position.z + hole.size.z * rng.randf_range(0.13, 0.87)
			var pos := start + _travel(start, sun, obstacles) * rng.randf_range(0.035, 0.95)
			dust.set_instance_transform(i * MOTES + j, Transform3D(Basis.IDENTITY, pos))
	($Rays as MultiMeshInstance3D).multimesh = rays
	($Dust as MultiMeshInstance3D).multimesh = dust
