extends Boss

var skill_timer: = 0.0
var next_skill: int
var attack3_timer: = 0.0

const BOSS_5_PROJECTILE_2 = preload("res://enemies/boss_5_projectile_2.tscn")

func _process(delta: float) -> void :
	skill_timer += delta
	attack3_timer += delta




func has_available_attack() -> int:
	if $LimboHSM.get_active_state().name != "Chase":
		return 0
	if attack3_timer > 15.0:
		attack3_timer = 0.0
		attack3()
	if skill_timer >= 3.0:
		return 2
	if global_position.distance_to(target.global_position) < 80:
		return 1
	return 0


func attack3():
	var elapsed: = 0.0
	while elapsed < 5.0:
		lava_ball()
		await get_tree().create_timer(0.2, false).timeout
		elapsed += 0.2



func lava_ball():
	var rand = randf()
	var pos: Vector2
	if rand < 0.2:
		pos = target.global_position
	else:
		pos = Vector2(randf_range( - 570, 570), randf_range(37 - 320, 37 + 320))
		var projectile = BOSS_5_PROJECTILE_2.instantiate()
		projectile.global_position = pos
		get_tree().current_scene.get_node("Projectiles").add_child(projectile)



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
