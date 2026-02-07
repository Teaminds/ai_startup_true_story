extends Control

signal bumped_into_door
signal door_opened

var opened: bool = false

@onready var closed_door: Panel = $ClosedDoor
@onready var opened_door: Polygon2D = $OpenedDoor
@onready var opened_door_collision_shape: CollisionShape2D = $OpenedDoor/Obstacle/CollisionShape2D
@onready var closing_timer: Timer = $OpenedDoor/ClosingTimer


func open() -> void:
	if not opened:
		opened = true
		closed_door.visible = false
		opened_door.visible = true
		#opened_door_collision_shape.disabled = true
		opened_door_collision_shape.set_deferred("disabled", false)


func close() -> void:
	if opened:
		closing_timer.start()
		opened = false
		closed_door.visible = true
		opened_door.visible = false
		opened_door_collision_shape.disabled = true


func _on_open_sensor_area_entered(_area: Area2D) -> void:
	open()
	door_opened.emit()


func _on_obstacle_area_entered(_area: Area2D) -> void:
	bumped_into_door.emit()
	print("буньк")
