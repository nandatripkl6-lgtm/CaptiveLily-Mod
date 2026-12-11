extends Boss


var skill_timer: = 0.0
var next_skill: int

func _process(delta: float) -> void :
	skill_timer += delta


func has_available_attack() -> int:
	var dis = global_position.distance_to(target.global_position)
	if $LimboHSM.get_active_state().name != "Chase":
		return 0


	if skill_timer > 3.0:
		if dis < 350:
			return 2 if randf() < 0.7 else 3
		else:
			return 3

	if dis < 85:
		return 1
	return 0




func attack3(times: int):
	for i in times:
		var pos = Vector2(randf_range( - 570, 570), randf_range(37 - 320, 37 + 320))
		var projectile = load("res://enemies/boss_3_projectile_2.tscn").instantiate()
		projectile.global_position = pos
		get_tree().current_scene.get_node("Projectiles").add_child(projectile)
	SoundManager.play_sfx("Boss3Attack3")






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
