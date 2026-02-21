extends Node2D

signal settings_changed

@export var active_game_income_int: int
@export var not_active_game_income_int: int
@export var fail_game_income_int: int
@export var initial_money: int

var money_int: int:
	set = _on_money_set
var money_int_visual: int:
	set = _on_money_visual_set
var money_tween: Tween
var best_run_exist: bool = false
var money_best_run_int: int
var money_best_run_tween: Tween
var money_best_run_int_visual: int
var simple_settings: Dictionary = {
	"fullscreen": true,
	"sound": true,
}
var texture_for_taiss_minigame: ImageTexture

@onready var money_animation_player: AnimationPlayer = $VBoxContainer/MarginContainer/ControlPanel/MoneyStat/AnimationPlayer
@onready var income_timer: Timer = $VBoxContainer/MarginContainer/ControlPanel/MoneyStat/IncomeTimer
@onready var money_count: Label = $VBoxContainer/MarginContainer/ControlPanel/MoneyStat/MoneyCount
@onready var money_best_run: Label = $VBoxContainer/MarginContainer/ControlPanel/MoneyStat/MarginContainer/BestRun
@onready var music_surpass_your_limits: AudioStreamPlayer = $MusicSurpassYourLimits
@onready var credits: Control = $Credits
@onready var achievements: Control = $Achievements
@onready var centered_control: PanelContainer = $VBoxContainer/MiniGames/MiniGamePlace5/CenteredControl
@onready var fullscreen_button_node: TextureButton = $VBoxContainer/MarginContainer/ControlPanel/Controls/Fullscreen
@onready var mute_button_node: TextureButton = $VBoxContainer/MarginContainer/ControlPanel/Controls/Mute
@onready var exit_button_node: TextureButton = $VBoxContainer/MarginContainer/ControlPanel/Controls/Exit
@onready var stop_button_node: TextureButton = $VBoxContainer/MarginContainer/ControlPanel/Controls/Stop
@onready var credits_button_node: TextureButton = $VBoxContainer/MarginContainer/ControlPanel/Controls/Credits
@onready var achievements_button_node: TextureButton = $VBoxContainer/MarginContainer/ControlPanel/Controls/Achievents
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
	money_int = initial_money
	if not best_run_exist:
		money_best_run_int = money_int
	centered_control.visible = true
	update_money_stat_labels()
	texture_for_taiss_minigame = ImageTexture.create_from_image(capture_background_for_taiss_minigame())
	mini_game_place_7_node.transfer_tass_background_texture(texture_for_taiss_minigame)
	#send_new_backround_to_taiss_minigame()
	#mini_game_screen.material.set_shader_parameter("viewport_size", get_viewport().get_visible_rect().size)
	#mini_game_place_7_node.transfer_tass_background_node(mini_game_screen)


func _input(_event):
	if Input.is_action_pressed("esc"):
		end_the_game()


func capture_background_for_taiss_minigame() -> Image:
	var img = get_viewport().get_texture().get_image()
	img.resize(
		img.get_width() / 3,
		img.get_height() / 3,
		Image.INTERPOLATE_NEAREST,
	)
	return img


func update_background_for_taiss_minigame() -> void:
	texture_for_taiss_minigame.update(capture_background_for_taiss_minigame())
	#func send_new_backround_to_taiss_minigame() -> void:
	#capture_background_for_taiss_minigame()
	#mini_game_place_7_node.transfer_tass_background_texture(texture_for_taiss_minigame)


func start_the_game() -> void:
	exit_button_node.visible = false
	stop_button_node.visible = true
	restart_all_mini_games()
	centered_control.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	income_timer.start()
	money_int = initial_money
	update_money_stat_labels()


func end_the_game() -> void:
	exit_button_node.visible = true
	stop_button_node.visible = false
	pause_all_mini_games()
	centered_control.visible = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	income_timer.stop()


