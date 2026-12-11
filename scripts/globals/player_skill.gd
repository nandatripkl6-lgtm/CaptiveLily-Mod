extends Node
class_name PlayerSkill









var slow_id: = -1

signal eye_of_insight_end
signal skill_shoot(target_pos)
signal skill_energy_update()

signal skill_signal(skill_name, arg)

const LOCK_MARK = preload("res://effects/lock_mark.tscn")


var is_lock_searching: = false:
	set(value):

		if is_lock_searching != value:
			is_lock_searching = value
			_eye_of_insight_running(is_lock_searching)

var locked_enemies: = []
var max_lock_count: = 5


var is_power_of_maou_on: = false:
	set(v):
		if is_power_of_maou_on == v:
			return
		is_power_of_maou_on = v
		skill_signal.emit("power_of_maou", is_power_of_maou_on)

var is_law_of_time_on: = false:
	set(v):
		if is_law_of_time_on == v:
			return
		is_law_of_time_on = v
		skill_signal.emit("law_of_time", is_law_of_time_on)


var is_matter_creation_on: = false:
	set(v):
		if is_matter_creation_on == v:
			return
		is_matter_creation_on = v
		skill_signal.emit("matter_creation", is_matter_creation_on)

var power_of_maou_timer: = 0.0
var law_of_time_timer: = 0.0
var matter_creation_timer: = 0.0

@export var power_of_maou_lasttime: = 5
@export var law_of_time_lasttime: = 5
@export var matter_creation_lasttime: = 3



var no_cooldown_enabled: bool = false

@export var blessing_of_the_angel_max_energy: int = 1000
var blessing_of_the_angel_current_energy: int = blessing_of_the_angel_max_energy:
	set(v):
		var was_full: = blessing_of_the_angel_current_energy >= blessing_of_the_angel_max_energy
		blessing_of_the_angel_current_energy = clampi(v, 0, blessing_of_the_angel_max_energy)
		var is_full: = blessing_of_the_angel_current_energy >= blessing_of_the_angel_max_energy

		if not was_full and is_full and Game.is_in_battle:
			SoundManager.play_sfx("SkillRecharged")

		skill_energy_update.emit()
@export var matter_creation_max_energy: int = 1000
var matter_creation_current_energy: int = matter_creation_max_energy:
	set(v):
		var was_full: = matter_creation_current_energy >= matter_creation_max_energy
		matter_creation_current_energy = clampi(v, 0, matter_creation_max_energy)
		var is_full: = matter_creation_current_energy >= matter_creation_max_energy

		if not was_full and is_full and Game.is_in_battle:
			SoundManager.play_sfx("SkillRecharged")

		skill_energy_update.emit()
@export var law_of_time_max_energy: int = 1000
var law_of_time_current_energy: int = law_of_time_max_energy:
	set(v):
		var was_full: = law_of_time_current_energy >= law_of_time_max_energy
		law_of_time_current_energy = clampi(v, 0, law_of_time_max_energy)
		var is_full: = law_of_time_current_energy >= law_of_time_max_energy

		if not was_full and is_full and Game.is_in_battle:
			SoundManager.play_sfx("SkillRecharged")

		skill_energy_update.emit()
@export var power_of_maou_max_energy: int = 1000
var power_of_maou_current_energy: int = power_of_maou_max_energy:
	set(v):
		var was_full: = power_of_maou_current_energy >= power_of_maou_max_energy
		power_of_maou_current_energy = clampi(v, 0, power_of_maou_max_energy)
		var is_full: = power_of_maou_current_energy >= power_of_maou_max_energy

		if not was_full and is_full and Game.is_in_battle:
			SoundManager.play_sfx("SkillRecharged")

		skill_energy_update.emit()



func _process(delta: float) -> void :
	if Game.UI and Game.UI.pause_menu.visible:
		return
	if is_matter_creation_on and not is_law_of_time_on:
		matter_creation_timer += delta
		if matter_creation_timer > matter_creation_lasttime:
			is_matter_creation_on = false
			matter_creation_timer = 0.0
	if is_power_of_maou_on and not is_law_of_time_on:
		power_of_maou_timer += delta
		if power_of_maou_timer > power_of_maou_lasttime:
			is_power_of_maou_on = false
			power_of_maou_timer = 0.0
	if is_law_of_time_on:
		law_of_time_timer += delta
		if law_of_time_timer > law_of_time_lasttime:
			is_law_of_time_on = false
			law_of_time_timer = 0.0





func blessing_of_the_angel_available() -> bool:
	if Game.inventory_data.has_item("blessing_of_the_angel") and check_if_max("blessing_of_the_angel"):
		blessing_of_the_angel_current_energy = 0
		if no_cooldown_enabled:
			blessing_of_the_angel_current_energy = blessing_of_the_angel_max_energy
		return true
	else:
		return false


