extends HBoxContainer

signal new_best_run

enum State {
	RUN,
	PAUSE,
}

var curent_run_seconds: float = 0.0
var best_run_seconds: float = 0.0
var best_run_milliseconds: int = 0
var state = State.PAUSE
var old_best_run_second: float

@onready var current_run: Label = $CurrentRun
@onready var best_run: Label = $BestRun


func _ready() -> void:
	start()


func _process(delta: float) -> void:
	if state == State.RUN:
		curent_run_seconds += delta
		update_current_run()
		if curent_run_seconds > best_run_seconds:
			best_run_seconds = curent_run_seconds
			update_best_run()


func update_current_run() -> void:
	current_run.text = seconds_to_str(curent_run_seconds)


func update_best_run() -> void:
	best_run.text = seconds_to_str(best_run_seconds)


func seconds_to_str(time_sec: float) -> String:
	var minutes: int = floor(time_sec / 60)
	var seconds: int = floor(time_sec - minutes * 60)
	var milliseconds: int = floor((time_sec - minutes * 60 - seconds) * 1000)
	return "%d:%02d.%03d" % [minutes, seconds, milliseconds]


func seconds_to_milliseconds(time_sec: float) -> int:
	return floor(time_sec * 1000)


func start() -> void:
	old_best_run_second = best_run_seconds
	state = State.RUN
	curent_run_seconds = 0.0


func pause() -> void:
	check_if_best_run_changed()
	state = State.PAUSE


func check_if_best_run_changed() -> void:
	if old_best_run_second < best_run_seconds:
		best_run_milliseconds = seconds_to_milliseconds(best_run_seconds)
		new_best_run.emit()


func resume() -> void:
	state = State.RUN


func restart() -> void:
	check_if_best_run_changed()
	start()


func setup_milliseconds(best_run_parameter: int) -> void:
	best_run_seconds = float(float(best_run_parameter) / 1000)


func setup(best_run_parameter: float) -> void:
	best_run_seconds = best_run_parameter
