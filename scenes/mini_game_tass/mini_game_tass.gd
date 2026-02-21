extends MiniGame

@export var fall_speed: float = 10
@export var recover_speed: float = 50
@export var recover_delay: float = 3

var is_idle = true

@onready var background_node: TextureRect = $TextureRect
@onready var idle_timer: Timer = $IdleTimer
@onready var progress_bar: ProgressBar = $Panel/MarginContainer/VBoxContainer/ProgressBar
@onready var background_stylebox: StyleBoxFlat = $Panel/MarginContainer/VBoxContainer/ProgressBar.get_theme_stylebox("fill")
@onready var idle_progress_bar: ProgressBar = $Panel/MarginContainer/VBoxContainer/IdleProgressBar


func _ready() -> void:
	super._ready()
	idle_timer.wait_time = recover_delay
	idle_progress_bar.max_value = recover_delay


func _process(delta: float) -> void:
	if can_process():
		if is_idle:
			progress_bar.value += recover_speed * delta
		else:
			progress_bar.value -= fall_speed * delta
			idle_progress_bar.value = idle_progress_bar.max_value - idle_timer.time_left
		if progress_bar.value <= 0:
			fail()
		_recolor_progress_bar()


func _input(event):
	if can_process():
		if _is_user_activity(event):
			_on_user_activity()


func game_specific_restart() -> void:
	progress_bar.value = progress_bar.max_value


func place_tass_background_texture(texture_var_parameter: ImageTexture) -> void:
	background_node.texture = texture_var_parameter
	pass


func _recolor_progress_bar() -> void:
	background_stylebox.bg_color = Color(1 - progress_bar.ratio, progress_bar.ratio, 0)


func _on_user_activity():
	if can_process():
		if is_idle:
			is_idle = false
		idle_timer.start()


func _is_user_activity(event: InputEvent) -> bool:
	if event is InputEventKey and event.pressed:
		return true
	if event is InputEventMouseMotion:
		return true
	if event is InputEventMouseButton and event.pressed:
		return true
	return false


func _on_idle_timer_timeout() -> void:
	is_idle = true
