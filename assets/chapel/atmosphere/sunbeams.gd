@tool
extends Node3D
## Dos lotes para toda la nave. La GPU anima el polvo sin simular partículas
## ni consultar la profundidad de pantalla en WebGL.

const LAYERS := 4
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


func arrange(windows: Array[MeshInstance3D], sunlight: Vector3) -> void:
	var rays := _batch(windows.size() * LAYERS, RAYS)
	var dust := _batch(windows.size() * MOTES, DUST)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2100
	for i: int in windows.size():
		var pane := windows[i]
		var center := pane.transform * pane.get_aabb().get_center()
		var beam := sunlight * (center.y / -sunlight.y)
		# Los planos cruzados comparten el eje del rayo, de la ventana al piso.
		var width := beam.normalized().cross(Vector3.BACK).normalized()
		for layer: int in LAYERS:
			var across := width.rotated(beam.normalized(), PI * layer / LAYERS)
			var axes := Basis(across * 1.65, -beam, beam.normalized().cross(across))
			rays.set_instance_transform(i * LAYERS + layer, Transform3D(axes, center + beam * 0.5))
		for j: int in MOTES:
			var pos := center + beam * rng.randf_range(0.07, 0.94)
			pos += width.rotated(beam.normalized(), rng.randf() * TAU) * rng.randf_range(0.1, 0.82)
			dust.set_instance_transform(i * MOTES + j, Transform3D(Basis.IDENTITY, pos))
	($Rays as MultiMeshInstance3D).multimesh = rays
	($Dust as MultiMeshInstance3D).multimesh = dust
