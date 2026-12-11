extends LimboState

var character: Maou
var player: Player

var is_stop = false

enum MoveState{IDLE, WALK, RUN}
@export var current_move_state: MoveState = MoveState.IDLE

@export var speed: = 210.0
@export var arrive_dis: = 10.0

func _enter() -> void :
	character = agent
	player = agent.player
	current_move_state = MoveState.IDLE
	%Weapon.hide()

func _update(delta: float) -> void :
	if is_stop:
		return

	if Game.is_in_battle:
		dispatch("off_to_in")

	if not player:
		player = agent.player
		return

	var dist_to_player = character.global_position.distance_to(player.global_position)
	character.face_to(player)

	if not player.is_alive():
		current_move_state = MoveState.IDLE
		character.set_anim("idle")
		$"../../AnimationPlayer".stop()
		is_stop = true
		return


	match current_move_state:
		MoveState.IDLE:
			character.set_anim("idle")
			if not player.footstep_points.is_empty() and dist_to_player > 100.0:
				current_move_state = MoveState.WALK
				return
			speed = 0.0
		MoveState.WALK:
			character.set_anim("walk")
			if player.footstep_points.is_empty():
				current_move_state = MoveState.IDLE
				return
			elif dist_to_player > 200.0:
				current_move_state = MoveState.RUN
				return
			speed = 140.0
			move_to_footstep(delta)
		MoveState.RUN:
			character.set_anim("run")
			if player.footstep_points.is_empty():
				current_move_state = MoveState.IDLE
				return
			elif dist_to_player < 175.0:
				current_move_state = MoveState.WALK
				return
			speed = 210.0
			move_to_footstep(delta)


func move_to_footstep(delta):
	if player.footstep_points.is_empty():
		return
	var target = player.footstep_points[0]
	var dir = (target - character.global_position).normalized()
	var dist = character.global_position.distance_to(target)

	character.velocity.x = move_toward(character.velocity.x, dir.x * speed, character.acceleration * delta)
	character.velocity.y = move_toward(character.velocity.y, dir.y * speed, character.acceleration * delta)
	character.move_and_slide()

	if dist < arrive_dis:
		player.footstep_points.pop_front()
