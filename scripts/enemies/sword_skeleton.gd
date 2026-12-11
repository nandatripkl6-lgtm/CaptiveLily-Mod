extends Boss

var skill4_timer: = 0.0
var next_skill: int

@onready var skill_sense_front: Area2D = $SkillSenseFront
@onready var skill_sense_back: Area2D = $SkillSenseBack


func _process(delta):
	skill4_timer += delta


func has_available_attack() -> int:
	if $LimboHSM.get_active_state().name != "Chase":
		return 0
	if stats.health <= stats.max_health / 2 and (skill4_timer > 10.0 or global_position.distance_to(target.global_position) > 300):
		return 4
	if skill_sense_front.overlaps_body(target):
		return 1
	if global_position.distance_to(target.global_position) < 120:
		return 3
	return 0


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
