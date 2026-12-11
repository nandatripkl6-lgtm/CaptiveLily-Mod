extends LimboState

var character: Player
@onready var melee_attack: Node2D = $"../../MeleeAttack"




var dash_active: = false
var dash_elapsed: = 0.0
var dash_duration: = 0.0
var dash_start_speed: = 0.0
var dash_direction: = Vector2.ZERO




enum Phase{
	WAIT_INPUT, 
	CHARGE_START, 
	CHARGE_LOOP, 
	ATTACKING
}




enum ReleaseType{
	NORMAL, 
	WEAK_SLASH, 
	STRONG_SLASH
}

var phase: = Phase.WAIT_INPUT
var running: = false


var hold_time: = 0.0
var current_weapon_name: = ""


var charge_level: = 0
var force_strong_slash: = false





const TAP_THRESHOLD: = 0.1
const CHARGE_START_DURATION: = 0.4
const CHARGE_LOOP_DURATION: = 0.6




const CHARGE_LEVEL_1_TIME: = 0.55
const CHARGE_LEVEL_2_TIME: = 0.85


func _enter() -> void :
	character = agent
	running = true
	_stop_dash()

	phase = Phase.WAIT_INPUT
	hold_time = 0.0
	charge_level = 0
	force_strong_slash = false
	current_weapon_name = Game.weapon_current_stats.quick_slot_5
	if OS.is_debug_build():
		print("[MELEE_TRACE] STATE_ENTER weapon=", current_weapon_name, " holding=", character.melee_holding, " can_input=", Game.can_player_input())
	force_strong_slash = _should_force_strong_slash()

	_clear_charge_outline()


func _update(delta: float) -> void :



	if agent.stats.health <= 0:
		dispatch("any_to_dead")
		return

	if agent.pending_damage:
		if agent.can_roll():
			dispatch("any_to_buffer")
		else:
			dispatch("any_to_hurt")
		return

	if character.roll_requested:
		dispatch("move_to_roll")
		return




	match phase:
		Phase.WAIT_INPUT:
			_update_wait_input(delta)

		Phase.CHARGE_START:
			_update_charge_start(delta)

		Phase.CHARGE_LOOP:
			_update_charge_loop(delta)

		Phase.ATTACKING:
			pass




	_update_dash(delta)






func _update_wait_input(delta: float) -> void :
	hold_time += delta


	if _should_force_strong_slash():
		_play_release(ReleaseType.STRONG_SLASH)
		return


	if not character.melee_holding:
		_play_release(ReleaseType.NORMAL)
		return


	if current_weapon_name == "Sword" and hold_time >= TAP_THRESHOLD:
		_play_release(ReleaseType.NORMAL)
		return


	if current_weapon_name == "Katana" and hold_time >= TAP_THRESHOLD:
		phase = Phase.CHARGE_START
		_play_charge_start_animation()


func _update_charge_start(delta: float) -> void :
	hold_time += delta
	_update_charge_level()


	if _should_force_strong_slash():
		force_strong_slash = true


	if not character.melee_holding:
		if force_strong_slash:
			_play_release(ReleaseType.STRONG_SLASH)
		else:
			_play_release(ReleaseType.NORMAL)
		return


	if hold_time >= TAP_THRESHOLD + CHARGE_START_DURATION:
		phase = Phase.CHARGE_LOOP
		_play_charge_loop_animation()


func _update_charge_loop(delta: float) -> void :
	hold_time += delta
	_update_charge_level()


	if _should_force_strong_slash():
		force_strong_slash = true


	if not character.melee_holding:
		if force_strong_slash:
			_play_release(ReleaseType.STRONG_SLASH)
			return

		_play_release(_resolve_release_type())
		return






func _update_charge_level() -> void :
	var old_level: = charge_level

	if hold_time >= CHARGE_LEVEL_2_TIME:
		charge_level = 2
	elif hold_time >= CHARGE_LEVEL_1_TIME:
		charge_level = 1
	else:
		charge_level = 0

	if charge_level != old_level:
		_sync_charge_outline()



