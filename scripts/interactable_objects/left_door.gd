extends Interactable


func interact(option_id: String) -> void :


	if Game.is_dead_back:
		if Game.current_chapter == 3:
			Dialogic.start("notice", "liliane_room")
		else:
			Dialogic.start("notice", "lili_room")
		Game.is_in_story = true
	elif Game.current_chapter == 1 and Game.current_level == 4:
		var player: Player = get_tree().get_first_node_in_group("Player")
		player.global_position = Vector2(1831, -1871)
	elif Game.current_chapter == 2 and Game.current_level == 2 and Game.dialogue_manager.has_seen("2-2-Lili1"):
		var player: Player = get_tree().get_first_node_in_group("Player")
		player.global_position = Vector2(1831, -1871)
	elif Game.current_chapter == 3 and Game.current_level == 6:
		var player: Player = get_tree().get_first_node_in_group("Player")
		player.global_position = Vector2(1831, -1871)
	elif Game.current_chapter == 3 and Game.current_level == 5 and Game.dialogue_manager.has_seen("3-5-Lili1"):
		var player: Player = get_tree().get_first_node_in_group("Player")
		player.global_position = Vector2(1831, -1871)
	elif Game.current_chapter == 3 and Game.current_level == 3 and Game.dialogue_manager.has_seen("3-3-Evelyn"):
		var player: Player = get_tree().get_first_node_in_group("Player")
		player.global_position = Vector2(1831, -1871)
	else:
		if Game.current_chapter == 3:
			Dialogic.start("notice", "liliane_room")
		else:
			Dialogic.start("notice", "lili_room")
		Game.is_in_story = true
