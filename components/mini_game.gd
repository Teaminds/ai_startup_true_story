class_name MiniGame
extends Node2D

#signal mini_game_started(mini_game: MiniGame)
signal mini_game_failed(mini_game: MiniGame)
signal mini_game_paused(mini_game: MiniGame)
signal mini_game_changed_state(from_state: State, to_state: State, mini_game: MiniGame)

enum State {
	NOT_STARTED,
	RUNNING,
	PAUSED,
	FAIL,
}

@export var state: State = State.NOT_STARTED


func _ready() -> void:
	mini_game_changed_state.connect(change_state_result)
	disable_minigame(self)


func change_state(new_state: State) -> void:
	if state != new_state:
		var old_state: State = state
		state = new_state
		mini_game_changed_state.emit(old_state, state, self)


func pause() -> void:
	change_state(State.PAUSED)


func resume() -> void:
	change_state(State.RUNNING)


func run() -> void:
	change_state(State.RUNNING)


func fail() -> void:
	change_state(State.FAIL)


func restart() -> void:
	activate_minigame(self)
	game_specific_restart()
	disable_minigame(self)
	state = State.NOT_STARTED


func game_specific_restart() -> void:
	pass


func is_running() -> bool:
	return state == State.RUNNING


func change_state_result(_from_state_parameter: State, to_state_parameter: State, mini_game_parameter: MiniGame) -> void:
	match to_state_parameter:
		State.RUNNING:
			mini_game_parameter.process_mode = Node.PROCESS_MODE_INHERIT
			call_deferred("activate_minigame", mini_game_parameter)
			#mini_game_parameter.mini_game_resumed.emit(self)
		State.PAUSED:
			mini_game_parameter.mini_game_paused.emit(self)
			call_deferred("disable_minigame", mini_game_parameter)
			#mini_game_parameter.process_mode = Node.PROCESS_MODE_DISABLED
		State.FAIL:
			mini_game_parameter.mini_game_failed.emit(self)
			call_deferred("disable_minigame", mini_game_parameter)
			#mini_game_parameter.process_mode = Node.PROCESS_MODE_DISABLED


func disable_minigame(mini_game_parameter: MiniGame):
	mini_game_parameter.process_mode = Node.PROCESS_MODE_DISABLED


func activate_minigame(mini_game_parameter: MiniGame):
	mini_game_parameter.process_mode = Node.PROCESS_MODE_INHERIT
