extends Boss

var next_skill: int

@onready var skill_1_sense_front: Area2D = $Skill1SenseFront
@onready var skill_3_sense_front: Area2D = $Skill3SenseFront

@onready var limbo_hsm: LimboHSM = $LimboHSM

var skill_timer: = 0.0
@export var chain_used: = false

func _process(delta: float) -> void :
	skill_timer += delta

func has_available_attack() -> int:
	if $LimboHSM.get_active_state().name != "Chase":
		return 0
	if stats.health <= stats.max_health * 0.65 and not chain_used:
		return 4
	if skill_3_sense_front.overlaps_body(target):
		return 3
	if skill_timer < randf_range(0.1, 0.5):
		return 0
	if skill_1_sense_front.overlaps_body(target):
		return 1
	return 2



func teleport_to_center():
	position = Vector2.ZERO


func hide_hp_bar():
	died.emit()
	Game.UI.boss_hp_bar.hide_boss_hp()
	var cur_sc := get_tree().current_scene
	var in_endless := Game.is_endless_mode or (cur_sc != null and cur_sc.scene_file_path.ends_with("endless_mode.tscn"))
	if not in_endless:
		Dialogic.start("chapter4", "4-boss-2")
		Game.dialogue_manager.mark_seen("4-boss-2")
		Game.is_in_story = true
