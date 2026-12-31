## Comprueba que la capilla es un mapa jugable sin abrir el editor: que la malla
## de navegación está horneada y que un zombi puede llegar desde la entrada a
## cada zona, incluidos el coro y lo alto del campanario por las rampas.
## Que se sienta bien recorrerla no se prueba aquí: eso se camina.
extends GdUnitTestSuite

const Sunbeams = preload("res://assets/chapel/atmosphere/sunbeams.gd")
const CHAPEL_SCENE: PackedScene = preload("res://scenes/chapel.tscn")

## Tolerancia horizontal y vertical para dar por alcanzado un punto.
const REACH_HORIZONTAL: float = 0.75
const REACH_VERTICAL: float = 0.75


func _spawn() -> Node3D:
	var chapel: Node3D = auto_free(CHAPEL_SCENE.instantiate())
	add_child(chapel)
	# El mapa de navegación se sincroniza en el frame de física.
	await get_tree().physics_frame
	await get_tree().physics_frame
	return chapel


func _spawn_point(chapel: Node3D) -> Vector3:
	var marker: Marker3D = chapel.get_node("PlayerSpawn")
	return marker.global_position


func _assert_reachable(chapel: Node3D, target: Vector3, label: String) -> void:
	var map: RID = chapel.get_world_3d().navigation_map
	var path: PackedVector3Array = NavigationServer3D.map_get_path(
		map, _spawn_point(chapel), target, true
	)
	assert_bool(path.is_empty()).override_failure_message(
		"No hay ruta hacia %s" % label
	).is_false()
	if path.is_empty():
		return
	var end: Vector3 = path[path.size() - 1]
	var flat_gap: float = Vector2(end.x - target.x, end.z - target.z).length()
	var height_gap: float = absf(end.y - target.y)
	assert_bool(flat_gap < REACH_HORIZONTAL and height_gap < REACH_VERTICAL).override_failure_message(
		"La ruta hacia %s termina en %s, lejos de %s" % [label, end, target]
	).is_true()


func test_navmesh_is_baked() -> void:
	var chapel: Node3D = await _spawn()
	var region: NavigationRegion3D = chapel.get_node("NavigationRegion3D")
	assert_int(region.navigation_mesh.get_polygon_count()).is_greater(0)


func test_spawn_is_on_the_floor_inside_the_chapel() -> void:
	var chapel: Node3D = await _spawn()
	var space: PhysicsDirectSpaceState3D = chapel.get_world_3d().direct_space_state
	var from: Vector3 = _spawn_point(chapel) + Vector3.UP
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		from, from + Vector3.DOWN * 3.0
	)
	var hit: Dictionary = space.intersect_ray(query)
	assert_bool(hit.is_empty()).override_failure_message("El spawn no tiene suelo").is_false()


func test_altar_is_reachable() -> void:
	var chapel: Node3D = await _spawn()
	_assert_reachable(chapel, Vector3(0.0, 0.0, -10.0), "el altar")


func test_crypt_is_reachable() -> void:
	var chapel: Node3D = await _spawn()
	_assert_reachable(chapel, Vector3(8.0, 0.0, -4.4), "la cripta")


## El pasillo entre las lápidas y el muro de nichos medía 0.55 m y el jugador
## no cabía. Esta prueba falla si alguien vuelve a estrecharlo.
func test_crypt_back_corridor_is_reachable() -> void:
	var chapel: Node3D = await _spawn()
	_assert_reachable(chapel, Vector3(9.6, 0.0, -3.25), "el pasillo tras las lápidas")


func test_baptistery_is_reachable() -> void:
	var chapel: Node3D = await _spawn()
	_assert_reachable(chapel, Vector3(-9.8, 0.0, -1.0), "el bautisterio")


func test_confessional_is_reachable() -> void:
	var chapel: Node3D = await _spawn()
	_assert_reachable(chapel, Vector3(-8.0, 0.0, -8.8), "el confesionario")


func test_loft_is_reachable_through_the_tower() -> void:
	var chapel: Node3D = await _spawn()
	_assert_reachable(chapel, Vector3(2.0, 3.5, 11.5), "el coro")


func test_belfry_is_reachable() -> void:
	var chapel: Node3D = await _spawn()
	_assert_reachable(chapel, Vector3(-7.4, 7.0, 13.2), "lo alto del campanario")


## El hueco de una banca deja pasar un disparo. El tablón aún lo detiene.
func test_pew_has_a_gap_below_the_backrest() -> void:
	var chapel: Node3D = await _spawn()
	var space: PhysicsDirectSpaceState3D = chapel.get_world_3d().direct_space_state
	var gap := Vector3(-2.125, 0.60, 6.1)
	var slat := Vector3(-2.125, 0.79, 6.1)
	var ray := Vector3.FORWARD * 1.2
	assert_bool(space.intersect_ray(PhysicsRayQueryParameters3D.create(gap, gap + ray)).is_empty()).is_true()
	assert_bool(space.intersect_ray(PhysicsRayQueryParameters3D.create(slat, slat + ray)).is_empty()).is_false()


