extends PanelContainer

signal mini_game_place_failed

enum State {
	NOT_STARTED,
	STARTED,
	RUNNING,
	PAUSED,
	FAIL,
}

@export var state: State = State.NOT_STARTED
@export var awaiting_timer: float = 1
@export var immediat_start: bool = false

var mini_game: MiniGame
var mini_game_found: bool = false

@onready var awaiting_node: ColorRect = $Awaiting
@onready var starting_node: ColorRect = $Starting
@onready var starting_label_node: Label = $Starting/Label
@onready var starting_animation_player_node: AnimationPlayer = $Starting/Label/AnimationPlayer
@onready var awaiting_timer_node: Timer = $Awaiting/AwaitingTimer
@onready var starting_timer_node: Timer = $Starting/StartingTimer
@onready var fail_lense_node: ColorRect = $FailLens
@onready var operator_node: Node2D = $Operator
@onready var operator_animation: AnimatedSprite2D = $Operator/PersonAnimation
@onready var operator_swearing_animation: AnimatedSprite2D = $Operator/Swearing


func _ready() -> void:
	find_and_attach_minigame()
	prepare()


func find_and_attach_minigame() -> void:
	var children: Array = get_children()
	for child in children:
		if child is MiniGame:
			if not mini_game_found:
				mini_game = child
				mini_game.mini_game_failed.connect(_on_mini_game_failed)
				mini_game_found = true
			else:
				push_error("Too much minigames at place %s" % str(self))


func prepare() -> void:
	#starting_node.visible = true
	if not immediat_start:
		awaiting_node.visible = true
		operator_node.visible = true
		operator_animation.play("working")
		operator_swearing_animation.animation = "start"
		operator_swearing_animation.stop()
		operator_swearing_animation.visible = false
		operator_animation.animation = "working"
	if awaiting_timer > 0:
		awaiting_timer_node.wait_time = awaiting_timer
	else:
		awaiting_timer_node.wait_time = 0.00001
	awaiting_timer_node.start()
	fail_lense_node.visible = false
	state = State.NOT_STARTED
	mini_game.disable_minigame()


func start() -> void:
	awaiting_node.visible = false
	#starting_animation_player_node.play("Start")
	operator_animation.play("leaving")
	operator_swearing_animation.visible = true
	#operator_swearing_animation.animation = "start"
	operator_swearing_animation.play("start")
	#operator_swearing_animation.frame = 0
	starting_timer_node.start()
	state = State.STARTED


func run() -> void:
	operator_node.visible = false
	#starting_node.visible = false
	mini_game.run()
	state = State.RUNNING


func pause() -> void:
	if state != State.FAIL:
		mini_game.pause()
		awaiting_timer_node.stop()
		operator_animation.pause()
		operator_swearing_animation.pause()
		state = State.PAUSED


func resume() -> void:
	mini_game.resume()
	state = State.RUNNING


func fail() -> void:
	fail_lense_node.visible = true
	state = State.FAIL
	mini_game_place_failed.emit()


func restart() -> void:
	mini_game.restart()
	prepare()


func _on_awaiting_timer_timeout() -> void:
	if immediat_start:
		run()
	else:
		start()


func _on_starting_timer_timeout() -> void:
	run()


func _on_mini_game_failed(_mini_game: MiniGame) -> void:
	fail()


func _on_swearing_animation_finished() -> void:
	if operator_swearing_animation.animation == "start":
		operator_swearing_animation.play("continuing")
