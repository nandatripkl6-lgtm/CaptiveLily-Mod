extends Interactable


func interact(option_id: String) -> void :
	var player: Player = get_tree().get_first_node_in_group("Player")
	player.global_position = Vector2(3430, -930)
