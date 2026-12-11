extends RangedWeapon

func _ready() -> void :
	super ()
	Game.player_skill.skill_shoot.connect(_skill_shoot)



func shoot():
	if not can_shoot or is_loading or not visible:
		return

	var ammo_data: Dictionary = Game.weapon_current_stats.weapon_data[weapon_type]

	if ammo_data["ammo"] > 0:



		recoil_angle += deg_to_rad(randf_range( - recoil_strength, recoil_strength))
		fire_bullet()
		if not Game.player_skill.is_matter_creation_on:
			ammo_data["ammo"] -= 1
		kick_offset = clamp(kick_offset - recoil_strength, - kick_max, 0.0)

		can_shoot = false
		var cooldown = 1.0 / fire_rate
		await get_tree().create_timer(cooldown).timeout
		can_shoot = true
		return

	if ammo_data["ammo"] <= 0:
		reload()


func is_incremental_reload() -> bool:
	var ammo_data: Dictionary = Game.weapon_current_stats.weapon_data[weapon_type]
	return ammo_data["attachment_magzine"] != "speed_loader"


func fire_bullet():
	super ()
	Game.shake_screen(15.0, 0.12)
	SoundManager.play_sfx("pistol_fire")


func reload():
	var ammo_data: Dictionary = Game.weapon_current_stats.weapon_data[weapon_type]


	if ammo_data["ammo"] >= magazine_size or is_loading or not visible:
		return

	is_loading = true
	reload_cancelled = false

	$WeaponSprite.hide()
	$WeaponSprite2.show()
	var mag_id: String = ammo_data["attachment_magzine"]


	if mag_id == "speed_loader":
		SoundManager.play_sfx("Revolver-reload")
		reload_progress_bar.value = 0.0
		reload_progress_bar.show()
		reload_tween = get_tree().create_tween()
		reload_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		reload_tween.tween_property(reload_progress_bar, "value", 1.0, reload_time / 5.0).from(0.0)
		reload_tween.tween_callback(reload_progress_bar.hide)
		await reload_tween.finished
		if reload_cancelled:
			_end_reload_ui()
			reload_tween = null
			return

		ammo_data["ammo"] = magazine_size
		SoundManager.play_sfx("Revolver-reload-finish")


	else:
		while ammo_data["ammo"] < magazine_size:
			if reload_cancelled:
				break
			SoundManager.play_sfx("Revolver-reload")
			reload_progress_bar.value = 0.0
			reload_progress_bar.show()
			reload_tween = get_tree().create_tween()
			reload_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			reload_tween.tween_property(reload_progress_bar, "value", 1.0, reload_time / 5.0).from(0.0)
			reload_tween.tween_callback(reload_progress_bar.hide)
			await reload_tween.finished

			if reload_cancelled:
				break

			ammo_data["ammo"] += 1
			if ammo_data["ammo"] == magazine_size:
				SoundManager.play_sfx("Revolver-reload-finish")


	$WeaponSprite.show()
	$WeaponSprite2.hide()
	is_loading = false
	reload_tween = null



func _end_reload_ui():
	$WeaponSprite.show()
	$WeaponSprite2.hide()
	reload_progress_bar.hide()
	reload_progress_bar.value = 0.0


func _skill_shoot(target_pos):



	if not visible or is_loading:
		return




	var pos: = muzzle.global_position
	var dir: Vector2 = (target_pos - pos).normalized()
	if dir == Vector2.ZERO:

		dir = Vector2(cos(get_parent().global_rotation), sin(get_parent().global_rotation))


	var bullet = projectile_scene.instantiate()
	bullet.damage_amount = damage_amount
	bullet.cri_rate = 1.0
	bullet.penetration = penetration
	bullet.knockback = knockback
	bullet.muzzle_velocity = muzzle_velocity * 2.0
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

	Game.shake_screen(15.0, 0.12)
	SoundManager.play_sfx("pistol_fire")
