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
	if running:
		dispatch("attack_to_chase")


func _update(delta: float) -> void :
	if character.stats.health <= 0:
		dispatch("any_to_dead")


func _exit() -> void :
	running = false
	character.skill_timer = 0.0




func shoot_attack1_ball():
	Game.shake_screen(15, 0.1)
	SoundManager.play_sfx("MagicBall")
	var direction = character.global_position.direction_to(character.target.sprite_2d.global_position)
	Game.effect_manager.spawn_boss2_projectile(character.marker_2d.global_position, direction)


func shoot_attack2_ball():
	Game.shake_screen(15, 0.1)
	SoundManager.play_sfx("MagicBall")
	Game.effect_manager.spawn_boss2_projectile(character.marker_2d.global_position, Vector2.UP)
	Game.effect_manager.spawn_boss2_projectile(character.marker_2d.global_position, Vector2.DOWN)
	Game.effect_manager.spawn_boss2_projectile(character.marker_2d.global_position, Vector2.LEFT)
	Game.effect_manager.spawn_boss2_projectile(character.marker_2d.global_position, Vector2.RIGHT)
	Game.effect_manager.spawn_boss2_projectile(character.marker_2d.global_position, Vector2(1.0, 1.0))
	Game.effect_manager.spawn_boss2_projectile(character.marker_2d.global_position, Vector2(1.0, -1.0))
	Game.effect_manager.spawn_boss2_projectile(character.marker_2d.global_position, Vector2(-1.0, 1.0))
	Game.effect_manager.spawn_boss2_projectile(character.marker_2d.global_position, Vector2(-1.0, -1.0))
