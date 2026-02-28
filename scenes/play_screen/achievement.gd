extends Control

@export var achievement_res: AchievementRes

var unlocked: bool = false

@onready var achieve_title_node: Label = $MarginContainer/VBoxContainer/AchivTitle
@onready var achieve_desc_node: Label = $MarginContainer/VBoxContainer/HBoxContainer/AchivDesc
@onready var image_closed_node: TextureRect = $MarginContainer/VBoxContainer/HBoxContainer/CenterContainer/ImageClosed
@onready var image_opened_node: TextureRect = $MarginContainer/VBoxContainer/HBoxContainer/CenterContainer/ImageOpened


func _ready() -> void:
	setup()


func setup(achievement_res_parameter: AchievementRes = null, unlocked_parameter = null) -> void:
	if achievement_res_parameter != null:
		achievement_res = achievement_res_parameter
	if unlocked_parameter != null and unlocked_parameter is bool:
		unlocked = unlocked_parameter
	if achievement_res is AchievementRes:
		achieve_title_node.text = achievement_res.a_title
		match unlocked:
			true:
				achieve_desc_node.text = achievement_res.a_description
				image_opened_node.visible = true
				image_closed_node.visible = false
			false:
				achieve_desc_node.text = achievement_res.a_description_closed
				image_opened_node.visible = false
				image_closed_node.visible = true


func unlock() -> void:
	unlocked = true
	setup()


func get_a_id() -> String:
	return achievement_res.a_id


func get_a_res() -> AchievementRes:
	return achievement_res


func get_a_title() -> String:
	return achievement_res.a_title


func get_a_description() -> String:
	return achievement_res.a_description


func is_unlocked() -> bool:
	return unlocked


func make_visible_not() -> void:
	visible = false


func make_visible() -> void:
	visible = true
