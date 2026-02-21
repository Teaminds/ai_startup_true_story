extends Node

const MAX_SIZE = 20

var buffer: Array = []
var cheatcodes: Array = [
	"deletethesave",
	"strike",
]

@onready var play_screen: Node2D = get_tree().root.find_child("PlayScreen", true, false)


func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		var ch: String = char(event.unicode)
		if ch.is_valid_identifier():
			push(char(event.unicode))
			check_if_cheat_entered()


func push(value):
	buffer.append(value)
	if buffer.size() > MAX_SIZE:
		buffer.pop_front()


func check_if_cheat_entered() -> void:
	var cheat_line: String = "".join(buffer)
	for cheatcode in cheatcodes:
		if cheatcode == cheat_line.substr(cheat_line.length() - cheatcode.length(), cheatcode.length()):
			do_cheatcode(cheatcode)
			return


func do_cheatcode(cheatcode_name: String):
	print('cheatcode "%s" activated' % cheatcode_name)
	match cheatcode_name:
		"deletethesave":
			DirAccess.remove_absolute("user://tass_save.json")
		"strike":
			play_screen.start_the_game()
			play_screen.start_all_at_once()
