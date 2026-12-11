extends LimboState


var character: Maou
var player: Player

@export var speed: = 210.0

@export var inner_enter: = 150.0
@export var inner_exit: = 180.0

@export var outer_enter: = 240.0
@export var outer_exit: = 210.0

@export var alert_enter: = 80.0
@export var alert_exit: = 120.0

@export var ring_constrain_weight: = 0.25
@export var fisrt_enemy_weight: = 1.0
@export var second_enemy_weight: = 0.5
@export var third_enemy_weight: = 0.25

var enemies_to_maou_sorted: Array = []
var enemies_to_player_sorted: Array = []
var aim_target: Node2D = null

enum RingCorrection{NONE, TOO_CLOSE, TOO_FAR}
var ring_state: = RingCorrection.NONE

enum EnemyAlertState{SAFE, TOO_CLOSE}
var enemy_alert_state: = EnemyAlertState.SAFE



func _enter() -> void :
	character = agent
	player = agent.player
	if Game.current_level != 8:
		%Weapon.show()
	Game.event_bus.wave_cleared_gap.connect(_on_wave_gap_started)

func _on_wave_gap_started() -> void :
	if _can_throw_medkit_now():
		character.has_thrown_medkit_this_battle = true
		character.throw_medkit()

func _update(delta: float) -> void :
	if not Game.is_in_battle:
		dispatch("in_to_off")


	calculate_distance()

	if not player:
		return


	if aim_target:
		character.face_to(aim_target.sprite_2d)
	else:
		character.face_to(player)
	_update_combat_movement(delta)
	_update_combat_shooting(delta)

	if character.velocity.is_zero_approx():
		character.set_anim("idle")
	else:
		var is_moving_right = true if character.velocity.x > 0 else false
		if is_moving_right != character.sprite_2d.flip_h:
			character.set_anim("back_walk")
		else:
			character.set_anim("walk")

func _exit() -> void :
	Game.event_bus.wave_cleared_gap.disconnect(_on_wave_gap_started)


func calculate_distance():
	var enemies = get_tree().get_nodes_in_group("enemies")


	enemies.sort_custom( func(a, b):
		var da = player.global_position.distance_squared_to(a.global_position)
		var db = player.global_position.distance_squared_to(b.global_position)
		return da < db
	)
	enemies_to_player_sorted = enemies


	var enemies_in_range: Array = []
	for enemy in enemies:
		var dist = (character.global_position - enemy.global_position).length()
		if dist < alert_exit:
			enemies_in_range.append(enemy)
	enemies_in_range.sort_custom( func(a, b):
		var da = character.global_position.distance_squared_to(a.global_position)
		var db = character.global_position.distance_squared_to(b.global_position)
		return da < db
	)
	enemies_to_maou_sorted = enemies_in_range



	match enemy_alert_state:
		EnemyAlertState.SAFE:

			for enemy in enemies:
				if character.global_position.distance_to(enemy.global_position) < alert_enter:
					enemy_alert_state = EnemyAlertState.TOO_CLOSE
					break

		EnemyAlertState.TOO_CLOSE:

			var still_too_close: = false
			for enemy in enemies:
				if character.global_position.distance_to(enemy.global_position) < alert_exit:
					still_too_close = true
					break
			if not still_too_close:
				enemy_alert_state = EnemyAlertState.SAFE





	if not enemies_to_player_sorted.is_empty():
		aim_target = enemies_to_player_sorted[0]
	else:
		aim_target = null




func _update_combat_movement(delta: float) -> void :
	var move_dir: = Vector2.ZERO

	move_dir += _get_ring_constraint_vector()

	move_dir += _get_enemy_avoid_vector()

	if move_dir.length() > 0.01:
		move_dir = move_dir.normalized()
		move(delta, move_dir)
	else:

		move(delta, Vector2.ZERO)



func _get_ring_constraint_vector() -> Vector2:
	if not player:
		return Vector2.ZERO
	var to_maou = character.global_position - player.global_position
	var dist = to_maou.length()

	match ring_state:
		RingCorrection.NONE:
			if dist < inner_enter:
				ring_state = RingCorrection.TOO_CLOSE
			elif dist > outer_enter:
				ring_state = RingCorrection.TOO_FAR

		RingCorrection.TOO_CLOSE:
			if dist > inner_exit:
				ring_state = RingCorrection.NONE
			else:
				return to_maou.normalized() * ring_constrain_weight

		RingCorrection.TOO_FAR:
			if dist < outer_exit:
				ring_state = RingCorrection.NONE
			else:
				return - to_maou.normalized() * ring_constrain_weight

	return Vector2.ZERO



func _get_enemy_avoid_vector() -> Vector2:
	if enemies_to_maou_sorted.is_empty():
		return Vector2.ZERO

	var avoid_dir: = Vector2.ZERO
	if enemies_to_maou_sorted.size() >= 1:
		avoid_dir += (character.global_position - enemies_to_maou_sorted[0].global_position).normalized() * fisrt_enemy_weight
	if enemies_to_maou_sorted.size() >= 2:
		avoid_dir += (character.global_position - enemies_to_maou_sorted[1].global_position).normalized() * second_enemy_weight
	if enemies_to_maou_sorted.size() >= 3:
		avoid_dir += (character.global_position - enemies_to_maou_sorted[2].global_position).normalized() * third_enemy_weight
	return avoid_dir


func _update_combat_shooting(delta: float) -> void :
	if aim_target:
		%Weapon.look_at(aim_target.get_body_center())
		if %Pistol.can_shoot and Game.current_level != 8:
			%Pistol.shoot()




func move(delta, direction: Vector2) -> void :
	character.velocity.x = move_toward(character.velocity.x, direction.x * speed, character.acceleration * delta)
	character.velocity.y = move_toward(character.velocity.y, direction.y * speed, character.acceleration * delta)
	character.move_and_slide()


func _can_throw_medkit_now() -> bool:
	if character.has_thrown_medkit_this_battle:
		return false
	if not is_instance_valid(player):
		return false
	if not player.is_alive():
		return false
	if Game.player_stats.health != 1:
		return false
	return true
