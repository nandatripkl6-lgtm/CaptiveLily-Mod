extends RangedWeapon

@export var bullet_number: int = 3

func _ready() -> void :
	super ()
	var data: Dictionary = Game.weapon_current_stats.weapon_data[weapon_type]
	var mag_id: String = data["attachment_bullet"]
	if mag_id == "split_shot_module":
		var level = Game.weapon_current_stats.attachment_data[mag_id][0]
		bullet_number = level + 3

func fire_bullet():
	var dir = Vector2(cos(get_parent().global_rotation), sin(get_parent().global_rotation))
	var pos = muzzle.global_position
	for i in range(bullet_number):
		var spread = dir.rotated(randf_range(deg_to_rad(-10.0), deg_to_rad(10.0)))
		var bullet = projectile_scene.instantiate()
		bullet.damage_amount = damage_amount
		bullet.cri_rate = critical_rate
		bullet.penetration = penetration
		bullet.knockback = knockback
		bullet.muzzle_velocity = muzzle_velocity
		bullet.scale.x = bullet_length
		bullet.position = pos
		bullet.direction = spread
		bullet.rotation = spread.angle()
		var projectile_container = get_tree().current_scene.get_node_or_null("Projectiles")
		if projectile_container:
			projectile_container.add_child(bullet)
	Game.shake_screen(10.0, 0.1)
	fire_animation.stop()
	fire_animation.play("fire")
	SoundManager.play_sfx("shotgun_fire")
	eject_shell()
