extends Node2D

func _ready() -> void :
	SoundManager.play_sfx("Heal")
	global_position = Game.player.global_position + Vector2(0, 1)

func _process(delta: float) -> void :
	global_position = Game.player.global_position + Vector2(0, 1)

func _on_animated_sprite_2d_animation_finished() -> void :
	queue_free()
