extends Node2D

signal settings_changed

var simple_settings: Dictionary = {
	"fullscreen": true,
	"sound": true,
}

@onready var music_surpass_your_limits: AudioStreamPlayer = $MusicSurpassYourLimits
@onready var credits: Control = $Credits
@onready var centered_control: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace5/CenteredControl
@onready var time_stat_node: HBoxContainer = $VBoxContainer/MarginContainer/ControlPanel/TimeStat
@onready var fullscreen_button_node: TextureButton = $VBoxContainer/MarginContainer/ControlPanel/Controls/Fullscreen
@onready var mute_button_node: TextureButton = $VBoxContainer/MarginContainer/ControlPanel/Controls/Mute
@onready var mini_game_place_1_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace
@onready var mini_game_place_2_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace2
@onready var mini_game_place_3_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace3
@onready var mini_game_place_4_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace4
@onready var mini_game_place_5_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace5
@onready var mini_game_place_6_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace6
@onready var mini_game_place_7_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace7
@onready var mini_game_place_8_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace8
@onready var mini_game_place_9_node: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace9
@onready var mini_game_places_nodes: Array[PanelContainer] = [
	mini_game_place_1_node,
	mini_game_place_2_node,
	mini_game_place_3_node,
	mini_game_place_4_node,
	mini_game_place_5_node,
	mini_game_place_6_node,
	mini_game_place_7_node,
	mini_game_place_8_node,
	mini_game_place_9_node,
]


func _ready() -> void:
	do_load()
	pause_all_mini_games()
	time_stat_node.pause()
	centered_control.visible = true


func pause_all_mini_games() -> void:
	for mini_game_place_node in mini_game_places_nodes:
		mini_game_place_node.pause()


func restart_all_mini_games() -> void:
	for mini_game_place_node in mini_game_places_nodes:
		mini_game_place_node.restart()


func restart_time_stat() -> void:
	time_stat_node.restart()


func toggle_fullscreen():
	if simple_settings["fullscreen"]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		simple_settings["fullscreen"] = false
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		simple_settings["fullscreen"] = true
	settings_changed.emit()


func do_save() -> void:
	var simple_save: Dictionary = {
		"version": "0.0.1",
		"best_run": time_stat_node.best_run_seconds,
		#"best_run": 0,
		"settings": simple_settings,
	}
	var file = FileAccess.open("user://tass_save.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(simple_save))


func do_load() -> void:
	if not FileAccess.file_exists("user://tass_save.json"):
		return

	var file = FileAccess.open("user://tass_save.json", FileAccess.READ)
	var text = file.get_as_text()

	var json = JSON.parse_string(text)
	if json is Dictionary:
		import_save(json)


func import_save(data: Dictionary) -> void:
	if data.has("best_run"):
		var best_run_from_save: float = data.get("best_run")
		time_stat_node.setup(best_run_from_save)
	if data.has("settings"):
		var settings_from_save: Dictionary = data.get("settings")
		if settings_from_save.has("fullscreen"):
			var fullscreen_from_save: bool = settings_from_save.get("fullscreen")
			simple_settings["fullscreen"] = fullscreen_from_save
		if settings_from_save.has("sound"):
			var sound_from_save: bool = settings_from_save.get("sound")
			simple_settings["sound"] = sound_from_save
	apply_settings()


func apply_settings() -> void:
	if simple_settings["fullscreen"]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		fullscreen_button_node.set_pressed_no_signal(true)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		fullscreen_button_node.set_pressed_no_signal(false)
	if simple_settings["sound"]:
		AudioServer.set_bus_mute(0, false)
		mute_button_node.set_pressed_no_signal(false)
	else:
		AudioServer.set_bus_mute(0, true)
		mute_button_node.set_pressed_no_signal(true)


func toggle_sound(toggled_state) -> void:
	if toggled_state:
		AudioServer.set_bus_mute(0, true)
		simple_settings["sound"] = false
	else:
		AudioServer.set_bus_mute(0, false)
		simple_settings["sound"] = true


func _on_any_mini_game_place_failed() -> void:
	pause_all_mini_games()
	time_stat_node.pause()
	centered_control.visible = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _on_restart_pressed() -> void:
	restart_all_mini_games()


func _on_settings_changed() -> void:
	do_save()


func _on_time_stat_new_best_run() -> void:
	do_save()


func _on_full_screen_pressed() -> void:
	toggle_fullscreen()


func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_itch_io_pressed() -> void:
	OS.shell_open("https://teaminds.itch.io")


func _on_restart_central_button_pressed() -> void:
	restart_all_mini_games()
	restart_time_stat()
	centered_control.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_fullscreen_pressed() -> void:
	toggle_fullscreen()


func _on_close_credits_pressed() -> void:
	credits.hide()


func _on_credits_toggled(toggled_on: bool) -> void:
	if toggled_on:
		credits.show()
	else:
		credits.hide()


func _on_mute_toggled(toggled_on: bool) -> void:
	toggle_sound(toggled_on)
