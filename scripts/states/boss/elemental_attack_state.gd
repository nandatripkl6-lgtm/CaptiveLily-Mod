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
		2:
			anime.play("attack2start")
			await anime.animation_finished
			if not running:
				return
			anime.play("attack2loop")
			SoundManager.play_sfx("SkillAlarm")
			var elapsed: = 0.0
			var stats = $"../../Stats"
			while elapsed < 5.3 and running:
				spwan_summon()
				if stats.health > stats.max_health * 0.5:
					await get_tree().create_timer(0.9, false).timeout
					elapsed += 0.9
				else:
					await get_tree().create_timer(0.6, false).timeout
					elapsed += 0.6
			if not running:
				return
			anime.play("attack2end")
			await anime.animation_finished
	if running:
		dispatch("attack_to_chase")


func _update(delta: float) -> void :
	if character.stats.health <= 0:
		dispatch("any_to_dead")


func _exit() -> void :
	running = false
	character.skill_timer = 0.0


func spwan_summon():
	var summon = load("res://enemies/boss_5_projectile.tscn").instantiate()
	summon.global_position = $"../../Hitbox/CollisionShape2D".global_position
	summon.player = character.target
	get_parent().add_child(summon)
