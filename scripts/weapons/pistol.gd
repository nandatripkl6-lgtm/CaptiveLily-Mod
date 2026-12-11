extends RangedWeapon


func shoot():
	if not can_shoot or is_loading or not visible:
		return


	recoil_angle += deg_to_rad(randf_range( - recoil_strength, recoil_strength))

	fire_bullet()
	kick_offset = clamp(kick_offset - recoil_strength, - kick_max, 0.0)

	can_shoot = false
	var cooldown = 1.0 / fire_rate
	await get_tree().create_timer(cooldown).timeout
	can_shoot = true


func fire_bullet():
	var dir = Vector2(cos(get_parent().global_rotation), sin(get_parent().global_rotation))
	var pos = muzzle.global_position
	var bullet = projectile_scene.instantiate()
	bullet.damage_amount = damage_amount
	bullet.cri_rate = critical_rate
	bullet.penetration = penetration
	bullet.knockback = knockback
	bullet.muzzle_velocity = muzzle_velocity
	bullet.scale.x = bullet_length
	bullet.global_position = pos
	bullet.direction = dir
	bullet.global_rotation = dir.angle()
	var projectile_container = get_tree().current_scene.get_node_or_null("Projectiles")
	if projectile_container:
		projectile_container.add_child(bullet)
	fire_animation.stop()
	fire_animation.play("fire")
	if shell_sprite:
		eject_shell()
	SoundManager.play_sfx("GlockFire")
