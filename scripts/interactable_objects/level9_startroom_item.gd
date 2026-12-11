extends Interactable

@onready var sprite_2d: Sprite2D = $Sprite2D


func interact(option_id: String) -> void :
	var item_get_info = load("res://scenes/item_get_info.tscn").instantiate()
	item_get_info.item = "old_pendant"
	add_child(item_get_info)
	monitorable = false
	monitoring = false
