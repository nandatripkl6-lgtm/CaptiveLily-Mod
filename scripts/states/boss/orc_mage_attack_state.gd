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
			anime.play("attack2")
			await anime.animation_finished
		3:
			character.attack3(8)
	if running:
		dispatch("attack_to_chase")


func _update(delta: float) -> void :
	if character.stats.health <= 0:
		dispatch("any_to_dead")


func _exit() -> void :
	running = false
	if skill in [2, 3]:
		character.skill_timer = 0.0


func attack2():
	var projectile = load("res://enemies/boss_3_projectile_1.tscn").instantiate()
	projectile.global_position = character.target.global_position
	projectile.source = character
	get_tree().current_scene.get_node("Projectiles").add_child(projectile)
	SoundManager.play_sfx("Boss3Attack2")



func attack1_sound():
	SoundManager.play_sfx("Boss3Attack1")