func matter_creation_available() -> bool:
	if Game.inventory_data.has_item("matter_creation") and check_if_max("matter_creation"):
		matter_creation_current_energy = 0
		if no_cooldown_enabled:
			matter_creation_current_energy = matter_creation_max_energy

		Game.weapon_current_stats.refill_weapon_to_max(Game.weapon_current_stats.quick_slot_1)
		Game.weapon_current_stats.refill_weapon_to_max(Game.weapon_current_stats.quick_slot_2)
		Game.weapon_current_stats.refill_weapon_to_max(Game.weapon_current_stats.quick_slot_3)
		Game.weapon_current_stats.refill_weapon_to_max(Game.weapon_current_stats.quick_slot_4)

		is_matter_creation_on = true
		matter_creation_timer = 0.0

		SoundManager.play_sfx("MatterCreation")

		return true
	else:
		return false

func law_of_time_available() -> bool:
	if Game.inventory_data.has_item("law_of_time") and check_if_max("law_of_time"):
		law_of_time_current_energy = 0
		if no_cooldown_enabled:
			law_of_time_current_energy = law_of_time_max_energy
		is_law_of_time_on = true
		law_of_time_timer = 0.0
		return true
	else:
		return false

func power_of_maou_available() -> bool:
	if Game.inventory_data.has_item("power_of_maou") and check_if_max("power_of_maou"):
		power_of_maou_current_energy = 0
		if no_cooldown_enabled:
			power_of_maou_current_energy = power_of_maou_max_energy

		is_power_of_maou_on = true
		power_of_maou_timer = 0.0
		SoundManager.play_sfx("MatterCreation")
		return true
	else:
		return false


func _eye_of_insight_running(v: bool):
	if v:
		slow_id = Game.time_scale_manager.request(0.1)
		locked_enemies.clear()

	else:
		Game.time_scale_manager.release(slow_id)
		slow_id = -1
		var targets: Array = locked_enemies.duplicate()
		locked_enemies.clear()
		fast_shoot(targets)


func try_add_lock(enemy: Node2D) -> bool:
	if not is_lock_searching:
		return false
	if not enemy:
		return false
	if locked_enemies.has(enemy):
		return false
	if locked_enemies.size() >= max_lock_count:
		return false

	locked_enemies.append(enemy)
	spwan_lock_effect(enemy)

	var current_enemies_number = get_tree().get_nodes_in_group("enemies").size()
	var max_lock = min(current_enemies_number, max_lock_count)
	if locked_enemies.size() == max_lock:
		is_lock_searching = false
	return true


func spwan_lock_effect(enemy: Node2D):
	var fx = LOCK_MARK.instantiate()
	fx.enemy = enemy
	enemy.add_child(fx)
	SoundManager.play_sfx("LockOn")


func fast_shoot(targets: Array):
	if targets.is_empty():
		return
	if Game.player.get_current_weapon().weapon_type == "Revolver":

		var shoot_queue: Array = targets.duplicate()

		var min_shots: = 5
		var extra: int = max(0, min_shots - shoot_queue.size())

		for i in extra:
			shoot_queue.append(targets.pick_random())

		for target in shoot_queue:
			if is_instance_valid(target):
				var target_pos: Vector2 = target.get_body_center()

				skill_shoot.emit(target_pos)
				await get_tree().create_timer(0.1, false).timeout
	eye_of_insight_end.emit()



func full_recharge_all_skill(play_sound: = true):
	blessing_of_the_angel_current_energy = blessing_of_the_angel_max_energy
	matter_creation_current_energy = matter_creation_max_energy
	law_of_time_current_energy = law_of_time_max_energy
	power_of_maou_current_energy = power_of_maou_max_energy

func check_if_max(skill_name) -> bool:
	match skill_name:
		"matter_creation":
			if matter_creation_current_energy == matter_creation_max_energy:
				return true
			else:
				return false
		"power_of_maou":
			if power_of_maou_current_energy == power_of_maou_max_energy:
				return true
			else:
				return false
		"blessing_of_the_angel":
			if blessing_of_the_angel_current_energy == blessing_of_the_angel_max_energy:
				return true
			else:
				return false
		"law_of_time":
			if law_of_time_current_energy == law_of_time_max_energy:
				return true
			else:
				return false
		_:
			return false

func reset():
	is_lock_searching = false
	is_power_of_maou_on = false
	is_law_of_time_on = false
	is_matter_creation_on = false
	power_of_maou_timer = 0.0
	law_of_time_timer = 0.0
	matter_creation_timer = 0.0
	locked_enemies.clear()
	full_recharge_all_skill()
