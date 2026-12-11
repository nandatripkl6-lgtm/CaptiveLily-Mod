extends LimboState

var character: Enemy
var move_timer: float
var move_duration: float
var wander_direction: Vector2

func _enter() -> void :
	character = agent
	move_timer = 0.0
	move_duration = randf_range(1.5, 3.0)
	wander_direction = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
	character.animation_player.play("move")

func _update(delta: float) -> void :
	var is_player_alive = character.target.is_alive()
	move_timer += delta
	character.sprite_2d.flip_h = wander_direction.x < 0
	move_to_direction(wander_direction, delta)
	if character.pending_damage.size() > 0:
		dispatch("any_to_hurt")
	elif character.stats.health <= 0:
		dispatch("any_to_dead")
	elif is_player_alive:
		dispatch("move_to_chase")
	elif move_timer >= move_duration:
		dispatch("move_to_idle")

func move_to_direction(dir: Vector2, delta: float) -> void :
	agent.velocity.x = move_toward(agent.velocity.x, dir.x * agent.move_speed / 2, agent.acceleration * delta)
	agent.velocity.y = move_toward(agent.velocity.y, dir.y * agent.move_speed / 2, agent.acceleration * delta)
	agent.move_and_slide()
