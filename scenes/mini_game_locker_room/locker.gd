extends Control

signal bumped_into_door
signal door_opened

var opened: bool = false

@onready var closed_door: Panel = $ClosedDoor
@onready var opened_door: Polygon2D = $OpenedDoor
@onready var opened_door_collision_shape: CollisionShape2D = $Obstacle/CollisionShape2D
@onready var sprite2d: Sprite2D = $Sprite2D


func open() -> void:
	if not opened:
		opened = true
		sprite2d.frame = 1
		#closed_door.visible = false
		#opened_door.visible = true
		#opened_door_collision_shape.disabled = true
		opened_door_collision_shape.set_deferred("disabled", false)
		print("Кто-то открыл холодильник")


func close() -> void:
	if opened:
		opened = false
		sprite2d.frame = 0
		#closed_door.visible = true
		#opened_door.visible = false
		opened_door_collision_shape.disabled = true


func _on_open_sensor_area_entered(_area: Area2D) -> void:
	open()
	door_opened.emit()
	print("Кто-то нажал на опенсенсор")


func _on_obstacle_area_entered(_area: Area2D) -> void:
	bumped_into_door.emit()
