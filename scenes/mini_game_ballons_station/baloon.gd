extends Node2D

signal burst
signal refused
signal accepted

enum State {
	NOT_STARTED,
	RUNNING,
	PAUSED,
}

@export var min_width: float
@export var max_width: float
@export var min_height: float
@export var max_height: float
@export var value_per_square: float
@export var burst_treshold: float
@export var success_treshold: float
@export var timer_value: float
@export var stylebox_fail: StyleBox
@export var stylebox_success: StyleBox

var extra_value: float
var local_extra_value: float
var state = State.NOT_STARTED

@onready var progress_bar: ProgressBar = $ProgressBar
@onready var timer: Timer = $Timer


func setup() -> void:
	progress_bar.size.x = randf_range(min_width, max_width)
	progress_bar.size.y = randf_range(min_height, max_height)
	progress_bar.set_position(Vector2(progress_bar.size.x / -2, progress_bar.size.y * -1))
	progress_bar.value = 0
	extra_value = 0
	progress_bar.max_value = value_per_square * progress_bar.size.x * progress_bar.size.y
	colorize_fail()
	timer.wait_time = timer_value
	timer.start()


func fill_up(value) -> void:
	if will_it_burst(value):
		local_extra_value = 0
		local_extra_value = value - (progress_bar.max_value - progress_bar.value)
		progress_bar.value += value
		extra_value += local_extra_value
		colorize_fail()
		burst.emit()
	else:
		progress_bar.value += value
		if is_it_good_enough():
			colorize_success()


func will_it_burst(value) -> bool:
	if (progress_bar.value + value + extra_value) < (1 + burst_treshold) * progress_bar.max_value:
		return false
	else:
		return true


func is_it_good_enough() -> bool:
	if progress_bar.value > progress_bar.max_value * (1 - success_treshold) and progress_bar.value < progress_bar.max_value * (1 + success_treshold):
		return true
	else:
		return false


func restart() -> void:
	setup()


func colorize_success() -> void:
	progress_bar.remove_theme_stylebox_override("fill")
	progress_bar.add_theme_stylebox_override("fill", stylebox_success)


func colorize_fail() -> void:
	progress_bar.remove_theme_stylebox_override("fill")
	progress_bar.add_theme_stylebox_override("fill", stylebox_fail)


func run() -> void:
	pass


func pause() -> void:
	pass


func resume() -> void:
	pass


func _on_timer_timeout() -> void:
	if is_it_good_enough():
		accepted.emit()
		restart()
	else:
		colorize_fail()
		refused.emit()
