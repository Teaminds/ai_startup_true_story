extends Node2D

@onready var time_stat_node: HBoxContainer = $VBoxContainer/ControlPanel/TimeStat
@onready var mini_game_place_1_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace
@onready var mini_game_place_2_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace2
@onready var mini_game_place_3_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace3
@onready var mini_game_place_4_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace4
@onready var mini_game_place_5_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace5
@onready var mini_game_place_6_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace6
@onready var mini_game_place_7_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace7
@onready var mini_game_places_nodes: Array[PanelContainer] = [
	mini_game_place_1_node,
	mini_game_place_2_node,
	mini_game_place_3_node,
	mini_game_place_4_node,
	mini_game_place_5_node,
	mini_game_place_6_node,
	mini_game_place_7_node,
]


func pause_all_mini_games() -> void:
	for mini_game_place_node in mini_game_places_nodes:
		mini_game_place_node.pause()


func restart_all_mini_games() -> void:
	for mini_game_place_node in mini_game_places_nodes:
		mini_game_place_node.restart()


func restart_time_stat() -> void:
	time_stat_node.restart()


func _on_any_mini_game_place_failed() -> void:
	pause_all_mini_games()
	time_stat_node.pause()


func _on_restart_pressed() -> void:
	restart_all_mini_games()
