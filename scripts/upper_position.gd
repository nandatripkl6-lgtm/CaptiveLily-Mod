extends Node2D

@onready var player: Player = $"../Player"


func _process(_delta: float) -> void :
	global_position = player.global_position - Vector2(0, 100.0)
