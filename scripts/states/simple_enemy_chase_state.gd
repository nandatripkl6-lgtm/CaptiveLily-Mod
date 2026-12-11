extends LimboState

var character: Enemy

func _enter() -> void :
	character = agent
	character.animation_player.play("move")

func _update(delta: float) -> void :
	var is_player_alive = character.target.is_alive()
	var player_position = character.target.global_position
	var direction = get_chase_direction()
	character.sprite_2d.flip_h = direction.x < 0
	character.hitbox.scale.x = -1 if direction.x < 0 else 1
	move_to_direction(direction, delta)
	if character.pending_damage.size() > 0:
		dispatch("any_to_hurt")
	elif character.stats.health <= 0:
		dispatch("any_to_dead")
	elif not is_player_alive:
		dispatch("chase_to_idle")
	elif character.global_position.distance_to(player_position) < character.attack_range:
		dispatch("chase_to_attack")

func move_to_direction(dir: Vector2, delta: float) -> void :
	agent.velocity.x = move_toward(agent.velocity.x, dir.x * agent.move_speed, agent.acceleration * delta)
	agent.velocity.y = move_toward(agent.velocity.y, dir.y * agent.move_speed, agent.acceleration * delta)
	agent.move_and_slide()

func get_chase_direction() -> Vector2:
	var dir = character.global_position.direction_to(character.target.global_position)
	var separation: = Vector2.ZERO
	var closest_dist: = INF

	for other in get_tree().get_nodes_in_group("enemies"):
		if other == character:
			continue
		var diff = character.global_position - other.global_position
		var dist = diff.length()
		if dist < character.separation_radius and dist < closest_dist:
			closest_dist = dist
			separation = diff.normalized() * (1.0 - dist / character.separation_radius)
	var lateral = dir.orthogonal() * character.lateral_bias

	var final_dir = (dir + separation + lateral).normalized()
	return final_dir
