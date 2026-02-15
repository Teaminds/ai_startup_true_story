extends MiniGame

@export var obstacle_positions: Array[Vector2] = [
	Vector2(350, 30),
	Vector2(350, 90),
	Vector2(350, 135),
]
@export var obstacle_speed: float = 50
@export var obstacle_timer_from: float = 3
@export var obstacle_timer_to: float = 7

var time_from_last_obstacle: float = 0
var time_to_next_obstacle: float
var obstacle_scene = preload("res://scenes/mini_game_drone/obstacle.tscn")

@onready var obstacles: Node2D = $Obstacles
@onready var road: Node2D = $Road


func _physics_process(delta: float) -> void:
	if can_process():
		time_from_last_obstacle += delta
		if time_from_last_obstacle >= time_to_next_obstacle:
			add_obstacle()
		road.position.x -= (obstacle_speed * 2) * delta


func on_collision() -> void:
	fail()


func game_specific_restart() -> void:
	for obstacle in obstacles.get_children():
		obstacle.queue_free()


func update_time_to_next_obstacle() -> void:
	time_to_next_obstacle = randf_range(obstacle_timer_from, obstacle_timer_to)


func add_obstacle() -> void:
	var obstacle = obstacle_scene.instantiate()
	obstacle.setup(obstacle_speed)
	obstacle.position = obstacle_positions.pick_random()
	obstacle.fail.connect(on_collision)
	$Obstacles.add_child(obstacle)
	time_from_last_obstacle = 0
	update_time_to_next_obstacle()


func change_up(new_speed: float) -> void:
	obstacle_speed = new_speed


func _on_disappearing_place_area_entered(area: Area2D) -> void:
	$DisappearingPlace/FreeTimer.start()
	$DisappearingPlace/FreeTimer.timeout.connect(area.queue_free)


func _on_road_end_sensor_area_entered(_area: Area2D) -> void:
	road.position.x = 0
