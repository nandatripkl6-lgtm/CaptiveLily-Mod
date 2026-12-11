extends LimboState

var character: Enemy

var timer: = 0.0
var duration: = 0.4
var speed: = 630.0
var direction: = Vector2.ZERO



func _enter() -> void :
	character = agent
	character.animation_player.play("attack")
	direction = character.global_position.direction_to(character.target.global_position)
	timer = 0.0

func _update(delta: float) -> void :
	if character.pending_damage.size() > 0:
		dispatch("any_to_hurt")
	elif character.stats.health <= 0:
		dispatch("any_to_dead")
	elif not character.animation_player.is_playing():
		dispatch("attack_to_chase")

	var t: = clampf(timer / duration, 0.0, 1.0)
	var speed_scale = sin(PI * t)
	character.velocity = direction * speed * speed_scale
	character.move_and_slide()

	timer += delta

func move_to_direction(dir: Vector2, delta: float) -> void :
	agent.velocity.x = move_toward(agent.velocity.x, dir.x * agent.move_speed, agent.acceleration * delta)
	agent.velocity.y = move_toward(agent.velocity.y, dir.y * agent.move_speed, agent.acceleration * delta)
	agent.move_and_slide()
