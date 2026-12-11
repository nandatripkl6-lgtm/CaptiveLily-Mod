extends LimboState

var character: Boss


func _enter() -> void :
	character = agent
	character.animation_player.play("dead")
	SoundManager.play_sfx("7ThDeath")
	SoundManager.play_bgm(null)

func _update(delta: float) -> void :
	move_to_direction(Vector2.ZERO, delta)

func move_to_direction(dir: Vector2, delta: float) -> void :
	agent.velocity.x = move_toward(agent.velocity.x, dir.x * agent.move_speed, agent.acceleration * delta)
	agent.velocity.y = move_toward(agent.velocity.y, dir.y * agent.move_speed, agent.acceleration * delta)
	agent.move_and_slide()
