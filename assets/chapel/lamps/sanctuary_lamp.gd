extends Node3D
## El anclaje está en el techo. La copa y la mecha comparten el mismo péndulo.

@export var swing_degrees := 0.25


func _ready() -> void:
	var amplitude := deg_to_rad(swing_degrees)
	var half_period := PI * sqrt(-($Wick as OmniLight3D).position.y / 9.81)
	rotation.z = -amplitude
	var swing := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	swing.tween_property(self, "rotation:z", amplitude, half_period)
	swing.tween_property(self, "rotation:z", -amplitude, half_period)
