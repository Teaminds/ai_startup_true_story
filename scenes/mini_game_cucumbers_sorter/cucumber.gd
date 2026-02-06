extends Area2D

enum cucumber_types { SHORT, LONG, FAT }

@export var fall_speed: float = 40

var move_speeds: Array[float] = [0]
var move_impulse: Vector2 = Vector2.ZERO
var is_cucumber: bool = true
var cucumber_type: cucumber_types
var on_belt: Array[bool] = []

@onready var long_sprite_2d: Sprite2D = $LongSprite2D
@onready var long_collision_shape_2d: CollisionShape2D = $LongCollisionShape2D
@onready var short_sprite_2d: Sprite2D = $ShortSprite2D
@onready var short_collision_shape_2d: CollisionShape2D = $ShortCollisionShape2D
@onready var fat_sprite_2d: Sprite2D = $FatSprite2D
@onready var fat_collision_shape_2d: CollisionShape2D = $FatCollisionShape2D
@onready var placeholder: Sprite2D = $Placeholder


func _ready() -> void:
	self_setup()
	check()


func _physics_process(delta: float) -> void:
	if len(on_belt) > 0:
		var max_speed = move_speeds.max()
		position += move_impulse.normalized() * max_speed * delta
	else:
		position += Vector2(0, 1) * fall_speed * delta


func self_setup() -> void:
	cucumber_type = cucumber_types.values().pick_random()
	match cucumber_type:
		cucumber_types.LONG:
			long_sprite_2d.visible = true
			long_collision_shape_2d.disabled = false
		cucumber_types.SHORT:
			short_sprite_2d.visible = true
			short_collision_shape_2d.disabled = false
		cucumber_types.FAT:
			fat_sprite_2d.visible = true
			fat_collision_shape_2d.disabled = false
	placeholder.visible = false


func check() -> void:
	var overlaps := get_overlapping_areas()
	if overlaps.size() > 0:
		print(overlaps)
		overlaps[0]._on_area_2d_area_entered(self)


func put_on_belt() -> void:
	on_belt.append(true)


func put_off_belt() -> void:
	on_belt.erase(true)


func change_impulse_by(changing: Vector2) -> void:
	move_impulse += changing


func add_speed(speed: float) -> void:
	move_speeds.append(speed)


func remove_speed(speed: float) -> void:
	move_speeds.erase(speed)
