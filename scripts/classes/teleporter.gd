extends Area2D
class_name Teleporter

@export_file("*.tscn") var path: String

func _init() -> void :
	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(1, true)
	body_entered.connect(_on_body_entered)

func _on_body_entered(_player: Player) -> void :
	Game.change_scene(path, 3.0)
