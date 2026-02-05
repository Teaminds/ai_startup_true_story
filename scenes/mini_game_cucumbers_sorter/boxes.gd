extends Node2D

signal box_income_short(income: Area2D)
signal box_income_long(income: Area2D)

enum boxes_states { LEFT, RIGHT }

var boxes_state: boxes_states = boxes_states.LEFT

@onready var boxes_width: Dictionary[int, float] = {
	0: $BoxShort/Area2D/CollisionShape2D.shape.size.x,
	1: $BoxLong/Area2D/CollisionShape2D.shape.size.x,
}


func boxes_change() -> void:
	if can_process():
		match boxes_state:
			boxes_states.LEFT:
				move_right(boxes_width[boxes_states.LEFT])
				boxes_state = boxes_states.RIGHT
			boxes_states.RIGHT:
				move_left(boxes_width[boxes_states.RIGHT])
				boxes_state = boxes_states.LEFT


func move_left(step: float) -> void:
	position.x -= step


func move_right(step: float) -> void:
	position.x += step


func _on_short_area_entered(area: Area2D) -> void:
	box_income_short.emit(area)


func _on_long_area_entered(area: Area2D) -> void:
	box_income_long.emit(area)
