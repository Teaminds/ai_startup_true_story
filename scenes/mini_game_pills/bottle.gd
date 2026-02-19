extends Node2D

@export var bottle_speed: float = 20
@export var min_pills_target: int = 1
@export var max_pills_target: int = 9

var pills_target: int
var pills_in_bottle: Array
var complete: bool = false

@onready var label: Label = $Label
@onready var area_2d: Area2D = $Area2D


func _ready() -> void:
	setup()


func _physics_process(delta: float) -> void:
	position.x += bottle_speed * delta


func setup() -> void:
	pills_target = randi_range(min_pills_target, max_pills_target)
	area_2d.set_meta("pills_in_demand", pills_target)
	label.text = "%s" % pills_target
	check()


func check() -> void:
	if pills_in_bottle.size() == pills_target and complete == false:
		complete = true
		area_2d.set_meta("complete", complete)
	elif pills_in_bottle.size() != pills_target and complete == true:
		complete = false
		area_2d.set_meta("complete", complete)


func add_pill(pill: Area2D) -> void:
	if pill.has_meta("pill") and pill.get_meta("pill") and not pills_in_bottle.has(pill):
		pills_in_bottle.append(pill)


func killpoint_check(area) -> void:
	if area.get_meta("kill_zone", false):
		queue_free()


func _on_area_2d_area_entered(area: Area2D) -> void:
	add_pill(area)
	check()
	killpoint_check(area)
