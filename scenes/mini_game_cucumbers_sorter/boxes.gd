extends Node2D

signal box_income_short(income: Area2D)
signal box_income_long(income: Area2D)
signal box_income_fat(income: Area2D)

enum boxes_states { LEFT, CENTER, RIGHT }

var box_width: int = 40
var boxes_posisions: Dictionary
var boxes_state: boxes_states = boxes_states.CENTER
var force_left: bool = false
var force_right: bool = false

@onready var boxes_width: Dictionary[int, float] = {
	0: $BoxShort/Area2D/CollisionShape2D.shape.size.x,
	1: $BoxLong/Area2D/CollisionShape2D.shape.size.x,
}


func _ready() -> void:
	var cur_pos = position.x
	boxes_posisions.set(boxes_states.LEFT, cur_pos - box_width)
	boxes_posisions.set(boxes_states.CENTER, cur_pos)
	boxes_posisions.set(boxes_states.RIGHT, cur_pos + box_width)


func _input(_event):
	if can_process():
		if Input.is_action_pressed("left") and Input.is_action_pressed("right"):
			if boxes_state != boxes_states.CENTER:
				boxes_state = boxes_states.CENTER
				boxes_move(boxes_state)
		elif Input.is_action_pressed("left"):
			if boxes_state != boxes_states.LEFT:
				boxes_state = boxes_states.LEFT
				boxes_move(boxes_state)
		elif Input.is_action_pressed("right"):
			if boxes_state != boxes_states.RIGHT:
				boxes_state = boxes_states.RIGHT
				boxes_move(boxes_state)
		else:
			if boxes_state != boxes_states.CENTER:
				boxes_state = boxes_states.CENTER
				boxes_move(boxes_state)


func tilt_left() -> void:
	boxes_state = boxes_states.LEFT


func tilt_right() -> void:
	boxes_state = boxes_states.RIGHT


func boxes_move(where: boxes_states) -> void:
	position.x = boxes_posisions[where]

	#func boxes_change() -> void:
	#if can_process():
	#match boxes_state:
	#boxes_states.LEFT:
	#move_right(boxes_width[boxes_states.LEFT])
	#boxes_state = boxes_states.RIGHT
	#boxes_states.RIGHT:
	#move_left(boxes_width[boxes_states.RIGHT])
	#boxes_state = boxes_states.LEFT


#
#
#func move_left(step: float) -> void:
#position.x -= step
#
#
#func move_right(step: float) -> void:
#position.x += step
func _on_fat_area_entered(area: Area2D) -> void:
	box_income_fat.emit(area)


func _on_short_area_entered(area: Area2D) -> void:
	box_income_short.emit(area)


func _on_long_area_entered(area: Area2D) -> void:
	box_income_long.emit(area)
