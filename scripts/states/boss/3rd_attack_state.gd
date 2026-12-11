extends LimboState

var character: Boss
var skill: int = 0



const _3_RD_SLASH = preload("res://enemies/3_rd_slash.tscn")
const _3_RD_SKILL_4 = preload("res://enemies/3_rd_skill_4.tscn")

@export var anime: AnimationPlayer
var running: = false


var dash_active: = false
var dash_elapsed: = 0.0
var dash_duration: = 0.0
var dash_start_speed: = 0.0
var dash_direction: = Vector2.ZERO

func _enter() -> void :
	character = agent
	skill = character.next_skill
	character.next_skill = 0
	running = true

	_stop_dash()

	match skill:
		1:
			anime.play("attack1")
			await anime.animation_finished
		2:
			SoundManager.play_sfx("SkillAlarm")
			anime.play("attack2")
			await anime.animation_finished
		3:
			SoundManager.play_sfx("3RdSkill3Charge")
			anime.play("attack3")
			await anime.animation_finished
		4:
			anime.play("blur")
			await anime.animation_finished
			if not running:
				return
			anime.play("attack4enter")
			await anime.animation_finished
			if not running:
				return
			anime.play("attack4loop")
			var elapsed: = false
			while running:
				spwan_attack5(elapsed)
				await get_tree().create_timer(2.4, false).timeout
				elapsed = !elapsed
			if not running:
				return


	if running:
		dispatch("attack_to_chase")


func _update(delta: float) -> void :
	var p: Player = character.target
	if not p.is_alive():
		return
	if character.stats.health <= 0:
		character.stop_lighting.emit()
		dispatch("any_to_dead")

	if dash_active:
		dash_elapsed += delta


		var t: = clampf(dash_elapsed / dash_duration, 0.0, 1.0)



		var speed_scale: = pow(1.0 - t, 2.6)
		var current_speed: = dash_start_speed * speed_scale

		character.velocity = dash_direction * current_speed
		character.move_and_slide()

		if t >= 1.0:
			_stop_dash()



func start_dash(speed: float, duration: float) -> void :
	dash_active = true
	dash_elapsed = 0.0
	dash_duration = duration
	dash_start_speed = speed
	dash_direction = character.global_position.direction_to(character.target.global_position)
	if dash_direction.x < 0:
		character.facing.scale.x = -1
		character.hitbox.scale.x = -1
	else:
		character.facing.scale.x = 1
		character.hitbox.scale.x = 1




func _exit() -> void :
	character.skill_timer = 0.0
	character.velocity = Vector2.ZERO
	running = false
	_stop_dash()


func _stop_dash() -> void :
	dash_active = false
	dash_elapsed = 0.0
	dash_duration = 0.0
	dash_start_speed = 0.0
	character.velocity = Vector2.ZERO


func shake():
	Game.shake_screen(60, 0.2)


func sound_attack_1():
	SoundManager.play_sfx("3RdSkill1")

func sound_attack_3_hit():
	SoundManager.play_sfx("3RdSkill3Hit")



func spwan_slash():
	for i in 2:
		var slash = _3_RD_SLASH.instantiate()
		slash.rotation = randf_range(0.0, PI)
		slash.global_position = character.target.sprite_2d.global_position
		slash.is_following = true
		get_tree().current_scene.get_node("Projectiles").add_child(slash)
		await get_tree().create_timer(0.8, false).timeout

func spwan_multiple_slash():
	for i in 9:
		var slash = _3_RD_SLASH.instantiate()
		slash.rotation = randf_range(0.0, PI)
		slash.global_position = character.target.sprite_2d.global_position + Vector2(randf_range(-80, 80), randf_range(-80, 80))
		slash.is_following = false
		get_tree().current_scene.get_node("Projectiles").add_child(slash)
		await get_tree().create_timer(0.05, false).timeout


func spwan_attack5(is_reverse: bool):
	var lighting_area = _3_RD_SKILL_4.instantiate()
	lighting_area.reverse = is_reverse
	lighting_area.boss = character
	character.get_parent().add_child(lighting_area)
