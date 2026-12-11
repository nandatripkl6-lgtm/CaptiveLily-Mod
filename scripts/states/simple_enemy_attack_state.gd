extends LimboState

var character: Enemy

func _enter() -> void :
	character = agent
	character.animation_player.play("attack")

func _update(delta: float) -> void :
	move_to_direction(Vector2.ZERO, delta)
	if character.pending_damage.size() > 0:
		dispatch("any_to_hurt")
	elif character.stats.health <= 0:
		dispatch("any_to_dead")
	elif not character.animation_player.is_playing():
		dispatch("attack_to_chase")

func move_to_direction(dir: Vector2, delta: float) -> void :
	agent.velocity.x = move_toward(agent.velocity.x, dir.x * agent.move_speed, agent.acceleration * delta)
	agent.velocity.y = move_toward(agent.velocity.y, dir.y * agent.move_speed, agent.acceleration * delta)
	agent.move_and_slide()
