@tool
extends Node3D
## La navegación se conserva. Las bancas tienen colisión sobre los tablones.

@export var lime: Material
@export var tile: Material
@export var wood: Material
@export var glass: Material
@export var stone: Material
@export var paint: Material

@onready var _blockout: Node3D = $NavigationRegion3D/Blockout
@onready var _furnishings: Node3D = $Furnishings


func _ready() -> void:
	if not Engine.is_editor_hint() and RenderingServer.get_current_rendering_method() == "gl_compatibility":
		var world := $WorldEnvironment as WorldEnvironment
		world.environment.ambient_light_energy = 0.54
		($Sun as DirectionalLight3D).light_energy = 1.30
	for child: Node in _blockout.get_children():
		if child is MeshInstance3D:
			_dress(child as MeshInstance3D)
	for child: Node in $Details.get_children():
		var detail := child as MeshInstance3D
		if detail == null:
			continue
		if detail.name in [&"FontGlass", &"TowerGlass"]:
			detail.material_override = glass
			detail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else:
			detail.material_override = paint
	for child: Node in _furnishings.get_children():
		var mesh := child as MeshInstance3D
		if mesh == null:
			continue
		if mesh.name == &"SunScreen":
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		else:
			mesh.material_override = paint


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
			part.material_override = glass
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_:
			var plaster := label.contains("wall") or label.begins_with("pillar")
			part.material_override = lime if plaster else stone
	# La cubierta y los muros laterales permiten el paso de la luz lateral.
	if label in ["ceiling", "wall_west", "wall_east", "wall_entrance_lintel"]:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
