extends LimboState

var character: Enemy

var go_close: = 1
@export var cool_time: = 3.0
var timer: = 0.0

func _enter() -> void :
	character = agent
	var distance = character.global_position.distance_to(Game.player.global_position)
	go_close = 1 if distance > 250.0 else -1
	timer = 0.0
	cool_time = cool_time + randf()
	character.animation_player.play("move")


func _update(delta: float) -> void :
	timer += delta
	var is_player_alive = character.target.is_alive()
	var direction = character.global_position.direction_to(character.target.global_position)

	character.sprite_2d.flip_h = direction.x < 0
	move_to_direction(direction * go_close, delta)

	if character.pending_damage.size() > 0:
		dispatch("any_to_hurt")
	elif character.stats.health <= 0:
		dispatch("any_to_dead")
	elif not is_player_alive:
		dispatch("chase_to_idle")
	elif timer >= cool_time:
		dispatch("chase_to_attack")

func move_to_direction(dir: Vector2, delta: float) -> void :
	agent.velocity.x = move_toward(agent.velocity.x, dir.x * agent.move_speed, agent.acceleration * delta)
	agent.velocity.y = move_toward(agent.velocity.y, dir.y * agent.move_speed, agent.acceleration * delta)
	agent.move_and_slide()
