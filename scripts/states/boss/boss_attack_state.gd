extends LimboState


var character: Boss
var skill: int = 0

@export var anime: AnimationPlayer
var running: = false

func _enter() -> void :
	character = agent
	skill = character.next_skill
	character.next_skill = 0
	running = true
	match skill:
		1:
			anime.play("attack1")
			await anime.animation_finished
			if not running:
				return
			if character.skill_sense_back.overlaps_body(character.target):
				anime.play("attack2")
			else:
				anime.play("attack1return")
			await anime.animation_finished
		3:
			anime.play("attack3")
			await anime.animation_finished
		4:
			anime.play("attack3loop_start")
			await anime.animation_finished
			if not running:
				return
			anime.play("attack3loop")
			SoundManager.play_sfx("Boss1Skill2")
			var elapsed: = 0.0
			while elapsed < 6.2 and running:
				Game.effect_manager.spawn_boss1_skill_effect()
				await get_tree().create_timer(0.4, false).timeout
				elapsed += 0.4
			if not running:
				return
			anime.play("attack3loop_finish")
			await anime.animation_finished
			character.skill4_timer = 0
	if running:
		dispatch("attack_to_chase")


func _update(delta: float) -> void :
	if character.stats.health <= 0:
		dispatch("any_to_dead")


func _exit() -> void :
	running = false


func shake():
	Game.shake_screen(60, 0.2)


func sound_effect_attack():
	SoundManager.play_sfx("Boss1Attack")

func sound_effect_skill1():
	SoundManager.play_sfx("Boss1Skill1")
