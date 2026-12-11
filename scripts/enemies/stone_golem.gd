extends Boss



const SUMMONED_STONE = preload("res://enemies/summoned_stone.tscn")
const ENEMY_BIRTH_EFFECT = preload("res://effects/enemy_birth_effect.tscn")

var next_skill: int
var skill_timer: = 0.0

func _process(delta: float) -> void :
	skill_timer += delta


func has_available_attack() -> int:
	if $LimboHSM.get_active_state().name != "Chase":
		return 0
	if skill_timer >= 3.0 and is_summon_clear():
		if randf() < 0.2:
			for i in 4:
				attack3()
		else:
			if stats.health > stats.max_health * 0.5:
				attack2(2)
			else:
				attack2(1)
		skill_timer = 0.0
		return 2
	if global_position.distance_to(target.global_position) < 80:
		return 1
	return 0



func attack2(arg: int):
	var pos = global_position
	var projectile = load("res://enemies/boss_4_skill.tscn").instantiate()
	projectile.global_position = pos
	projectile.skill_mode = arg
	get_tree().current_scene.get_node("Projectiles").add_child(projectile)



func is_summon_clear():
	var summon = get_tree().get_nodes_in_group("BossSummon")
	return summon.is_empty()


func attack3():
	var pos = Vector2(randf_range( - 570, 570), randf_range(37 - 320, 37 + 320))
	var summon = SUMMONED_STONE.instantiate()
	var effect = ENEMY_BIRTH_EFFECT.instantiate()
	summon.global_position = pos
	effect.global_position = pos
	get_tree().current_scene.get_node("Effects").add_child(effect)
	get_parent().add_child(summon)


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
