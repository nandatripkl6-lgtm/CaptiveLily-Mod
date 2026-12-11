extends Control
class_name ItemToastManager

func _ready() -> void :
	Game.inventory_data.item_get.connect(popup)


func popup(id: String):
	var item_name = "liliane_ring" if id == "ring" else id
	var inst = preload("res://UI/item_toast.tscn").instantiate()
	inst.item_name = tr(item_name.to_upper())
	$VBoxContainer.add_child(inst)
