extends MiniGame

@export var person_speed: float = 50

var paths: Array[PathFollow2D]
var lockers: Array
var current_path: PathFollow2D
var person_previous_position: Vector2 = Vector2.ZERO
var person_movement: Vector2 = Vector2.ZERO

@onready var person: Node2D = $Person
@onready var path_zero: PathFollow2D = $PersonDispenser/Paths/Zero/PathFollow2D
@onready var path_first: PathFollow2D = $PersonDispenser/Paths/First/PathFollow2D
@onready var path_second: PathFollow2D = $PersonDispenser/Paths/Second/PathFollow2D
@onready var path_third: PathFollow2D = $PersonDispenser/Paths/Third/PathFollow2D
@onready var path_fourth: PathFollow2D = $PersonDispenser/Paths/Fourth/PathFollow2D
@onready var person_dispenser: Node2D = $PersonDispenser
@onready var person_animation_tree: AnimationTree = $Person/AnimationTree


func _ready() -> void:
	super._ready()
	paths = [path_zero, path_first, path_second, path_third, path_fourth]
	lockers = $FirstRow.get_children()
	close_all_doors()
	start_person()


func _process(delta: float) -> void:
	if can_process():
		current_path.progress += person_speed * delta
		person_movement = current_path.position - person_previous_position
		person_animation_tree.set("parameters/blend_position", person_movement)
		person_previous_position = current_path.position


func _input(_event):
	if can_process():
		if Input.is_action_pressed("e"):
			close_all_doors()


func close_all_doors() -> void:
	for locker in lockers:
		locker.close()


func start_person() -> void:
	current_path = paths.pick_random()
	current_path.progress = 0
	person.call_deferred("reparent", current_path)
	person.set_deferred("position", Vector2.ZERO)
	#person.reparent(current_path)


func game_specific_restart() -> void:
	start_person()


func _on_endpoint_area_entered(_area: Area2D) -> void:
	start_person()


func _on_locker_bumped_into_door() -> void:
	fail()
