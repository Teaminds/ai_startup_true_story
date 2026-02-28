class_name AchievementRes
extends Resource

@export var a_id: String
@export var a_title: String
@export var a_description: String

var a_description_closed: String:
	get:
		return _get_desc_closed()


func _get_desc_closed() -> String:
	var new_string: String = ""
	for letter in a_description:
		if letter in ["-", " ", ".", "?", "!", ","]:
			new_string += letter
		else:
			new_string += "?"
	return new_string
