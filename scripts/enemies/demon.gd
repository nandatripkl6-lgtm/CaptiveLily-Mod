extends Enemy

const DEMON_LAVA = preload("res://enemies/demon_lava.tscn")

func attack():
	var lava = DEMON_LAVA.instantiate()
	lava.global_position = global_position
	lava.dir = 1 if sprite_2d.flip_h == false else -1
	get_tree().current_scene.get_node("Effects").add_child(lava)


func _on_stats_died() -> void :
	$Hurtbox.set_deferred("monitorable", false)
	$BodyCollision.set_deferred("disabled", true)
	drop_money()
	remove_from_group("enemies")
	died.emit(self)


func play_sound():
	SoundManager.play_sfx("Boss5Explode2")
