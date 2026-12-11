extends Control

@onready var label: Label = $PanelContainer / VBoxContainer / Label
@onready var yes: Button = $PanelContainer / VBoxContainer / HBoxContainer / Yes


var is_second_panel: = false:
	set(v):
		is_second_panel = v
		change_to_second_panel()

func _ready() -> void :
	$PanelContainer / VBoxContainer / HBoxContainer / Yes.grab_focus()


func change_to_second_panel():
	if is_second_panel:
		label.text = "CLEAR_GAME_CONFIRM_TEXT"
	else:
		label.text = "CLEAR_GAME_TEXT"



func _on_yes_pressed() -> void :
	if is_second_panel:
		DirAccess.remove_absolute("user://savedata.tres")
		Game.back_to_title()
		queue_free()
	else:
		is_second_panel = true


func _on_no_pressed() -> void :
	queue_free()



func _unhandled_input(event: InputEvent) -> void :
	if event.is_action_pressed("escape"):
		get_viewport().set_input_as_handled()
		queue_free()
