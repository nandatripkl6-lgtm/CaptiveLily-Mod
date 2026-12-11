extends Boss

@onready var limbo_hsm: LimboHSM = $LimboHSM

signal stop_lighting

var next_skill: int








var parry_timer: = 0.0
var skill_timer: = 0.0

func _process(delta: float) -> void :
	parry_timer += delta
	skill_timer += delta



func has_available_attack() -> int:








	if limbo_hsm.get_active_state().name != "Chase":
		return 0
	if skill_timer > 2.0:
		if stats.health > stats.max_health * 0.8:
			return 1
		elif stats.health > stats.max_health * 0.6:
			return 1 if randf() < 0.5 else 2
		elif stats.health > stats.max_health * 0.25:
			var ran = randf()
			if ran < 0.6:
				return 3
			elif ran > 0.8:
				return 1
			else:
				return 2
		else:
			return 4
	return 0


func process_pending_damage():
	if pending_damage.is_empty():
		return

	if limbo_hsm.get_active_state().name == "Chase" and pending_damage[0].damage_type != Damage.DamageType.EXPLOSION:
		var parry_probability: float = clampf(parry_timer - 0.2, 0.0, 1.0)
		if randf() < parry_probability:

			var is_bullet = true if pending_damage[0].damage_type == Damage.DamageType.BULLET else false
			$LimboHSM / Chase.do_parry(is_bullet)
			parry_timer = 0.0
			pending_damage.clear()
			return

	for dmg: Damage in pending_damage:
		stats.take_damage(dmg)
	$HitFlash.flash()
	pending_damage.clear()


func teleport_to_center():
	position = Vector2.ZERO



func hide_hp_bar():
	died.emit()
	Game.UI.boss_hp_bar.hide_boss_hp()
	$Interactable.connect_start()


func change_cloth():
	animation_player.play("cloth")
	facing.scale.x = -1
