extends PanelContainer

signal mini_game_place_start()

enum State {
	NOT_STARTED,
	STARTED,
	RUNNING,
	PAUSED,
	FAIL,
}

@export var state: State = State.NOT_STARTED
@export var awaiting_timer: float = 1

var mini_game: MiniGame

@onready var awaiting_node: ColorRect = $Awaiting
@onready var starting_node: ColorRect = $Starting
@onready var starting_label_node: Label = $Starting/Label
@onready var starting_animation_player_node: AnimationPlayer = $Starting/Label/AnimationPlayer
@onready var awaiting_timer_node: Timer = $Awaiting/AwaitingTimer
@onready var starting_timer_node: Timer = $Starting/StartingTimer


func _ready() -> void:
	awaiting_timer_node.wait_time = awaiting_timer
	find_and_attach_minigame()


func find_and_attach_minigame() -> void:
	var children: Array = get_children()
	for child in children:
		if child is MiniGame:
			mini_game = child
			mini_game.mini_game_failed.connect(fail)
			return


func start() -> void:
	awaiting_node.visible = false
	starting_animation_player_node.play("Start")
	starting_timer_node.start()
	state = State.STARTED


func run() -> void:
	starting_node.visible = false
	mini_game.run()
	state = State.RUNNING


func pause() -> void:
	starting_node.visible = false
	mini_game.pause()
	state = State.PAUSED


func resume() -> void:
	mini_game.run()
	state = State.RUNNING


func fail() -> void:
	state = State.FAIL


func _on_awaiting_timer_timeout() -> void:
	start()


func _on_starting_timer_timeout() -> void:
	run()
