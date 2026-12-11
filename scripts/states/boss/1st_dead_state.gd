extends LimboState

var character: Boss

func _enter() -> void :
	character = agent
	SoundManager.play_sfx("Death")
	SoundManager.play_bgm(null)
	await get_tree().create_timer(1.2).timeout
	character.hide_hp_bar()
