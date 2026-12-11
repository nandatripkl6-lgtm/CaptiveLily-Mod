

extends LimboState
var slow_id: = -1

var roll_invincible_id: = -1

func _enter():
	agent.cancel_reload()
	roll_invincible_id = agent.request_invincible("dead")
	var dmg = agent.pending_damage
	if dmg and dmg.source:
		var direction = (agent.global_position - dmg.source.global_position).normalized()
		agent.velocity += direction * dmg.knockback
	agent.animation_player.play("dead")
	agent.pending_damage = null
	Game.red_flash()

func _update(delta):
	move_to_direction(delta)



func _exit() -> void :
	agent.release_invincible(roll_invincible_id)
	roll_invincible_id = -1


func revive():
	agent.stats.health = agent.stats.max_health
	dispatch("dead_to_move")

func move_to_direction(delta: float) -> void :
	agent.velocity.x = move_toward(agent.velocity.x, 0.0, agent.acceleration * delta)
	agent.velocity.y = move_toward(agent.velocity.y, 0.0, agent.acceleration * delta)
	agent.move_and_slide()


func after_death():



	if Game.player_skill.blessing_of_the_angel_available():
		agent.animation_player.play("revive")
		SoundManager.play_sfx("Revive")

	else:
		if Game.current_chapter == 3:
			var teleport = load("res://items/teleport.tscn").instantiate()
			teleport.global_position = agent.global_position
			get_tree().current_scene.get_node("Effects").add_child(teleport)
			agent.hide()
			await get_tree().create_timer(1.0).timeout
			Game.death_control()
		else:
			Game.death_control()


func death_effect():
	Game.effect_manager.spawn_death_effect()


func set_time_scale_slow():
	slow_id = Game.time_scale_manager.request(0.1)


func set_time_scale_back():
	Game.time_scale_manager.release(slow_id)
	slow_id = -1


func down_to_floor():
	Game.shake_screen(20.0, 0.1)
	SoundManager.play_sfx("DownToFloor")
