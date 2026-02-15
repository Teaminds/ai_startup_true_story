extends Node2D

enum State {
	IDLE,
	FEEDING,
	PAUSE,
}
enum BathState {
	NORMAL,
	COLD,
	SUPER_COLD,
	HOT,
	SUPER_HOT,
}

const COLOR_GREEN := Color.GREEN
const COLOR_RED := Color.RED

@export var initial_grow: float
@export var fade_away_speed: float
@export var feed_speed: float
@export var limit: Vector2
@export var cold_treshold: float
@export var super_cold_treshold: float
@export var hot_treshold: float
@export var super_hot_treshold: float

var bath_state: BathState = BathState.NORMAL
var state: State = State.IDLE
var grow: float
var distance: float
var center_point: float

@onready var animation_node: AnimatedSprite2D = $AnimatedSprite2D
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
		bath_state_update()


func _input(_event):
	if can_process():
		if state != State.PAUSE:
			if Input.is_action_pressed("space"):
				state = State.FEEDING
			else:
				state = State.IDLE


func update_animation(animation_name: String) -> void:
	var current_rate = animation_node.get_frame()
	var current_progress = animation_node.get_frame_progress()
	animation_node.play(animation_name)
	animation_node.set_frame_and_progress(current_rate, current_progress)


func bath_state_update() -> void:
	if grow >= super_hot_treshold and bath_state != BathState.SUPER_HOT:
		bath_state = BathState.SUPER_HOT
		update_animation("super_hot")
	elif grow >= hot_treshold and bath_state != BathState.HOT:
		bath_state = BathState.HOT
		update_animation("hot")
	elif grow <= super_cold_treshold and bath_state != BathState.SUPER_COLD:
		bath_state = BathState.SUPER_COLD
		update_animation("super_cold")
	elif grow <= cold_treshold and bath_state != BathState.COLD:
		bath_state = BathState.COLD
		update_animation("cold")
	elif bath_state != BathState.NORMAL:
		bath_state = BathState.NORMAL
		update_animation("normal")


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
