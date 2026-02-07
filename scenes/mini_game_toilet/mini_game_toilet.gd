extends MiniGame

enum ToiletState { CLOSED, DOWN, UP }

@export var person_speed: float = 40

var toilet_state: ToiletState = ToiletState.DOWN
var toilet_is_dirty: bool
var in_action: bool
var actions_queue: int
var person_paused: bool

@onready var toilet_state_label: Label = $Toilet/ToiletStateLabel
@onready var toilet_dirtiness_label: Label = $Toilet/ToiletDirtinessLabel
@onready var door: Node2D = $Door
@onready var door_panel: Panel = $Door/Panel
@onready var door_panel_closed_res = preload("res://scenes/mini_game_door/door_panel_close.tres")
@onready var door_panel_open_res = preload("res://scenes/mini_game_door/door_panel_open.tres")
@onready var path_to_toilet: PathFollow2D = $PeopleDispenser/Path2D/PathFollow2D
@onready var person: Node2D = $PeopleDispenser/Path2D/PathFollow2D/Person
@onready var timer_inside: Timer = $PeopleDispenser/TimerInside
@onready var timer_outside: Timer = $PeopleDispenser/TimerOutside


func _ready() -> void:
	super._ready()
	setup()


func _process(delta: float) -> void:
	if can_process():
		if actions_queue > 0 and not in_action:
			do_toilet_cicle_step()
		if not person_paused:
			path_to_toilet.progress += person_speed * delta


func _input(_event):
	if can_process():
		if Input.is_action_pressed("rmb"):
			increase_queue()


func randomize_toilet() -> void:
	set_toilet_state(
		[
			ToiletState.CLOSED,
			ToiletState.DOWN,
			ToiletState.UP,
		].pick_random(),
	)

	toilet_is_dirty = [true, false].pick_random()
	update_labels()


func setup() -> void:
	randomize_toilet()
	in_action = false
	actions_queue = 0
	person_paused = false
	update_labels()


func do_toilet_cicle_step() -> void:
	if actions_queue > 0 and not in_action:
		start_action()
		match toilet_state:
			ToiletState.UP:
				set_toilet_state(ToiletState.CLOSED)
				toilet_is_dirty = false
			ToiletState.CLOSED:
				set_toilet_state(ToiletState.DOWN)
			ToiletState.DOWN:
				set_toilet_state(ToiletState.UP)
		end_action()
		update_labels()


func set_toilet_state(new_toilet_state: ToiletState) -> void:
	toilet_state = new_toilet_state


func start_action() -> void:
	in_action = true


func end_action() -> void:
	actions_queue -= 1
	in_action = false


func increase_queue() -> void:
	actions_queue += 1


func update_labels() -> void:
	var labels_colors: Dictionary[String, Color] = {
		"GOOD": Color.GREEN,
		"BAD": Color.RED,
	}
	if toilet_is_dirty:
		toilet_dirtiness_label.text = "DIRTY"
	else:
		toilet_dirtiness_label.text = "CLEAN"
	match toilet_state:
		ToiletState.UP:
			toilet_state_label.text = "UP"
		ToiletState.DOWN:
			toilet_state_label.text = "DOWN"
		ToiletState.CLOSED:
			toilet_state_label.text = "CLOSED"
	if is_toilet_good():
		toilet_state_label.label_settings.font_color = labels_colors["GOOD"]
	else:
		toilet_state_label.label_settings.font_color = labels_colors["BAD"]


func open_door() -> void:
	door_panel.add_theme_stylebox_override("panel", door_panel_open_res)


func close_door() -> void:
	door_panel.add_theme_stylebox_override("panel", door_panel_closed_res)


func is_toilet_good() -> bool:
	return toilet_state == ToiletState.DOWN and not toilet_is_dirty


func toilet_check() -> void:
	if not is_toilet_good():
		fail()


func game_specific_restart() -> void:
	path_to_toilet.progress = 0


func _on_outside_area_area_entered(_area: Area2D) -> void:
	person_paused = true
	timer_inside.start()


func _on_inside_area_area_entered(_area: Area2D) -> void:
	toilet_check()
	close_door()
	person_paused = true
	timer_inside.start()
	randomize_toilet()


func _on_inside_area_area_exited(_area: Area2D) -> void:
	open_door()


func _on_timer_outside_timeout() -> void:
	person_paused = false


func _on_timer_inside_timeout() -> void:
	person_paused = false
	setup()
