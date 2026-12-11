extends LimboState

var character: Boss

func _enter() -> void :
	character = agent
	character.animation_player.play("attack4end")
	SoundManager.play_sfx("Death")
	SoundManager.play_bgm(null)
