extends MiniGame

@onready var pump: Node2D = $Pump
@onready var baloon: Node2D = $Baloon


func game_specific_restart() -> void:
	baloon.restart()


func _on_pump_pump(value: float) -> void:
	baloon.fill_up(value)


func _on_baloon_burst() -> void:
	fail()


func _on_baloon_refused() -> void:
	fail()


func _on_mini_game_started(_mini_game: MiniGame) -> void:
	baloon.restart()