func test_narrative_glass_uses_the_three_reserved_windows() -> void:
	var chapel := await _spawn()
	var windows: Dictionary[String, String] = {
		"Details/FontGlass": "water.svg",
		"NavigationRegion3D/Blockout/window_choir": "refuge.svg",
		"Details/TowerGlass": "fire.svg",
	}
	for path: String in windows:
		var part := chapel.get_node(path) as MeshInstance3D
		var material := part.material_override as ShaderMaterial
		var pane := material.get_shader_parameter("pane") as Texture2D
		assert_object(pane).is_not_null()
		if pane != null:
			assert_str(pane.resource_path.get_file()).is_equal(windows[path])


func test_remaining_windows_keep_amber_glass_and_collision() -> void:
	var chapel := await _spawn()
	var blockout := chapel.get_node("NavigationRegion3D/Blockout")
	var count := 0
	for child: Node in blockout.get_children():
		if not child.name.begins_with("window_") or child.name == &"window_choir":
			continue
		var window := child as MeshInstance3D
		assert_object(window.material_override).is_same(chapel.get("glass"))
		var shape := window.get_node("StaticBody3D/CollisionShape3D") as CollisionShape3D
		assert_bool(shape.disabled).is_false()
		count += 1
	assert_int(count).is_equal(8)


func test_offering_is_readable_from_the_confessional_aisle() -> void:
	var chapel := await _spawn()
	var offering := chapel.get_node("Offering") as MeshInstance3D
	var standing := Vector3(-8.22, 0, -4.8)
	_assert_reachable(chapel, standing, "la lámina de los Ortega")
	var space := chapel.get_world_3d().direct_space_state
	for part: String in ["Thanks", "Signature"]:
		var label := offering.get_node(part) as Label3D
		assert_str(label.tr(label.text)).is_not_equal(label.text)
		for side: float in [-0.55, 0.55]:
			var ray := PhysicsRayQueryParameters3D.create(
				standing + Vector3.UP * 1.6, label.global_position + Vector3.RIGHT * side
			)
			assert_bool(space.intersect_ray(ray).is_empty()).is_true()


