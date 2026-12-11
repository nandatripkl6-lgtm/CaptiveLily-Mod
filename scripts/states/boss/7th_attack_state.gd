extends LimboState


var character: Boss
var skill: int = 0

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
			anime.play("attack2")
			await anime.animation_finished
		3:
			anime.play("attack3")
			await anime.animation_finished
		4:
			character.chain_used = true
			anime.play("blur")
			await anime.animation_finished
			anime.play("ultra_start")
			await anime.animation_finished
			anime.play("ultra_loop")
			var elapsed: = 0.0
			while elapsed < 6.4 and running:
				await get_tree().create_timer(0.9, false).timeout
				elapsed += 0.9
			if not running:
				return
			anime.play("ultra_end")
			await anime.animation_finished
			Game.event_bus.chain_disappear.emit()


	if running:
		dispatch("attack_to_chase")


func _update(delta: float) -> void :
	var p: Player = character.target
	if not p.is_alive():
		return
	if character.stats.health <= 0:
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


func sound_effect_skill1():
	SoundManager.play_sfx("7ThSkill1")

func sound_effect_skill3():
	SoundManager.play_sfx("7ThSkill3")

func sound_effect_alarm():
	SoundManager.play_sfx("SkillAlarm")

func sound_effect_ultra():
	SoundManager.play_sfx("7ThUltra")

func teleport():
	character.global_position = character.target.global_position

func generate_spear():
	var node = $"../../Facing/Spears"
	node.show()
	SoundManager.play_sfx("7ThSkill2")
	var spears = node.get_children()
	var last_spear: AnimatedSprite2D = node.get_child(-1)
	for spear in spears:
		spear.play()
	await last_spear.animation_finished
	node.hide()

func shoot_chain():
	var chain = load("res://enemies/7th_chain.tscn").instantiate()
	var effects_root: = get_tree().current_scene.get_node("Effects")
	effects_root.add_child(chain)
