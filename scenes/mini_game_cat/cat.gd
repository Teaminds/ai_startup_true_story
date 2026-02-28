extends CharacterBody2D

signal looking_for_target(cat_node: CharacterBody2D)
signal fall_asleep(cat_node: CharacterBody2D)

enum CatState {
	MOVING,
	VERTICAL_JUMP,
	TARGETING,
	HUNT_JUMP,
	GETTING_SLEEPY,
	SLEEP,
}
enum CatXDirection {
	RIGHT,
	LEFT,
}
enum CatSpeed {
	WALK,
	RUN,
}

@export var cat_speed_walk: float = 60
@export var cat_speed_run: float = 100
@export var jumps: Array[float] = [
	-300.0,
	#-400.0,
	#-500.0,
]
@export var jump_timers: Array[float] = [
	5.0,
	7.0,
	9.0,
]
@export var interest_limit: Vector2 = Vector2(0, 1)
@export var interest_up_speed: float = 0.1
@export var interest_down_speed: float = -0.7

var cat_direction: CatXDirection = CatXDirection.RIGHT
var cat_state: CatState = CatState.MOVING
var cat_speed: CatSpeed = CatSpeed.WALK
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var cat_previous_x: float
var cat_previous_y: float
var on_the_plate: bool
var interest: float = 0.5
var aim: Vector2
var starter_setup: Dictionary

@onready var cat_auto_jump_timer: Timer = $AutoJumpTimer
@onready var cat_turn_cooldown: Timer = $TurnCooldown
@onready var cat_after_jump_cooldown: Timer = $AfterJumpCooldown
@onready var cat_targeting_timer: Timer = $TargetingTimer
@onready var edge_sensor: Area2D = $EdgeSensor
@onready var getting_sleepy_timer: Timer = $GettingSleepyTimer
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	velocity = Vector2(get_gravity())
	set_cat_x_speed(CatSpeed.WALK)
	save_setup()


func _physics_process(delta: float) -> void:
	#check_n_update_mood()
	cat_previous_x = position.x
	match cat_state:
		CatState.MOVING:
			velocity.x = get_cat_x_speed_as_float(cat_speed)
			velocity.y += gravity * delta
		CatState.VERTICAL_JUMP:
			velocity.x = get_cat_x_speed_as_float(cat_speed)
			if on_the_plate and cat_after_jump_cooldown.is_stopped():
				make_cat_moving()
			velocity.y += gravity * delta
		CatState.TARGETING:
			velocity = Vector2.ZERO
			if position.x > aim.x:
				cat_direction = CatXDirection.LEFT
				if edge_sensor.position.x > 0:
					edge_sensor.position.x *= -1
			else:
				cat_direction = CatXDirection.RIGHT
				if edge_sensor.position.x < 0:
					edge_sensor.position.x *= -1
		CatState.HUNT_JUMP:
			if on_the_plate and cat_after_jump_cooldown.is_stopped():
				make_cat_moving()
		#CatState.GETTING_SLEEPY:
		#pass
		#CatState.SLEEP:
		#pass

	move_and_slide()
	on_the_plate_check_n_update()
	if (is_on_wall() or is_on_wall_only() or cat_is_stuck()) and cat_state in [CatState.MOVING]:
		make_cat_turn()
	animation_update()


func animation_check_n_run(animation_name_no_direction: String) -> void:
	var new_cur_animation = animation_name_no_direction
	match cat_direction:
		CatXDirection.RIGHT:
			new_cur_animation += "_right"
		CatXDirection.LEFT:
			new_cur_animation += "_left"

	if animation_player.current_animation != new_cur_animation:
		animation_player.stop()
		animation_player.play(new_cur_animation)


func animation_update() -> void:
	match cat_state:
		CatState.MOVING:
			animation_check_n_run("running")
		CatState.VERTICAL_JUMP:
			animation_check_n_run("jumping_up")
		CatState.TARGETING:
			animation_check_n_run("targeting")
		CatState.HUNT_JUMP:
			animation_check_n_run("jumping_hunt")
		CatState.GETTING_SLEEPY:
			animation_check_n_run("getting_sleepy")
		CatState.SLEEP:
			animation_check_n_run("sleeping")


func save_setup() -> void:
	starter_setup.set("cat_speed", cat_speed)
	starter_setup.set("cat_state", cat_state)
	starter_setup.set("cat_direction", cat_direction)
	starter_setup.set("position", position)
	starter_setup.set("velocity", velocity)
	starter_setup.set("interest", interest)


func load_setup() -> void:
	cat_speed = starter_setup.get("cat_speed", CatSpeed.WALK)
	cat_state = starter_setup.get("cat_state", CatState.MOVING)
	cat_direction = starter_setup.get("cat_direction", CatXDirection.RIGHT)
	position = starter_setup.get("position", Vector2(50, 50))
	velocity = starter_setup.get("velocity", Vector2(50, 50))
	interest = starter_setup.get("interest", 0.5)

	set_collision_layer_value(11, true)
	set_collision_mask_value(11, true)
	edge_sensor.set_collision_layer_value(11, true)
	edge_sensor.set_collision_mask_value(11, true)

	#func check_n_update_mood() -> void:
	#if interest >= 0.8 and cat_speed == CatSpeed.WALK:
	#cat_speed = CatSpeed.RUN
	#elif interest < 0.8 and cat_speed == CatSpeed.RUN:
	#cat_speed = CatSpeed.WALK
	#
	#if interest <= 0.1 and cat_state in [CatState.MOVING]:
	#cat_state = CatState.GETTING_SLEEPY
	#getting_sleepy_timer.start()
	#elif interest > 0.1 and cat_state in [CatState.GETTING_SLEEPY]:
	#cat_state = CatState.MOVING
	#getting_sleepy_timer.stop()

	#func interest_down(delta: float = 1) -> void:
	#interest += interest_down_speed * delta
	#if interest < interest_limit.x:
	#interest = interest_limit.x
	#if interest > interest_limit.y:
	#interest = interest_limit.y


