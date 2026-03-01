extends MiniGame

@export var pills_spawn_position_distorsion: float = 1

@onready var pill_scene: PackedScene = preload("res://scenes/mini_game_pills/pill.tscn")
@onready var bottle_scene: PackedScene = preload("res://scenes/mini_game_pills/bottle.tscn")
@onready var cross_valve_node: Node2D = $CrossValve
@onready var pills_dispenser_node: Node2D = $PillsDispenser
@onready var pills_in_tube_node: Node2D = $PillsInTube
@onready var await_pills_node: Area2D = $AwaitPills
@onready var pills_in_await_pills: Array = await_pills_node.get_meta("pills")
@onready var bottles_node: Node2D = $Bottles
@onready var bottles_dispenser_node: Node2D = $BottlesDispenser
@onready var indicator_sprite_node: Sprite2D = $Indicator/Sprite2D


func _ready() -> void:
	super._ready()
	add_bottle()


func _input(_event: InputEvent) -> void:
	if can_process():
		if Input.is_action_just_pressed("lmb"):
			add_pill()


func game_specific_restart() -> void:
	for pill in pills_in_tube_node.get_children():
		pill.queue_free()
	for bottle in bottles_node.get_children():
		bottle.queue_free()
	add_bottle()


func add_pill() -> void:
	var new_pill: Node2D = pill_scene.instantiate()
	new_pill.position = pills_dispenser_node.position
	new_pill.position.x += randf_range(pills_spawn_position_distorsion * -1, pills_spawn_position_distorsion)
	new_pill.rotation = -0.15
	pills_in_tube_node.add_child(new_pill)


func add_bottle() -> void:
	var new_bottle: Node2D = bottle_scene.instantiate()
	new_bottle.position = bottles_dispenser_node.position
	bottles_node.call_deferred("add_child", new_bottle)


func update_indicator(new_value: int) -> void:
	indicator_sprite_node.frame = new_value + 1


func check_overload_await_pills() -> void:
	if pills_in_await_pills.size() < 9:
		pass
	if pills_in_await_pills.size() == 9:
		pass
	elif pills_in_await_pills.size() >= 10 and not cross_valve_node.rotation_state:
		cross_valve_node.do_rotate()


func resume() -> void:
	super.resume()
	add_bottle()


func run() -> void:
	super.resume()
	add_bottle()


func _on_await_pills_area_entered(area: Area2D) -> void:
	if area.get_meta("pill", false):
		if not pills_in_await_pills.has(area):
			pills_in_await_pills.append(area)
			check_overload_await_pills()


func _on_valve_rotate_point_area_entered(area: Area2D) -> void:
	if area.get_meta("bottle", false) and not cross_valve_node.rotation_state:
		cross_valve_node.do_rotate()


func _on_bottle_checkpoint_area_entered(area: Area2D) -> void:
	if area.get_meta("bottle", false):
		if not area.get_meta("complete", false):
			fail()


func _on_bottle_spawn_checkpoint_area_entered(area: Area2D) -> void:
	if area.get_meta("bottle", false):
		add_bottle()


func _on_await_pills_area_exited(area: Area2D) -> void:
	if area.get_meta("pill", false):
		if pills_in_await_pills.has(area):
			pills_in_await_pills.erase(area)
			check_overload_await_pills()


func _on_indicator_update_checkpoint_area_entered(area: Area2D) -> void:
	if area.get_meta("bottle", false):
		update_indicator(area.get_meta("pills_in_demand"))
