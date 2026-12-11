extends Hitbox


func _on_area_entered(target: Area2D) -> void :
	if target is Hurtbox:
		hit.emit(target)
		target.receive_hit(damage)
		if get_parent() != null and get_parent().has_method("on_katana_full_charge_hit"):
			get_parent().on_katana_full_charge_hit(target)
	if target.is_in_group("Parryable") and Game.weapon_current_stats.quick_slot_5 == "Katana":
		target.parry()

		parry_effect()



func parry_effect():
	$"../ParryAnimation".play("new_animation")
	SoundManager.play_sfx("Parry3")
	var local_slow_id: = Game.time_scale_manager.request(0.1)
	await get_tree().create_timer(0.15, true, false, true).timeout
	Game.time_scale_manager.release(local_slow_id)
