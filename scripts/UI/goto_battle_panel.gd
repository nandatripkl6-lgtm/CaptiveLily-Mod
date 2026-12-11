extends Control


func _ready() -> void :
	Game.pause = true
	Game.cursor.change_cursor(1)
	if Game.current_chapter == 3 and Game.current_level == 1 and Game.dialogue_manager.has_seen("3-boss2") and Game.is_dead_back:
		$PanelContainer / VBoxContainer / Label.text = "GO_TO_START_ROOM"
	elif Game.current_chapter == 4:
		$PanelContainer / VBoxContainer / Label.text = "GO_TO_FINAL_BATTLE"
	else:
		$PanelContainer / VBoxContainer / Label.text = "GO_TO_BATTLE_AREA"
	$PanelContainer / VBoxContainer / HBoxContainer / Yes.grab_focus()



func _on_yes_pressed() -> void :
	var campfire = get_tree().get_first_node_in_group("campfire")
	if campfire:
		campfire.monitoring = false
	Game.pause = false
	if Game.current_chapter == 1 and Game.current_level == 7:
		Dialogic.start("notice", "go_battle1")
		Game.is_in_story = true
	elif Game.current_chapter == 2 and Game.current_level == 7:
		Dialogic.start("notice", "go_battle2")
		Game.is_in_story = true
	elif Game.current_chapter == 3 and Game.current_level == 1 and Game.dialogue_manager.has_seen("3-boss2") and Game.is_dead_back:
		Game.change_scene("res://scenes/level_9.tscn", 3.0)
	else:
		Game.is_dead_back = false
		Game.change_scene("res://scenes/level_8.tscn", 3.0)
	queue_free()


func _on_no_pressed() -> void :
	Game.pause = false
	Game.cursor.check_weapon_cursor()
	queue_free()


func _unhandled_input(event: InputEvent) -> void :
	if event.is_action_pressed("escape"):
		get_viewport().set_input_as_handled()
		Game.pause = false
		Game.cursor.check_weapon_cursor()
		queue_free()
