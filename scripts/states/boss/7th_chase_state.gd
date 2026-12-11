extends LimboState

var character: Boss

var battle_finished: = false

func _enter() -> void :
	character = agent
	character.animation_player.play("walk")

func _update(delta: float) -> void :
	if battle_finished:
		return
	var is_player_alive = character.target.is_alive()
	if Game.current_chapter == 1 and not is_player_alive:
		Game.is_in_battle = false
		battle_finished = true
		character.animation_player.stop()
		return
	var direction = character.global_position.direction_to(character.target.global_position)
	if direction.x < 0:
		character.facing.scale.x = -1
		character.skill_1_sense_front.scale.x = -1
		character.skill_3_sense_front.scale.x = -1
		character.hitbox.scale.x = -1
	else:
		character.facing.scale.x = 1
		character.skill_1_sense_front.scale.x = 1
		character.skill_3_sense_front.scale.x = 1
		character.hitbox.scale.x = 1

	move_to_direction(direction, delta)
	if character.stats.health <= 0:
		dispatch("any_to_dead")
	elif character.has_available_attack() in [1, 2, 3, 4]:
		var s = character.has_available_attack()
		if s in [1, 2, 3, 4]:
			character.next_skill = s
		dispatch("chase_to_attack")


func move_to_direction(dir: Vector2, delta: float) -> void :
	agent.velocity.x = move_toward(agent.velocity.x, dir.x * agent.move_speed, agent.acceleration * delta)
	agent.velocity.y = move_toward(agent.velocity.y, dir.y * agent.move_speed, agent.acceleration * delta)
	agent.move_and_slide()
