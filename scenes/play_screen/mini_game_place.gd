extends PanelContainer

signal mini_game_place_failed
signal mini_game_place_started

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
@onready var fail_node: Control = $Fail
@onready var operator_node: Node2D = $Operator
@onready var operator_animation: AnimatedSprite2D = $Operator/PersonAnimation
@onready var operator_swearing_animation: AnimatedSprite2D = $Operator/Swearing
@onready var autorestart_timer: Timer = $AutoRestartTimer
@onready var income_animation_player: AnimationPlayer = $IncomeBlock/AnimationPlayer
@onready var income_1M: ColorRect = $"IncomeBlock/Income/1M"
@onready var income_10M: ColorRect = $"IncomeBlock/Income/10M"
@onready var income_animation_sprite_2d: AnimatedSprite2D = $IncomeBlockSmall/AnimatedSprite2D


func _ready() -> void:
	find_and_attach_minigame()
	prepare()


func set_awaiting_timer(awaiting_time_parameter: int) -> void:
	awaiting_timer = awaiting_time_parameter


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
	income_animation_sprite_2d.play("one")
	income_animation_sprite_2d.visible = true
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
	if immediat_start:
		awaiting_timer_node.wait_time = 0.00001
	awaiting_timer_node.start()
	fail_node.visible = false
	state = State.NOT_STARTED
	income_1M.visible = true
	income_10M.visible = false
	mini_game.disable_minigame()


func start() -> void:
	awaiting_node.visible = false
	income_animation_sprite_2d.visible = true
	#starting_animation_player_node.play("Start")
	operator_animation.play("leaving")
	operator_swearing_animation.visible = true
	#operator_swearing_animation.animation = "start"
	operator_swearing_animation.play("start")
	#operator_swearing_animation.frame = 0
	starting_timer_node.start()
	state = State.STARTED
	mini_game_place_started.emit()


func run() -> void:
	operator_node.visible = false
	#starting_node.visible = false
	income_animation_sprite_2d.play("three")
	mini_game.run()
	state = State.RUNNING
	income_1M.visible = false
	income_10M.visible = true


func transfer_tass_background_texture(texture_var_parameter: ImageTexture) -> void:
	mini_game.place_tass_background_texture(texture_var_parameter)


func pause() -> void:
	#if state == State.FAIL:
	#if state != State.FAIL:
	income_animation_sprite_2d.visible = false
	mini_game.pause()
	awaiting_timer_node.stop()
	operator_animation.pause()
	starting_timer_node.stop()
	operator_swearing_animation.pause()
	autorestart_timer.stop()
	state = State.PAUSED


func resume() -> void:
	mini_game.resume()
	state = State.RUNNING
	income_animation_sprite_2d.visible = true


func fail() -> void:
	fail_node.visible = true
	state = State.FAIL
	income_animation_sprite_2d.pause()
	mini_game_place_failed.emit()
	autorestart_timer.start()


func immediate_restart() -> void:
	var old_immediate = immediat_start
	immediat_start = true
	restart()
	immediat_start = old_immediate


func restart() -> void:
	mini_game.restart()
	prepare()


func show_income() -> void:
	income_animation_player.play("income")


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


func _on_auto_restart_timer_timeout() -> void:
	immediat_start = true
	restart()