func update_money_stat_labels() -> void:
	money_count.text = int_to_money(money_int)
	money_best_run.text = int_to_money(money_best_run_int)


func add_to_money(addition: int) -> void:
	money_int += addition
	if money_int > money_best_run_int:
		money_best_run_int = money_int
	update_money_stat_labels()


func int_to_money(money_int_parameter: int) -> String:
	var negative: bool = money_int_parameter < 0
	var base_string: String = str(absi(money_int_parameter))
	var result_string: String = ""
	var block_count: int = 0
	for i in range(base_string.length() - 1, -1, -1):
		block_count += 1
		if block_count == 4:
			result_string = " " + result_string
			block_count = 0
		result_string = base_string[i] + result_string
	result_string = "$" + result_string + "M"
	if negative:
		result_string = "-" + result_string
	return result_string


func pause_all_mini_games() -> void:
	for mini_game_place_node in mini_game_places_nodes:
		mini_game_place_node.pause()


func start_all_at_once() -> void:
	for mini_game_place_node in mini_game_places_nodes:
		mini_game_place_node.immediate_restart()


func restart_all_mini_games() -> void:
	for mini_game_place_node in mini_game_places_nodes:
		mini_game_place_node.restart()


func toggle_fullscreen():
	if simple_settings["fullscreen"]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		simple_settings["fullscreen"] = false
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		simple_settings["fullscreen"] = true
	settings_changed.emit()


func clear_save() -> void:
	DirAccess.remove_absolute("user://tass_save.json")


func do_save() -> void:
	var simple_save: Dictionary = {
		"version": "0.0.4",
		"money_best_run": money_best_run_int,
		#"best_run": -100,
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
	if data.has("money_best_run"):
		best_run_exist = true
		var best_run_from_save: int = data.get("money_best_run")
		money_best_run_int = best_run_from_save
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


func do_minigames_income() -> void:
	var summ: int = 0
	for mini_game_place in mini_game_places_nodes:
		match mini_game_place.state:
			2:
				summ += active_game_income_int
				mini_game_place.show_income()
			0:
				summ += not_active_game_income_int
				mini_game_place.show_income()
			_:
				pass
	add_to_money(summ)


func money_count_blink_green() -> void:
	if not money_animation_player.is_playing():
		money_animation_player.play("money_blink_green")


func money_count_blink_red() -> void:
	money_animation_player.stop()
	money_animation_player.play("money_blink_red")


func _on_money_set(new_value: int) -> void:
	money_int = new_value
	if money_tween:
		money_tween.kill()
	money_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	money_tween.tween_property(self, "money_int_visual", money_int, 1)


func _on_money_visual_set(new_value: int) -> void:
	money_int_visual = new_value
	money_count.text = int_to_money(money_int_visual)


func _on_any_mini_game_place_failed() -> void:
	add_to_money(fail_game_income_int)
	money_count_blink_red()
	#pause_all_mini_games()
	#centered_control.visible = true
	#Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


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
	start_the_game()


func _on_fullscreen_pressed() -> void:
	toggle_fullscreen()


func _on_close_credits_pressed() -> void:
	credits.hide()
	credits_button_node.button_pressed = false


func _on_credits_toggled(toggled_on: bool) -> void:
	if toggled_on:
		credits.show()
	else:
		credits.hide()


func _on_mute_toggled(toggled_on: bool) -> void:
	toggle_sound(toggled_on)


func _on_income_timer_timeout() -> void:
	do_minigames_income()
	money_count_blink_green()


func _on_autosave_timer_timeout() -> void:
	do_save()


func _on_taiss_minigame_screenshoter_timeout() -> void:
	update_background_for_taiss_minigame()


func _on_stop_pressed() -> void:
	end_the_game()


func _on_achievents_toggled(toggled_on: bool) -> void:
	if toggled_on:
		achievements.show()
	else:
		achievements.hide()


func _on_close_achievements_pressed() -> void:
	achievements.hide()
	achievements_button_node.button_pressed = false
