extends Boss








var is_phase_2_entered: = false
var from_weak_to_stand: = false

func process_pending_damage():
	if pending_damage.is_empty():
		return
	if $LimboHSM.get_active_state().name == "Attack":
		for dmg: Damage in pending_damage:
			stats.take_damage(dmg)
		$HitFlash.flash()
	if $LimboHSM.get_active_state().name == "Chase":

		pass
	pending_damage.clear()


func hide_hp_bar():
	died.emit()
	Game.UI.boss_hp_bar.hide_boss_hp()
	var cur_sc := get_tree().current_scene
	var in_endless := Game.is_endless_mode or (cur_sc != null and cur_sc.scene_file_path.ends_with("endless_mode.tscn"))
	if not in_endless:
		Dialogic.start("chapter3", "3-boss2")
		Game.dialogue_manager.mark_seen("3-boss2")
		Game.is_in_story = true
