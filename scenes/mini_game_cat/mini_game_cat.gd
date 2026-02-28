extends MiniGame

enum ToyState {
	IDLE,
	PLAY,
}

@export var sensitivity_mod: float = 1.0

#@export var cat_speed_walk: float = 50
#@export var cat_speed_run: float = 50
#@export var jumps: Array[float] = [
#-300.0,
#-400.0,
#-500.0,
#]
#@export var jump_timers: Array[float] = [
#1.0,
#3.0,
#5.0,
#]
var toy_limits: Vector2 = Vector2(40, 155)
var move: float = 0.0
var old_position_y: float
var toy_state: ToyState = ToyState.IDLE

@onready var toy_node: Node2D = $Toy
@onready var toy_animated_sprite_node: AnimatedSprite2D = $Toy/AnimatedSprite2D
@onready var moving_timer_node: Timer = $Toy/Moving
@onready var spawn_safe_timer: Timer = $SpawnSafeTimer
@onready var cat_1: CharacterBody2D = $Cats/Cat
@onready var cats: Array = [
	cat_1,
]


#func _process(delta: float) -> void:
#match toy_state:
#ToyState.IDLE:
#for cat in cats:
#cat.interest_down(delta * sensitivity_mod)
#ToyState.PLAY:
#for cat in cats:
#cat.interest_up(delta * sensitivity_mod)
func _input(event):
	if can_process():
		if event is InputEventMouseMotion:
			old_position_y = toy_node.position.y
			move = event.relative.y * sensitivity_mod
			if move + toy_node.position.y > toy_limits.y:
				toy_node.position.y = toy_limits.y
			elif move + toy_node.position.y < toy_limits.x:
				toy_node.position.y = toy_limits.x
			else:
				toy_node.position.y += move
			if toy_node.position.y != old_position_y:
				moving_timer_node.start()
				toy_animated_sprite_node.play("play")
				toy_state = ToyState.PLAY


func game_specific_restart() -> void:
	for cat in cats:
		cat.load_setup()
	toy_animated_sprite_node.play("idle")
	toy_state = ToyState.IDLE


func _on_moving_timeout() -> void:
	toy_animated_sprite_node.play("idle")
	toy_state = ToyState.IDLE


func _on_hunt_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		body.make_cat_targeting()


func _on_cat_looking_for_target(cat_node: CharacterBody2D) -> void:
	cat_node.update_aim(toy_node.position)
	cat_node.make_cat_hunt_jump()


func _on_toy_2d_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and spawn_safe_timer.is_stopped():
		spawn_safe_timer.start()
		fail()


func _on_back_to_real_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		body.back_to_real_world()

	#func _on_cat_fall_asleep(_cat_node: CharacterBody2D) -> void:
	#fail()
