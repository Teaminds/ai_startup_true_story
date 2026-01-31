extends MiniGame

@onready var pump: Node2D = $Pump
@onready var baloon: Node2D = $Baloon


func _ready() -> void:
	baloon.restart()


func _on_pump_pump(value: float) -> void:
	baloon.fill_up(value)


func _on_baloon_burst() -> void:
	fail()


func _on_baloon_refused() -> void:
	fail()
