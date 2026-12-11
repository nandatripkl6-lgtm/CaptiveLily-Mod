
extends LimboState

var timer: = 0.0
var buffer_window: = 0.03
var slow_id: = -1

func _enter() -> void :
	timer = 0.0
	slow_id = Game.time_scale_manager.request(0.1)
	agent.set_outline("normal")

func _update(delta: float) -> void :
	if agent.auto_dodge_enabled and agent.can_roll():
		agent.roll_requested = true
	var roll: bool = agent.roll_requested
	timer += delta
	if agent.stats.health <= 0:
		dispatch("any_to_dead")
	elif roll:
		dispatch("buffer_to_perfect")
	elif timer >= buffer_window:
		dispatch("buffer_to_hurt")

func _exit() -> void :
	Game.time_scale_manager.release(slow_id)
	slow_id = -1
	agent.set_outline("clean")
