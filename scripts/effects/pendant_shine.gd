extends Node2D

func _ready() -> void :
	Game.pause = true
	$AnimationPlayer.play("new_animation")


func game_over():
	Game.player_stats.full_heal()
	Game.current_chapter += 1
	Game.current_level = 9
	Game.save_game()

	Game.pause = false
	Game.change_scene("res://scenes/level_9.tscn", 4.0)
