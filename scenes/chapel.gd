@tool
extends Node3D
## La navegación se conserva. Las bancas tienen colisión sobre los tablones.

const Sunbeams = preload("res://assets/chapel/atmosphere/sunbeams.gd")
const PANE_SHADER: Shader = preload("res://assets/chapel/glass/pane.gdshader")

@export var lime: Material
@export var tile: Material
@export var wood: Material
@export var glass: Material
@export var stone: Material
@export var paint: Material
@export var water: Texture2D
@export var refuge: Texture2D
@export var fire: Texture2D
@export var window_gain := 1.0

@onready var _blockout: Node3D = $NavigationRegion3D/Blockout
@onready var _furnishings: Node3D = $Furnishings


func _ready() -> void:
	var compatibility := (not Engine.is_editor_hint()
			and RenderingServer.get_current_rendering_method() == "gl_compatibility")
	if compatibility:
		var world := $WorldEnvironment as WorldEnvironment
		world.environment.ambient_light_energy = 0.197
	# La ganancia afecta al sol y a la luz difundida por los vidrios, sin subir el ambiente.
	var sun := $Sun as DirectionalLight3D
	sun.light_energy = (1.47 if compatibility else 3.1) * window_gain
	for surface: ShaderMaterial in [lime, tile, wood, stone, paint]:
		surface.set_shader_parameter("window_gain", window_gain)
	var windows: Array[MeshInstance3D] = []
	var blockers: Array[MeshInstance3D] = [$Furnishings/Benches]
	for child: Node in _blockout.get_children():
		if child is MeshInstance3D:
			_dress(child as MeshInstance3D)
			if child.name.begins_with("window_west_"):
				windows.append(child as MeshInstance3D)
			elif child.name.begins_with("pillar_") or child.name.begins_with("beam_"):
				blockers.append(child as MeshInstance3D)
	var wall := _blockout.get_node("wall_west") as MeshInstance3D
	($Sunbeams as Sunbeams).arrange(windows, wall, blockers, -sun.basis.z, window_gain)
	for child: Node in $Details.get_children():
		var detail := child as MeshInstance3D
		if detail == null:
			continue
		match detail.name:
			&"FontGlass":
				_set_pane(detail, water, 1.0)
			&"TowerGlass":
				_set_pane(detail, fire, -1.0)
			_:
				detail.material_override = paint
	for child: Node in _furnishings.get_children():
		var mesh := child as MeshInstance3D
		if mesh == null:
			continue
		if mesh.name == &"SunScreen":
			mesh.hide()
		else:
			mesh.material_override = paint


## Los paños del GLB carecen de UV. El bautisterio se mira desde el sur
## y las otras dos escenas desde el norte, con el eje horizontal invertido.
func _set_pane(part: MeshInstance3D, picture: Texture2D, facing: float) -> void:
	var bounds := part.get_aabb()
	var center := bounds.get_center()
	var material := ShaderMaterial.new()
	material.shader = PANE_SHADER
	material.set_shader_parameter("pane", picture)
	material.set_shader_parameter("mapping", Vector4(
		center.x, center.y, facing * bounds.size.x, -bounds.size.y
	))
	part.material_override = material
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _dress(part: MeshInstance3D) -> void:
	var label := String(part.name)
	if label.begins_with("pew_"):
		part.hide()
		var shape := part.get_node("StaticBody3D/CollisionShape3D") as CollisionShape3D
		shape.disabled = true
		return
	# El modelo decorativo conserva las colisiones del volumen original.
	if label in ["altar", "bell", "baptismal_font", "confessional_booth",
			"crypt_niche_2_0", "crypt_niche_2_1"] or label.begins_with("tomb_"):
		part.hide()
		return
	var surface := part.mesh.surface_get_material(0).resource_name
	match surface:
		"floor_tile":
			part.material_override = tile
		"wood", "door_wood":
			part.material_override = wood
		"stained_glass":
			if label == "window_choir":
				_set_pane(part, refuge, -1.0)
				return
			part.material_override = glass
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_:
			var plaster := label.contains("wall") or label.begins_with("pillar")
			part.material_override = lime if plaster else stone
