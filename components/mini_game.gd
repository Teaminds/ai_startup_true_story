class_name MiniGame
extends Node2D

signal mini_game_started(mini_game: MiniGame)
signal mini_game_resumed(mini_game: MiniGame)
signal mini_game_failed(mini_game: MiniGame)
signal mini_game_paused(mini_game: MiniGame)

enum State {
	NOT_STARTED,
	RUNNING,
	PAUSED,
	FAIL,
}

@export var state: State = State.NOT_STARTED


func change_state(new_state: State) -> void:
	if state != new_state:
		state = new_state


func pause() -> void:
	change_state(State.PAUSED)
	mini_game_paused.emit(self)


func resume() -> void:
	change_state(State.RUNNING)
	mini_game_resumed.emit(self)


func run() -> void:
	change_state(State.RUNNING)
	mini_game_started.emit(self)


func fail() -> void:
	change_state(State.FAIL)
	mini_game_failed.emit(self)
	print("fail_%s" % str(self))


func is_running() -> bool:
	return state == State.RUNNING
