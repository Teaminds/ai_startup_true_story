extends Area2D

signal fail

enum State {
	ALERT,
	MOVING,
	PAUSE,
}

var direction: Vector2 = Vector2(-1, 0)
var speed: float = 0
var speed_stop: float = 0
var speed_moving: float
var state: State = State.ALERT

@onready var warning_node: AnimatedSprite2D = $Warning


func _physics_process(delta: float) -> void:
	if state != State.PAUSE:
		position += direction * speed * delta


func setup(speed_parameter: int) -> void:
	speed_moving = speed_parameter


func pause() -> void:
	state = State.PAUSE
	speed = speed_stop


func start() -> void:
	state = State.MOVING
	speed = speed_moving


func _on_timer_timeout() -> void:
	start()
	warning_node.visible = false


func _on_body_entered(_body: Node2D) -> void:
	fail.emit()
