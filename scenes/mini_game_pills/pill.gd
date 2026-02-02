extends RigidBody2D


func killpoint_check(area) -> void:
	if area.get_meta("kill_zone", false):
		queue_free()


func _on_area_2d_area_entered(area: Area2D) -> void:
	killpoint_check(area)
