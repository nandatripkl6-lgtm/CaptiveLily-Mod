extends Enemy

@export var rat_yes_pot_no: bool

func emit_projectile():
	var summon
	if rat_yes_pot_no:
		summon = load("res://enemies/rat_potion.tscn").instantiate()
		summon.global_position = $Hurtbox / CollisionShape2D.global_position
		summon.player = target
	else:
		summon = load("res://enemies/pot_projectile.tscn").instantiate()
		SoundManager.play_sfx("MagicBall")
		var direction = $Hurtbox / CollisionShape2D.global_position.direction_to(target.sprite_2d.global_position)
		summon.global_position = $Hurtbox / CollisionShape2D.global_position
		summon.direction = direction

	get_tree().current_scene.get_node("Projectiles").add_child(summon)
