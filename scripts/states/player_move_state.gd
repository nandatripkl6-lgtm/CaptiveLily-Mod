
extends LimboState

enum MoveState{NONE, IDLE, RUN, WALK, FRONTWALK}
@export var move_state: MoveState = MoveState.IDLE

@export var speed: = 210.0

var animation_player: AnimationPlayer

const TRANSITIONS: = {
	MoveState.IDLE: {
		MoveState.WALK: "idle_to_walk", 
		MoveState.RUN: "idle_to_run", 
		MoveState.FRONTWALK: "idle_to_frontwalk"
	}, 
	MoveState.WALK: {
		MoveState.IDLE: "walk_to_idle", 
	}, 
	MoveState.RUN: {
		MoveState.IDLE: "run_to_idle", 
	}, 
	MoveState.FRONTWALK: {
		MoveState.IDLE: "frontwalk_to_idle"
	}
}


func _enter() -> void :
	animation_player = agent.animation_player
	move_state = MoveState.NONE
	%WeaponManager.show()


func _update(delta: float) -> void :
	var velocity: Vector2 = move(delta)
	var roll: bool = agent.roll_requested
	var is_moving = not is_zero_approx(velocity.length())
	var facing_left: bool = agent.mouse_direction().x <= 0
	var moving_left: bool = velocity.x < -0.01
	var moving_right: bool = velocity.x > 0.01
	var moving_backward: = ((facing_left and moving_right) or ( not facing_left and moving_left))

	if get_tree().current_scene.name == "SafeRoom":
		if is_moving:
			speed = 140
			set_move_state(MoveState.FRONTWALK)
		else:
			set_move_state(MoveState.IDLE)
	else:
		if is_moving:
			if moving_backward:
				if agent.is_reloading():
					speed = 70
				else:
					speed = 140
				set_move_state(MoveState.WALK)
			else:
				if agent.is_reloading():
					speed = 70
					set_move_state(MoveState.FRONTWALK)
				else:
					speed = 210
					set_move_state(MoveState.RUN)
		else:

			set_move_state(MoveState.IDLE)


	if agent.stats.health <= 0:
		dispatch("any_to_dead")
	elif agent.pending_damage:
		if agent.can_roll():
			dispatch("any_to_buffer")
		else:
			dispatch("any_to_hurt")
	elif roll:
		dispatch("move_to_roll")
	elif agent.melee_holding:
		dispatch("move_to_melee")

func set_move_state(target: MoveState) -> void :
	if move_state == target:
		return

	if TRANSITIONS.has(move_state) and TRANSITIONS[move_state].has(target):
		animation_player.play(TRANSITIONS[move_state][target])
	else:
		move_state = target
		animation_player.play(_anim_name(move_state))



func _anim_name(state: MoveState) -> String:
	match state:
		MoveState.IDLE:
			return "idle"
		MoveState.WALK:
			return "walk"
		MoveState.RUN:
			return "run"
		MoveState.FRONTWALK:
			return "front_walk"
	return "idle"





func _exit() -> void :
	%WeaponManager.hide()


func move(delta) -> Vector2:
	var direction: Vector2 = agent.direction
	var movement_multiplier: float = 1.0

	if agent.has_method("_noa_get_movement_speed_multiplier"):
		movement_multiplier = float(agent.call("_noa_get_movement_speed_multiplier"))

	var effective_speed: float = speed * movement_multiplier

	agent.velocity.x = move_toward(
		agent.velocity.x,
		direction.x * effective_speed,
		agent.acceleration * delta
	)
	agent.velocity.y = move_toward(
		agent.velocity.y,
		direction.y * effective_speed,
		agent.acceleration * delta
	)

	agent.move_and_slide()
	return agent.velocity

func commit_move_state(target: MoveState) -> void :
	move_state = target
	animation_player.play(_anim_name(target))
