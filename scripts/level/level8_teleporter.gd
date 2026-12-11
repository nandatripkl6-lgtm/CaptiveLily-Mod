extends Teleporter


func _on_body_entered(_player: Player) -> void :
	if Game.current_chapter == 4:
		Game.change_scene("res://scenes/level_8.tscn", 3.0)
	else:
		Game.change_scene("res://scenes/saferoom.tscn", 3.0)