#
#
#func interest_up(delta: float = 1) -> void:
#interest += interest_up_speed * delta
#if interest < interest_limit.x:
#interest = interest_limit.x
#if interest > interest_limit.y:
#interest = interest_limit.y
func make_cat_moving() -> void:
	cat_state = CatState.MOVING


func on_the_plate_check_n_update() -> void:
	if velocity.y != 0 and on_the_plate:
		on_the_plate = false
	elif velocity.y == 0 and not on_the_plate:
		on_the_plate = true


func get_cat_x_speed_as_float(cat_speed_enum: CatSpeed) -> float:
	var direction_mod: int
	match cat_direction:
		CatXDirection.RIGHT:
			direction_mod = 1
		CatXDirection.LEFT:
			direction_mod = -1
		_:
			direction_mod = 1
	match cat_speed_enum:
		CatSpeed.WALK:
			return cat_speed_walk * direction_mod
		CatSpeed.RUN:
			return cat_speed_run * direction_mod
		_:
			return 0


func cat_is_stuck() -> bool:
	return cat_previous_x == position.x


func make_cat_turn() -> void:
	if cat_turn_cooldown.is_stopped():
		match cat_direction:
			CatXDirection.RIGHT:
				cat_direction = CatXDirection.LEFT
				if velocity.x > 0:
					velocity.x *= -1
				if edge_sensor.position.x > 0:
					edge_sensor.position.x *= -1
			CatXDirection.LEFT:
				cat_direction = CatXDirection.RIGHT
				if velocity.x < 0:
					velocity.x *= -1
				if edge_sensor.position.x < 0:
					edge_sensor.position.x *= -1
		if velocity.x == 0.0:
			velocity.x = get_cat_x_speed_as_float(cat_speed)
		cat_turn_cooldown.start()


func set_cat_x_speed(cat_speed_enum: CatSpeed) -> void:
	cat_speed = cat_speed_enum
	velocity.x = get_cat_x_speed_as_float(cat_speed_enum)


func set_cat_jump_timer() -> void:
	cat_auto_jump_timer.start(jump_timers.pick_random())


func make_cat_jump_up() -> void:
	if on_the_plate:
		cat_state = CatState.VERTICAL_JUMP
		cat_after_jump_cooldown.start()
		velocity.y += jumps.pick_random()


func update_aim(toy_position: Vector2) -> void:
	aim = toy_position


func make_cat_targeting() -> void:
	if on_the_plate:
		cat_state = CatState.TARGETING
		cat_targeting_timer.start()


func calculate_hunt_jump_velocity() -> Vector2:
	#var dx: float = aim.x - position.x
	#var vx: float = get_cat_x_speed_as_float(cat_speed)
	#if abs(vx) < 0.001:
	#return Vector2.ZERO
	#var t = dx / vx
	#if t <= 0:
	#return Vector2.ZERO
	#var dy = aim.y - position.y
	#var vy = (dy - 0.5 * gravity * t * t) / t
	#return Vector2(vx, vy)
	return (aim - position) * 2


func make_cat_hunt_jump() -> void:
	if on_the_plate:
		#motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
		set_collision_layer_value(11, false)
		set_collision_mask_value(11, false)
		edge_sensor.set_collision_layer_value(11, false)
		edge_sensor.set_collision_mask_value(11, false)
		velocity = calculate_hunt_jump_velocity()

		cat_state = CatState.HUNT_JUMP
		#if cat_direction == CatXDirection.RIGHT:
		#velocity = Vector2(50, -40)
		#if cat_direction == CatXDirection.LEFT:
		#velocity = Vector2(-50, -40)
		cat_after_jump_cooldown.start()


func back_to_real_world() -> void:
	#motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	cat_state = CatState.VERTICAL_JUMP
	set_collision_layer_value(11, true)
	set_collision_mask_value(11, true)
	edge_sensor.set_collision_layer_value(11, true)
	edge_sensor.set_collision_mask_value(11, true)


func _on_jump_timer_timeout() -> void:
	make_cat_jump_up()
	set_cat_jump_timer()


func _on_edge_sensor_body_exited(body: Node2D) -> void:
	if on_the_plate and body is StaticBody2D and body.get_meta("is_it_plate", false) and cat_state in [CatState.MOVING]:
		make_cat_jump_up()


func _on_targeting_timer_timeout() -> void:
	looking_for_target.emit(self)


func _on_getting_sleepy_timer_timeout() -> void:
	cat_state = CatState.SLEEP
	fall_asleep.emit(self)
