extends Node2D

enum State {
	IDLE,
	FEEDING,
	PAUSE,
}

const COLOR_GREEN := Color.GREEN
const COLOR_RED := Color.RED

var state: State = State.IDLE
var initial_grow: float = 100.0
var grow: float
var fade_away_speed: float = 10.0
var feed_speed: float = 50.0
var limit: Vector2 = Vector2(0, 200)
var distance: float
var center_point: float

@onready var label: Label = $Label


func _ready() -> void:
	grow = initial_grow
	distance = (abs(limit.y - limit.x)) / 2
	center_point = limit.x + (abs(limit.y - limit.x)) / 2


func _process(delta: float) -> void:
	if state != State.PAUSE:
		if state == State.FEEDING:
			feed(feed_speed * delta)
		fade_away(fade_away_speed * delta)
		update_label()


func _input(_event):
	if can_process():
		if state != State.PAUSE:
			if Input.is_action_pressed("space"):
				state = State.FEEDING
			else:
				state = State.IDLE


func setup(fade_away_speed_parameter: float) -> void:
	fade_away_speed = fade_away_speed_parameter


func feed(nutrition: float) -> void:
	grow += nutrition


func fade_away(fade_amount: float) -> void:
	grow -= fade_amount


func update_label() -> void:
	label.text = "%.3f" % grow
	label.label_settings.font_color = get_color()


func is_dead() -> bool:
	if grow > limit.y or grow < limit.x:
		return true
	else:
		return false


func get_color() -> Color:
	var t: float = clamp(abs(grow - center_point) / distance, 0.0, 1.0)
	return COLOR_GREEN.lerp(COLOR_RED, t)
