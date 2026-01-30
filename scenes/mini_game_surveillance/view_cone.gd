extends Area2D

@export var turn_speed := 0.2

var mouse_x_axis: float = 0.0


func _input(event):
	if event is InputEventMouseMotion:
		mouse_x_axis = clamp(event.relative.x / 50.0, -1.0, 1.0)
		rotate(mouse_x_axis * turn_speed)
		rotation = clamp(
			rotation,
			deg_to_rad(-70),
			deg_to_rad(70),
		)
