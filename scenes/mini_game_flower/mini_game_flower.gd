extends MiniGame

@onready var flower: Node2D = $Flower


func _process(_delta: float) -> void:
	failed_check()


func failed_check() -> void:
	if flower.is_dead():
		fail()


func game_specific_restart() -> void:
	flower.grow = flower.initial_grow
	flower.update_label()
