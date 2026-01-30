extends Node2D

@export var direction: Vector2
@export var speed: float


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.get("is_cucumber") == true:
		area.change_impulse_by(direction)
		area.add_speed(speed)
		area.put_on_belt()


func _on_area_2d_area_exited(area: Area2D) -> void:
	if area.get("is_cucumber") == true:
		area.change_impulse_by(direction * -1)
		area.remove_speed(speed)
		area.put_off_belt()
