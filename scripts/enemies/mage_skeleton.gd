extends Boss


var skill_timer: = 0.0
var next_skill: int
@onready var marker_2d: Marker2D = $Facing / Marker2D
const SUMMONED_SKELETON = preload("res://enemies/summoned_skeleton.tscn")
const ENEMY_BIRTH_EFFECT = preload("res://effects/enemy_birth_effect.tscn")

func _process(delta: float) -> void :
	skill_timer += delta


func has_available_attack() -> int:
	if $LimboHSM.get_active_state().name != "Chase":
		return 0
	if skill_timer > 3.0:
		if is_summon_clear():
			var rand = randf()
			if rand < 0.4:
				return 1
			elif rand > 0.6:
				return 2
			else:
				for i in 5:
					attack3()
				skill_timer = 0.0
				return 3
		else:
			var rand = randf()
			return 1 if rand < 0.6 else 2
	return 0



func is_summon_clear():
	var summon = get_tree().get_nodes_in_group("BossSummon")
	return summon.is_empty()


func attack3():
	var pos = Vector2(randf_range( - 570, 570), randf_range(37 - 320, 37 + 320))
	var summon = SUMMONED_SKELETON.instantiate()
	var effect = ENEMY_BIRTH_EFFECT.instantiate()
	summon.global_position = pos
	effect.global_position = pos
	get_tree().current_scene.get_node("Effects").add_child(effect)
	get_parent().add_child(summon)


func _on_shield_hurt_box_hurt(damage: Damage) -> void :
	$Facing / SheildFlash.play()


func hide_hp_bar():
	drop_money()
	died.emit()
	if randf() < 0.10:
		var can_drop_heart := true
		if Game != null and Game.player_stats != null and Game.player_stats.max_health >= 10:
			can_drop_heart = false
		if can_drop_heart:
			var item_get_info = load("res://scenes/item_get_info.tscn").instantiate()
			item_get_info.item = "heart_container"
			if item_get_info is Node2D:
				(item_get_info as Node2D).global_position = global_position
			get_tree().current_scene.add_child(item_get_info)
	Game.UI.boss_hp_bar.hide_boss_hp()
