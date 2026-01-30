extends CharacterBody2D

enum State {
	IDLE,
	MOVE_UP,
	MOVE_DOWN,
	COLLIDE,
	PAUSE,
}

@export var speed := 10000.0

var state: State = State.IDLE


func _physics_process(delta: float) -> void:
	if state != State.PAUSE and state != State.COLLIDE:
		velocity.y = speed * get_direction() * delta
		move_and_slide()


func _input(_event):
	if state != State.PAUSE:
		if Input.is_action_pressed("up") and Input.is_action_pressed("down"):
			state = State.IDLE
		elif Input.is_action_pressed("up"):
			state = State.MOVE_UP
		elif Input.is_action_pressed("down"):
			state = State.MOVE_DOWN
		else:
			state = State.IDLE


func get_direction() -> int:
	match state:
		State.IDLE:
			return 0
		State.MOVE_UP:
			return -1
		State.MOVE_DOWN:
			return 1
		State.COLLIDE:
			return 0
		_:
			return 0
