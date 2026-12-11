extends RangedWeapon

func fire_bullet():
	var dir = Vector2(cos(get_parent().global_rotation), sin(get_parent().global_rotation))
	var pos = muzzle.global_position + Vector2(0, 42)

	var grenade = projectile_scene.instantiate()
	grenade.damage_amount = damage_amount
	grenade.cri_rate = critical_rate
	grenade.range = range
	grenade.times = times
	grenade.knockback = knockback
	grenade.muzzle_velocity = muzzle_velocity
	grenade.global_position = pos
	grenade.direction = dir
	grenade.grenade_2.global_rotation = dir.angle()
	var projectile_container = get_tree().current_scene.get_node_or_null("Projectiles")
	if projectile_container:
		projectile_container.add_child(grenade)
	SoundManager.play_sfx("grenadelauncher_fire")
