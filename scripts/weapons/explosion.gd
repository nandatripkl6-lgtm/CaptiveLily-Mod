extends Node2D

var type: = 1

func _ready():
	if type == 1:

		SoundManager.play_sfx("explosion")
		Game.shake_screen(50.0, 0.3)
		$AnimationPlayer.play("explosion")

	elif type == 2:
		SoundManager.play_sfx("rpg_explosion")
		Game.shake_screen(80.0, 0.5)
		$AnimationPlayer.play("rpg_explosion")