func _resolve_release_type() -> ReleaseType:

	if current_weapon_name == "Sword":
		return ReleaseType.NORMAL


	match charge_level:
		0:
			return ReleaseType.NORMAL
		1:
			return ReleaseType.WEAK_SLASH
		2:
			return ReleaseType.STRONG_SLASH

	return ReleaseType.NORMAL






func _play_release(release_type: ReleaseType) -> void :
	if phase == Phase.ATTACKING:
		return

	phase = Phase.ATTACKING
	_clear_charge_outline()

	match release_type:
		ReleaseType.NORMAL:
			_play_normal_attack()
		ReleaseType.WEAK_SLASH:
			_play_weak_slash_attack()
		ReleaseType.STRONG_SLASH:
			_play_strong_slash_attack()


func _play_normal_attack() -> void :
	character.melee_attack.attack(current_weapon_name)
	character.animation_player.play("melee_attack")

	await character.animation_player.animation_finished

	if not running or phase != Phase.ATTACKING:
		return

	dispatch("melee_to_move")


func _play_weak_slash_attack() -> void :

	character.melee_attack.play_weak_slash_attack()
	character.animation_player.play("melee_charge_skill")
	start_dash(1500.0, 0.5)

	await character.animation_player.animation_finished

	if not running or phase != Phase.ATTACKING:
		return

	dispatch("melee_to_move")


func _play_strong_slash_attack() -> void :
	if Game.player_skill.is_law_of_time_on:
		character.melee_attack.play_slash_attack(true)
		character.animation_player.play("melee_charge_skill_short")
		start_dash(3000.0, 0.5)
	else:
		character.melee_attack.play_slash_attack(false)
		character.animation_player.play("melee_charge_skill")
		start_dash(3000.0, 0.5)

	await character.animation_player.animation_finished

	if not running or phase != Phase.ATTACKING:
		return

	dispatch("melee_to_move")







func _play_charge_start_animation() -> void :
	character.melee_attack.play_charge_start()
	character.animation_player.play("melee_charge")


func _play_charge_loop_animation() -> void :
	character.melee_attack.play_charge_loop()
	character.animation_player.play("melee_charge_loop")






func _should_force_strong_slash() -> bool:
	return Game.player_skill.is_law_of_time_on and current_weapon_name == "Katana"






func start_dash(speed: float, duration: float) -> void :
	dash_active = true
	dash_elapsed = 0.0
	dash_duration = duration
	dash_start_speed = speed
	dash_direction = character.mouse_direction()

	character.set_collision_mask_value(3, false)


func _update_dash(delta: float) -> void :
	if not dash_active:
		return

	dash_elapsed += delta
	var t: = clampf(dash_elapsed / dash_duration, 0.0, 1.0)
	var speed_scale: = pow(1.0 - t, 2.6)
	var current_speed: = dash_start_speed * speed_scale

	character.velocity = dash_direction * current_speed
	character.move_and_slide()

	if t >= 1.0:
		_stop_dash()


func _stop_dash() -> void :
	dash_active = false
	dash_elapsed = 0.0
	dash_duration = 0.0
	dash_start_speed = 0.0
	character.velocity = Vector2.ZERO
	character.set_collision_mask_value(3, true)


func _exit() -> void :
	running = false
	_clear_charge_outline()
	_stop_dash()
	character.melee_attack.stop()



func _sync_charge_outline() -> void :

	match charge_level:
		0:
			_clear_charge_outline()
		1:
			character.outline_manager.release_outline("melee_charge_2")
			character.outline_manager.request_outline(
				"melee_charge_1", 
				OutlineManager.PRIORITY_CHARGE_1, 
				Color.ALICE_BLUE, 
				2.0, 
				1.0
			)

			Game.shake_screen(60, 0.12)
			SoundManager.play_sfx("SlashLevel0")

		2:
			character.outline_manager.release_outline("melee_charge_1")
			character.outline_manager.request_outline(
				"melee_charge_2", 
				OutlineManager.PRIORITY_CHARGE_2, 
				Color.GOLD, 
				3.0, 
				2.0
			)

			Game.shake_screen(60, 0.12)
			SoundManager.play_sfx("SlashLevel1")


func _clear_charge_outline() -> void :
	character.outline_manager.release_outline("melee_charge_1")
	character.outline_manager.release_outline("melee_charge_2")
