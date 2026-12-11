extends LimboState


var character: Boss
@export var is_in_parry: = false:
	set(value):
		is_in_parry = value
		if is_in_parry == false:
			character.animation_player.play("walk")
var go_close: = 1


func _enter() -> void :
	character = agent
	var distance = character.global_position.distance_to(Game.player.global_position)
	go_close = 1 if distance > 250.0 else -1
	character.animation_player.play("walk")

func _update(delta: float) -> void :
	if is_in_parry:
		return

	var direction = character.global_position.direction_to(character.target.global_position)
	if direction.x < 0:
		character.facing.scale.x = -1
		character.hitbox.scale.x = -1
	else:
		character.facing.scale.x = 1
		character.hitbox.scale.x = 1

	move_to_direction(direction * go_close, delta)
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


func do_parry(is_bullet: bool):
	character.animation_player.stop()
	character.animation_player.play("parry")
	SoundManager.play_sfx("Parry3")
