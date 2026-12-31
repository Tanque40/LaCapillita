extends "res://docs/validation/t021/lamps.gd"
## Recorrido del Santísimo. Mantener las cámaras de la nave y el bautisterio
## para comparar el cambio de luz sin alterar la exposición.


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	output = args[0]
	sample = args.has("sample")
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(camera)
	await _take("altar", Vector3(0.14,1.62,-7.45), Vector3(0,1.97,-12.05), 54, Vector3(-0.58,0,-1.62))
	await _take("sanctuary", Vector3(-1.99,1.83,-10.13), Vector3(-0.89,2.4,-11.85), 42, Vector3(1.48,0.18,-0.33))
	await _take("nave", Vector3(0,1.62,10.35), Vector3(-1.6,3.4,-8.1), 68, Vector3(.36,0,-3.12))
	await _take("bautisterio", Vector3(-6.82,1.62,2.25), Vector3(-9.37,2.08,-0.25), 68, Vector3(-.86,.22,-.69))
	print("FRAMES ", frame)
	quit(1 if failed else 0)
