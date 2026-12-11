extends Node
class_name Stats


signal health_changed(current, max)
signal died

var float_text = preload("res://UI/float.tscn")
@onready var float_position: Marker2D = $"../FloatPosition"

@export var max_health: int = 100
@export var hurt_box: Hurtbox

@export var health: int = 100:
	set(value):
		if health == value or health == 0:
			return
		health = maxi(value, 0)
		health_changed.emit(health, max_health)
		if health == 0:
			died.emit()

func _ready() -> void :
	$"../Hurtbox".hurt.connect(_time_stop_hurt)


func is_alive() -> bool:
	return health > 0

func take_damage(dmg: Damage) -> void:
	var enemy = get_parent()
	var amount: Array = dmg.get_final_damage()
	var final_amount: int = int(amount[0])

	# Bonus Noa hanya berlaku untuk damage yang berasal dari Player.
	var player_originated: bool = bool(dmg.call("_is_player_originated_damage"))
	if final_amount > 0 and player_originated:
		var player_node: Node = Game.player if Game != null else null
		if player_node != null and is_instance_valid(player_node):
			if player_node.has_method("_noa_has_synergy"):
				var has_frost: bool = false
				var has_bleed: bool = false
				var now_ms: int = Time.get_ticks_msec()

				if enemy is Node2D:
					has_frost = int(enemy.get_meta("_noa_slow_until", 0)) > now_ms
					has_bleed = int(enemy.get_meta("_noa_bleed_until", 0)) > now_ms

				if has_frost and bool(player_node.call("_noa_has_synergy", "chrono", "frost")):
					final_amount = maxi(1, int(round(float(final_amount) * 1.25)))

				if has_frost and has_bleed and bool(player_node.call("_noa_has_synergy", "blood", "frost")):
					final_amount = maxi(1, int(round(float(final_amount) * 1.30)))

	health -= final_amount
	creat_float_text(final_amount, amount[1])
	if final_amount > 0 and player_originated and dmg.origin == Damage.Origin.WEAPON:
		var player_node: Node = Game.player if Game != null else null
		if player_node != null and is_instance_valid(player_node) and player_node.has_method("_on_weapon_hit_registered") and enemy is Node2D:
			player_node.call_deferred("_on_weapon_hit_registered", enemy as Node2D)

	if dmg.damage_type == Damage.DamageType.MELEE:
		SoundManager.play_sfx("SlashHit")

	if "is_blood" in enemy and enemy.is_blood:
		if dmg.damage_type == Damage.DamageType.BULLET:
			Game.effect_manager.spawn_blood_particles(dmg.damage_position, dmg.direction)
		if dmg.damage_type == Damage.DamageType.MELEE:
			Game.effect_manager.spawn_blood_effect(enemy.get_body_center(), dmg.direction, amount[1], amount[2])
		Game.effect_manager.spawn_blood_stain(enemy.global_position)

func heal(amount: int) -> void :
	health += amount

func creat_float_text(value: int, is_cri: bool):
	var ft = float_text.instantiate()
	ft.global_position = float_position.global_position + Vector2(randf_range(-5, 5), 0)
	ft.text = str(value)
	ft.is_critical = is_cri
	var ft_container = get_tree().current_scene.get_node_or_null("Effects")
	ft_container.add_child(ft)

func _time_stop_hurt(damage):
	if not Game.player_skill.is_law_of_time_on:
		return
	take_damage(damage)
