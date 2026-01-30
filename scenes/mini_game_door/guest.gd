extends Node2D

enum Source {
	FROM_INSIDE,
	FROM_OUTSIDE,
}
enum State {
	MOVING_TO,
	WAITING,
	MOVING_FROM,
	MOVING_THROUGH,
	CELEBRATE,
}
enum GuestType {
	CAT,
	DOG,
	THIEF,
	BABY,
}

var guest_type: GuestType
var state: State
var access: bool
var source: Source
var speed: float


func setup(speed_parameter: float, from_position: float) -> void:
	guest_type = GuestType.values().pick_random()
	match guest_type:
		"THIEF":
			source = Source.FROM_OUTSIDE
		"BABY":
			source = Source.FROM_INSIDE
		_:
			source = Source.values().pick_random()
	state = State.MOVING_TO
	speed = speed_parameter


func move_to() -> void:
	pass


func stop() -> void:
	state = State.WAITING


func go_through() -> void:
	state = State.MOVING_THROUGH


func go_back() -> void:
	state = State.MOVING_FROM


func celebrate() -> void:
	state = State.CELEBRATE
