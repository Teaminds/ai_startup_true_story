extends Node2D

enum DoorState {
	OPENED,
	CLOSED,
}

var door_state: DoorState = DoorState.CLOSED


func open_the_door() -> void:
	door_state = DoorState.OPENED


func close_the_door() -> void:
	door_state = DoorState.CLOSED
