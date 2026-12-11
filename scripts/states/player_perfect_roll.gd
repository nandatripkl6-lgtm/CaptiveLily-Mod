extends LimboState


var timer: = 0.0

var roll_duration: = 0.4

var roll_speed: = 630.0

var roll_direction: = Vector2.ZERO

var roll_invincible_id: = -1

func _enter() -> void :
	agent.roll_requested = false
	agent.stamina_recover()
	roll_invincible_id = agent.request_invincible("perfect_roll")

	timer = 0.0

	roll()
	%EffectPlayer.play("perfect_roll_1")
	Game.effect_manager.spawn_perfect_roll_effect()
	agent.animation_player.play("roll")
	SoundManager.play_sfx("Roll")
	if Game.inventory_data.items["eye_of_insight"] == 1 and agent.get_current_weapon().name == "Revolver":
		Game.player_skill.is_lock_searching = true
		SoundManager.play_sfx("Eye")
	else:
		SoundManager.play_sfx("Ding")


func roll():
	var direction: Vector2 = agent.direction
	if not is_zero_approx(direction.length()):
		roll_direction = direction

		if is_zero_approx(roll_direction.x):
			agent.sprite_2d.flip_h = false if agent.mouse_direction().x > 0 else true

		else:
			agent.sprite_2d.flip_h = false if roll_direction.x > 0 else true

	else:
		roll_direction = Vector2.RIGHT if agent.mouse_direction().x > 0 else Vector2.LEFT




func _update(delta: float) -> void :

	var t: = clampf(timer / roll_duration, 0.0, 1.0)
	var speed_scale = sin(PI * t)
	agent.velocity = roll_direction * roll_speed * speed_scale
	agent.move_and_slide()

	timer += delta

	if timer >= roll_duration:
		dispatch("perfect_to_move")




func _exit() -> void :
	agent.release_invincible(roll_invincible_id)
	roll_invincible_id = -1
	agent.pending_damage = null
	agent.velocity = Vector2.ZERO
	Game.player_skill.is_lock_searching = false
