extends LimboState

var character: Enemy
var processed_damages: = []
var slow_id: = -1
var slow_timer: = 0.0
var slow_duration: = 0.008
var slow_released: = true


func _enter() -> void :
	character = agent
	character.animation_player.play("hurt")

	processed_damages.clear()

	slow_timer = 0.0
	slow_released = true
	slow_id = -1

	if not character.tree_exiting.is_connected(_release_slow):
		character.tree_exiting.connect(_release_slow)


func _update(delta: float) -> void :
	if not slow_released:
		slow_timer += delta
		if slow_timer >= slow_duration:
			_release_slow()


	if character.pending_damage.size() > 0:

		var new_damages: = []


		for dmg in character.pending_damage:

			if not processed_damages.has(dmg):
				new_damages.append(dmg)
				processed_damages.append(dmg)


		if new_damages.size() > 0:

			character.animation_player.stop()
			character.animation_player.play("hurt")

			var should_slow: = false

			for dmg: Damage in new_damages:
				character.stats.take_damage(dmg)
				character.velocity += dmg.direction.normalized() * dmg.knockback
				character.velocity = character.velocity.limit_length(1200.0)

				if dmg.damage_type in [Damage.DamageType.MELEE, Damage.DamageType.EXPLOSION]:
					should_slow = true
			if should_slow:
				_start_slow()


	move_to_direction(delta)


	if character.stats.health <= 0:
		character.pending_damage.clear()
		dispatch("any_to_dead")


	elif not character.animation_player.is_playing():
		character.pending_damage.clear()
		dispatch("hurt_to_chase")


func _start_slow() -> void :
	_release_slow()
	slow_timer = 0.0
	slow_released = false
	slow_id = Game.time_scale_manager.request(0.1)



func move_to_direction(delta: float) -> void :
	agent.velocity.x = move_toward(agent.velocity.x, 0.0, agent.acceleration * delta)
	agent.velocity.y = move_toward(agent.velocity.y, 0.0, agent.acceleration * delta)
	agent.move_and_slide()


func _exit() -> void :
	_release_slow()
	if character and character.tree_exiting.is_connected(_release_slow):
		character.tree_exiting.disconnect(_release_slow)


func _release_slow() -> void :
	if slow_released:
		return
	slow_released = true

	if slow_id != -1:
		Game.time_scale_manager.release(slow_id)
		slow_id = -1