func test_sunbeams_use_only_the_west_windows_without_blocking_the_aisle() -> void:
	var chapel := await _spawn()
	var beams := chapel.get_node("Sunbeams")
	var west := chapel.get_node("NavigationRegion3D/Blockout").find_children(
		"window_west_*", "MeshInstance3D", false, false
	)
	assert_int(west.size()).is_equal(4)
	if west.is_empty():
		return
	for part: String in ["Rays", "Dust"]:
		var batch := beams.get_node(part) as MultiMeshInstance3D
		assert_int(batch.multimesh.instance_count).is_greater(0)
		assert_int(batch.multimesh.instance_count % west.size()).is_equal(0)
		assert_int(batch.cast_shadow).is_equal(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	assert_bool(beams.find_children("*", "CollisionObject3D", true, false).is_empty()).is_true()


func test_daylight_is_blocked_by_the_shell() -> void:
	var chapel := await _spawn()
	var blockout := chapel.get_node("NavigationRegion3D/Blockout")
	for part: String in ["wall_west", "wall_east", "ceiling", "wall_entrance_lintel"]:
		var mesh := blockout.get_node(part) as MeshInstance3D
		assert_int(mesh.cast_shadow).is_equal(GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	assert_bool((chapel.get_node("Sun") as DirectionalLight3D).shadow_enabled).is_true()
	assert_bool((chapel.get_node("Furnishings/SunScreen") as MeshInstance3D).visible).is_false()
	var plaster: ShaderMaterial = chapel.get("lime")
	var volume := plaster.get_shader_parameter("daylight") as Texture3D
	assert_object(volume).is_not_null()


func test_beams_pass_through_both_faces_of_the_west_wall() -> void:
	var chapel := await _spawn()
	var blockout := chapel.get_node("NavigationRegion3D/Blockout")
	var sun := -(chapel.get_node("Sun") as DirectionalLight3D).basis.z
	var mesh := blockout.get_node("wall_west") as MeshInstance3D
	var wall := mesh.transform * mesh.get_aabb()
	var pillar := blockout.get_node("pillar_0") as MeshInstance3D
	var obstacles := TriangleMesh.new()
	obstacles.create_from_faces(pillar.transform * pillar.mesh.get_faces())
	var intercepted := false
	for pane: MeshInstance3D in blockout.find_children("window_west_*", "MeshInstance3D", false, false):
		var bounds := pane.transform * pane.get_aabb()
		var hole := Sunbeams.opening(bounds, wall, sun)
		for i: int in Sunbeams.LAYERS:
			var ray := Sunbeams.layer_transform(hole, sun, obstacles, i)
			var start := ray.origin + ray.basis.y * 0.5
			var end := ray.origin - ray.basis.y * 0.5
			assert_float(start.x).is_equal_approx(wall.end.x, 0.001)
			assert_float((end - start).normalized().dot(sun)).is_equal_approx(1.0, 0.001)
			for point: Vector3 in [start, start - sun * (wall.size.x / sun.x)]:
				assert_float(point.y).is_between(bounds.position.y, bounds.end.y)
				assert_float(point.z).is_between(bounds.position.z, bounds.end.z)
			if end.y > 0.1:
				intercepted = true
	assert_bool(intercepted).is_true()


## Un segmento corto a través del acabado debe encontrar una sola malla.
## Dos caras a la misma profundidad alternan al mover la cámara.
func _assert_single_face(chapel: Node3D, point: Vector3, offset: Vector3) -> void:
	var hits := PackedStringArray()
	for part: MeshInstance3D in chapel.find_children("*", "MeshInstance3D", true, false):
		if not part.is_visible_in_tree():
			continue
		var bounds := part.global_transform * part.get_aabb()
		if not bounds.grow(offset.length()).has_point(point):
			continue
		var mesh := TriangleMesh.new()
		mesh.create_from_faces(part.global_transform * part.mesh.get_faces())
		if not mesh.intersect_segment(point + offset, point - offset).is_empty():
			hits.append(part.name)
	assert_int(hits.size()).override_failure_message(
		"Se esperaba una sola superficie en %s. Mallas encontradas %s" % [point, hits]
	).is_equal(1)


func test_tower_landing_has_one_visible_wall_face() -> void:
	var chapel := await _spawn()
	_assert_single_face(chapel, Vector3(-9.53, 6.18, 4.5), Vector3.BACK * 0.05)


func test_upper_tower_wall_is_clear_of_the_nave_ceiling_and_rails() -> void:
	var chapel := await _spawn()
	for z: float in [5.7, 7.8, 9.9, 11.8, 13.9]:
		_assert_single_face(chapel, Vector3(-6.5, 9.25, z), Vector3.RIGHT * 0.03)
	for z: float in [7.0, 12.5]:
		_assert_single_face(chapel, Vector3(-8.27, 9.52, z), Vector3.BACK * 0.02)


func test_only_the_four_oil_lamps_light_the_closed_chapel() -> void:
	var chapel := await _spawn()
	var mural := chapel.get_node("CryptMural") as MeshInstance3D
	var sources: Array[NodePath] = [
		^"SanctuaryLamp/Wick", ^"Vigil/Left/Wick", ^"Vigil/Right/Wick", ^"Vigil/High/Wick"
	]
	for light: OmniLight3D in chapel.find_children("*", "OmniLight3D", true, false):
		if light.light_energy == 0.0:
			continue
		var path := chapel.get_path_to(light)
		assert_bool(sources.has(path)).override_failure_message("Luz sin lámpara en %s" % path).is_true()
		sources.erase(path)
		assert_bool(light.has_node("Flame")).is_true()
		assert_int(light.light_cull_mask & mural.layers).is_equal(0)
	assert_bool(sources.is_empty()).is_true()
	for part: String in ["SanctuaryLamp", "Vigil"]:
		var lamps := chapel.get_node(part)
		assert_bool(lamps.find_children("*", "CollisionObject3D", true, false).is_empty()).is_true()


func test_window_gain_applies_to_direct_and_diffuse_daylight_only() -> void:
	var chapel := await _spawn()
	var sun := chapel.get_node("Sun") as DirectionalLight3D
	var environment := (chapel.get_node("WorldEnvironment") as WorldEnvironment).environment
	var compatibility := RenderingServer.get_current_rendering_method() == "gl_compatibility"
	var baseline := 1.47 if compatibility else 3.1
	assert_float(sun.light_energy).is_equal_approx(baseline * 1.07, 0.0001)
	assert_float(environment.ambient_light_energy).is_equal_approx(0.197 if compatibility else 0.115, 0.0001)
	var rays := chapel.get_node("Sunbeams/Rays") as MultiMeshInstance3D
	var material := (rays.multimesh.mesh as QuadMesh).material as ShaderMaterial
	var gain: float = material.get_shader_parameter("window_gain")
	assert_float(gain).is_equal_approx(1.07, 0.0001)
	for key: String in ["lime", "stone", "tile", "paint", "wood"]:
		var surface: ShaderMaterial = chapel.get(key)
		var diffuse: float = surface.get_shader_parameter("window_gain")
		assert_float(diffuse).is_equal_approx(gain, 0.0001)
