class_name MiniGame
extends Node2D

signal mini_game_failed(mini_game: MiniGame)

enum State {
	NOT_STARTED,
	PREPARING,
	RUNNING,
	PAUSE,
	FAIL,
}

@export var state: State = State.NOT_STARTED

var preparation_timer_leng: int


func setup(preparation_timer_leng_parameter: int) -> void:
	preparation_timer_leng = preparation_timer_leng_parameter


func change_state(new_state: State) -> void:
	if state != new_state:
		state = new_state


func start() -> void:
	var prepare_timer: Timer = Timer.new()
	prepare_timer.one_shot = true
	prepare_timer.wait_time = preparation_timer_leng
	add_child(prepare_timer)
	prepare_timer.timeout.connect(run)
	prepare_timer.start()
	change_state(State.PREPARING)


func run() -> void:
	change_state(State.RUNNING)


func fail() -> void:
	change_state(State.FAIL)
	mini_game_failed.emit(self)
	print("fail_%s" % str(self))
