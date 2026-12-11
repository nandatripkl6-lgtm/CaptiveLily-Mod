extends LimboState



var character: Boss
var anime: AnimationPlayer
var timer: = 0.0
var revive: = false

func _enter() -> void :
	timer = 0.0
	revive = false
	character = agent
	anime = character.animation_player
	anime.play("weak")


func _update(delta: float) -> void :
	if character.stats.health <= 0:
		dispatch("any_to_dead")

	if revive:
		return

	if not character.is_phase_2_entered and character.stats.health < character.stats.max_health / 2.0:
		revive = true
		restand()
		return
	timer += delta
	if timer > 10.0:
		revive = true
		restand()
		return


func _exit() -> void :
	character.is_phase_2_entered = true


func restand():
	character.from_weak_to_stand = true
	anime.play("restand")
	await anime.animation_finished
	dispatch("attack_to_chase")
