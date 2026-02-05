extends Node2D

signal pump(value: float)

@export var pump_speed: float = 0.3
@export var pump_modificator: float = 5

var mouse_y_axis: float = 0.0
var prev_progress_bar_value: float
var pumped: float

@onready var progress_bar = $ProgressBar


func _input(event):
	if can_process():
		if event is InputEventMouseMotion:
			prev_progress_bar_value = progress_bar.value
			mouse_y_axis = event.relative.y
			progress_bar.value += mouse_y_axis * pump_speed * -1
			pumped = (progress_bar.value - prev_progress_bar_value) * pump_modificator
			if pumped < 0:
				pump.emit(pumped * -1)
