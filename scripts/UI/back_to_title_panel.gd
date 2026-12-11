extends Control

func _ready() -> void :
	$PanelContainer / VBoxContainer / HBoxContainer / Yes.grab_focus()



func _on_yes_pressed() -> void :
	Game.back_to_title()
	queue_free()


func _on_no_pressed() -> void :
	queue_free()


func _unhandled_input(event: InputEvent) -> void :
	if event.is_action_pressed("escape"):
		get_viewport().set_input_as_handled()
		queue_free()
