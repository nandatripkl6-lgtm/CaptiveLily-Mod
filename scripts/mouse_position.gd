extends Node2D

@onready var player: Player = $"../Player"


func _process(_delta: float) -> void :
	var mouse_position: Vector2 = get_global_mouse_position()
	var direction: Vector2 = (mouse_position - player.global_position)
	global_position = player.global_position + direction * 0.25
