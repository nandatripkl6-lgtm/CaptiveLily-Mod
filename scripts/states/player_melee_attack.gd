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

var phase: = Phase.WAIT_INPUT
var hold_time: = 0.0
var current_weapon_name: = ""
var is_charge_ready: = false
var running: = false

const TAP_THRESHOLD: = 0.1
const CHARGE_START_DURATION: = 0.4
const CHARGE_READY_TIME: = 1.7


func _enter() -> void :
	character = agent
	running = true

	_stop_dash()
	phase = Phase.WAIT_INPUT
	hold_time = 0.0
	is_charge_ready = false
	current_weapon_name = Game.weapon_current_stats.quick_slot_5


func _update(delta: float) -> void :
	var roll: bool = character.roll_requested

	if agent.stats.health <= 0:
		dispatch("any_to_dead")
		return
	elif agent.pending_damage:
		if agent.can_roll():
			dispatch("any_to_buffer")
			return
		else:
			dispatch("any_to_hurt")
			return
	elif roll:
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

	if dash_active:
		dash_elapsed += delta


		var t: = clampf(dash_elapsed / dash_duration, 0.0, 1.0)



		var speed_scale: = pow(1.0 - t, 2.6)
		var current_speed: = dash_start_speed * speed_scale

		character.velocity = dash_direction * current_speed
		character.move_and_slide()

		if t >= 1.0:
			_stop_dash()

func _update_wait_input(delta: float) -> void :
	hold_time += delta


	if not character.melee_holding:
		_play_normal_attack()
		return


	if current_weapon_name == "Sword" and hold_time >= TAP_THRESHOLD:
		_play_normal_attack()
		return


	if current_weapon_name == "Katana" and hold_time >= TAP_THRESHOLD:
		phase = Phase.CHARGE_START
		character.melee_attack.play_charge_start()
		character.animation_player.play("melee_charge")


func _update_charge_start(delta: float) -> void :
	hold_time += delta


	if not character.melee_holding:
		_play_normal_attack()
		return

	if hold_time >= TAP_THRESHOLD + CHARGE_START_DURATION:
		phase = Phase.CHARGE_LOOP
		character.melee_attack.play_charge_loop()
		character.animation_player.play("melee_charge_loop")


func _update_charge_loop(delta: float) -> void :
	hold_time += delta


	if hold_time >= CHARGE_READY_TIME:
		is_charge_ready = true


	if not character.melee_holding:
		if is_charge_ready:
			_play_slash_attack()
		else:
			_play_normal_attack()
		return


func _play_normal_attack() -> void :
	if phase == Phase.ATTACKING:
		return
	phase = Phase.ATTACKING
	character.melee_attack.attack(current_weapon_name)
	character.animation_player.play("melee_attack")
	await character.animation_player.animation_finished
	if not running or phase != Phase.ATTACKING:
		return
	dispatch("melee_to_move")


func _play_slash_attack() -> void :
	if phase == Phase.ATTACKING:
		return
	phase = Phase.ATTACKING
	character.melee_attack.play_slash_attack()
	character.animation_player.play("melee_charge_skill")
	start_dash()
	await character.animation_player.animation_finished
	if not running or phase != Phase.ATTACKING:
		return
	dispatch("melee_to_move")



func start_dash() -> void :
	dash_active = true
	dash_elapsed = 0.0
	dash_duration = 0.5
	dash_start_speed = 3000
	dash_direction = character.mouse_direction()

	character.set_collision_mask_value(3, false)


func _stop_dash() -> void :
	dash_active = false
	dash_elapsed = 0.0
	dash_duration = 0.0
	dash_start_speed = 0.0
	character.velocity = Vector2.ZERO
	character.set_collision_mask_value(3, true)




func _exit() -> void :
	running = false
	_stop_dash()
	character.melee_attack.stop()
