extends MiniGame

@export var turn_speed := 0.2

var limit_x: Vector2 = Vector2(30, 260)
var limit_y: Vector2 = Vector2(30, 130)
var time_to_wait_min: float = 0
var time_to_wait_max: float = 10
var target_speed: float = 30
var tween: Tween
var mouse_x_axis := 0.0

@onready var view_cone = $ViewCone


func _ready() -> void:
	super._ready()
	start_stranding()


func _process(_delta: float) -> void:
	if can_process():
		$WarningTimer/Label.text = "%.2f" % $WarningTimer/Timer.time_left


func _input(event):
	if can_process():
		if event is InputEventMouseMotion:
			mouse_x_axis = clamp(event.relative.x / 50.0, -1.0, 1.0)
			view_cone.rotate(mouse_x_axis * turn_speed)
			view_cone.rotation = clamp(
				view_cone.rotation,
				deg_to_rad(-70),
				deg_to_rad(70),
			)


func game_specific_restart() -> void:
	$WarningTimer/Timer.start()
	$WarningTimer/Timer.stop()
	start_stranding()


func get_random_point() -> Vector2:
	return Vector2(
		randf_range(limit_x.x, limit_x.y),
		randf_range(limit_y.x, limit_y.y),
	)


func get_random_time_to_wait() -> float:
	return randf_range(time_to_wait_min, time_to_wait_max)


func start_stranding() -> void:
	var destination_point: Vector2 = get_random_point()
	var distance: float = position.distance_to(destination_point)
	var time_to_new_pos: float = distance / target_speed

	if tween:
		tween.kill()
	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUINT)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		$Target,
		"position",
		destination_point,
		time_to_new_pos,
	)

	tween.tween_interval(get_random_time_to_wait())

	tween.finished.connect(start_stranding)


func _on_target_area_exited(_area: Area2D) -> void:
	$WarningTimer/Timer.start()
	$WarningTimer/Label.visible = true


func _on_target_area_entered(_area: Area2D) -> void:
	$WarningTimer/Timer.stop()
	$WarningTimer/Label.visible = false


func _on_warning_timer_timer_timeout() -> void:
	fail()
