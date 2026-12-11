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
			anime.play("attack")
			await anime.animation_finished
	if running:
		dispatch("attack_to_chase")


func _update(delta: float) -> void :
	if character.stats.health <= 0:
		dispatch("any_to_dead")


func _exit() -> void :
	running = false


func attack2():
	var projectile = load("res://enemies/boss_3_projectile_1.tscn").instantiate()
	projectile.global_position = character.target.global_position
	projectile.source = character
	get_tree().current_scene.get_node("Projectiles").add_child(projectile)
	SoundManager.play_sfx("Boss3Attack2")



func attack1_sound():
	SoundManager.play_sfx("Boss3Attack1")


func punch_sound():
	SoundManager.play_sfx("StonePunch")
