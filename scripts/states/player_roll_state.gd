
extends LimboState


var timer: = 0.0

var roll_duration: = 0.4

var roll_speed: = 630.0

var roll_direction: = Vector2.ZERO

var roll_invincible_id: = -1

func _enter() -> void :
	%WeaponManager.hide()
	agent.cancel_reload()

	agent.roll_requested = false
	agent.stamina -= agent.roll_stamina

	timer = 0.0

	roll_invincible_id = agent.request_invincible("roll")

	var direction: Vector2 = agent.direction

	if not is_zero_approx(direction.length()):
		roll_direction = direction

		if is_zero_approx(roll_direction.x):
			if get_tree().current_scene.name != "SafeRoom":
				agent.sprite_2d.flip_h = false if agent.mouse_direction().x > 0 else true

		else:
			agent.sprite_2d.flip_h = false if roll_direction.x > 0 else true

	else:
		if get_tree().current_scene.name != "SafeRoom":
			roll_direction = Vector2.RIGHT if agent.mouse_direction().x > 0 else Vector2.LEFT
		else:
			roll_direction = Vector2.RIGHT if agent.sprite_2d.flip_h == false else Vector2.LEFT


	agent.animation_player.play("roll")
	SoundManager.play_sfx("Roll")
	Game.effect_manager.spawn_roll_smoke_effect(agent.global_position, agent.sprite_2d.flip_h)

func _update(delta: float) -> void :

	var t: = clampf(timer / roll_duration, 0.0, 1.0)
	var speed_scale = sin(PI * t)
	agent.velocity = roll_direction * roll_speed * speed_scale
	agent.move_and_slide()

	timer += delta
	if timer >= roll_duration:
		dispatch("roll_to_move")

func _exit() -> void :
	agent.release_invincible(roll_invincible_id)
	roll_invincible_id = -1
	agent.pending_damage = null
	%WeaponManager.show()
	agent.velocity = Vector2.ZERO
