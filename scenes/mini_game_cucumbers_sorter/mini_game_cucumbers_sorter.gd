extends MiniGame

@export var spawn_pos_shift_x_from: float = 0
@export var spawn_pos_shift_x_to: float = 0
@export var spawn_pos_shift_y_from: float = 0
@export var spawn_pos_shift_y_to: float = 0
@export var spawn_timer_from: float = 0
@export var spawn_timer_to: float = 0

@onready var spawn_point: Node2D = $SpawnPoint
@onready var spawn_timer: Timer = $SpawnPoint/SpawnTimer
@onready var cucumber_scene: PackedScene = preload("res://scenes/mini_game_cucumbers_sorter/cucumber.tscn")
@onready var cucumbers_node: Node2D = $Cucumbers
@onready var boxes: Node2D = $Boxes
@onready var start_spawn_points_node: Node2D = $StarSpawnPoints


func _ready() -> void:
	super._ready()
	start_fill_up()

	#func _input(event: InputEvent) -> void:
	#if can_process():
	#if event.is_action_pressed("e"):
	#box_change()


func game_specific_restart() -> void:
	for cucumber in cucumbers_node.get_children():
		cucumber.queue_free()
	start_fill_up()


func start_fill_up() -> void:
	for start_spawn_point in start_spawn_points_node.get_children():
		spawn_a_cucumber(start_spawn_point.position)


func spawn_a_cucumber(spawn_position: Vector2) -> void:
	var new_cucumber = cucumber_scene.instantiate()
	new_cucumber.position = spawn_position
	new_cucumber.position.x += randf_range(spawn_pos_shift_x_from, spawn_pos_shift_x_to)
	new_cucumber.position.y += randf_range(spawn_pos_shift_y_from, spawn_pos_shift_y_to)
	cucumbers_node.add_child(new_cucumber)
	new_cucumber.check()
	spawn_timer.start(randf_range(spawn_timer_from, spawn_timer_to))


func box_check(cucumber: Area2D, box_type: int) -> void:
	if cucumber.get("is_cucumber"):
		if cucumber.get("cucumber_type") != box_type:
			fail()
		cucumber.queue_free()


func box_change() -> void:
	if can_process():
		boxes.boxes_change()


func _on_spawn_timer_timeout() -> void:
	spawn_a_cucumber(spawn_point.position)


func _on_boxes_box_income_long(income: Area2D) -> void:
	box_check(income, 1)


func _on_boxes_box_income_short(income: Area2D) -> void:
	box_check(income, 0)


func _on_boxes_box_income_fat(income: Area2D) -> void:
	box_check(income, 2)
