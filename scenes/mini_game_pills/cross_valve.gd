extends AnimatableBody2D

@export var angular_speed: float = PI * 1

var rotation_state: bool = false
var target_rotation: float


func _ready():
	target_rotation = rotation


func _physics_process(delta):
	if not rotation_state:
		return

	var diff: float = wrapf(target_rotation - rotation, -PI, PI)
	var step: float = angular_speed * delta

	if abs(diff) <= step:
		rotation = target_rotation
		rotation_state = false
	else:
		rotation += sign(diff) * step


func do_rotate() -> void:
	target_rotation = rotation - PI / 2
	rotation_state = true
