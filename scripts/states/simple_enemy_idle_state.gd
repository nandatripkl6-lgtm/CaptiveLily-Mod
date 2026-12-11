extends LimboState

var character: Enemy
var idle_timer: float
var idle_duration: float

func _enter() -> void :
	character = agent
	idle_timer = 0.0
	idle_duration = randf_range(1.5, 3.0)
	character.animation_player.play("idle")

func _update(delta: float) -> void :
	var is_player_alive = character.target.is_alive()
	idle_timer += delta
	move_to_direction(Vector2.ZERO, delta)
	if character.pending_damage.size() > 0:
		dispatch("any_to_hurt")
	elif character.stats.health <= 0:
		dispatch("any_to_dead")
	elif is_player_alive:
		dispatch("idle_to_chase")
	elif idle_timer >= idle_duration:
		dispatch("idle_to_move")

func move_to_direction(dir: Vector2, delta: float) -> void :
	agent.velocity.x = move_toward(agent.velocity.x, dir.x * agent.move_speed, agent.acceleration * delta)
	agent.velocity.y = move_toward(agent.velocity.y, dir.y * agent.move_speed, agent.acceleration * delta)
	agent.move_and_slide()
