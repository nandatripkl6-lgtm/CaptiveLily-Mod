extends Node
class_name EffectManager

const BLOOD_SPRITE = preload("res://effects/blood_sprite.tscn")
const BLOOD_PARTICLES = preload("res://effects/blood_particles.tscn")
const EXPLOSION = preload("res://effects/explosion.tscn")
const BLOOD_EFFET = preload("res://effects/blood_effet.tscn")
const ROLL_SMOKE = preload("res://effects/roll_smoke.tscn")
const MANA_PARTICLES = preload("res://effects/mana_particles.tscn")
const BOSS_1_PROJECTILE = preload("res://enemies/boss_1_projectile.tscn")
const HEAL_EFFECT = preload("res://effects/heal_effect.tscn")
const BOSS_2_PROJECTILE = preload("res://enemies/boss_2_projectile.tscn")
const LIGHTING = preload("res://effects/lighting.tscn")
const BOSS_4_SUMMONED_SKILL = preload("res://enemies/boss_4_summoned_skill.tscn")
const BOSS_5_SUMMONED_SKILL = preload("res://enemies/boss_5_summoned_skill.tscn")
const RAT_POTION_EFFECT = preload("res://enemies/rat_potion_effect.tscn")

func spawn_explosion(pos: Vector2, type: int):
	var e = EXPLOSION.instantiate()
	e.global_position = pos
	e.rotation = 0
	e.type = type
	get_tree().current_scene.get_node("Effects").add_child(e)


func spawn_blood_particles(pos: Vector2, dir: Vector2):
	var fx = BLOOD_PARTICLES.instantiate()
	fx.global_position = pos
	fx.rotation = dir.angle()
	get_tree().current_scene.get_node("Effects").add_child(fx)
	fx.restart()


func spawn_blood_effect(pos: Vector2, dir: Vector2, is_cri: bool, is_big: bool):
	var fx = BLOOD_EFFET.instantiate()
	fx.global_position = pos
	fx.flip_h = false if dir.x < 0 else true
	fx.is_cri = is_cri
	fx.is_big = is_big
	get_tree().current_scene.get_node("Effects").add_child(fx)


func spawn_blood_stain(pos: Vector2):
	var fx = BLOOD_SPRITE.instantiate()
	fx.global_position = pos
	get_tree().current_scene.get_node("Effects").add_child(fx)


func spawn_mana_particles(pos: Vector2):
	var fx = MANA_PARTICLES.instantiate()
	fx.global_position = pos
	get_tree().current_scene.get_node("Effects").add_child(fx)
	fx.restart()



func spawn_perfect_roll_effect():
	%AnimationPlayer.play("perfect_roll_effect")


func spawn_death_effect():
	%AnimationPlayer.play("death_effect")
	SoundManager.play_sfx("Death")



func spawn_roll_smoke_effect(pos: Vector2, is_left: bool):
	var fx = ROLL_SMOKE.instantiate()
	fx.flip_h = !is_left
	fx.global_position = pos
	get_tree().current_scene.get_node("Effects").add_child(fx)


func spawn_heal_effect():
	var fx = HEAL_EFFECT.instantiate()
	get_tree().current_scene.get_node("Effects").add_child(fx)



func spawn_boss1_skill_effect():
	var rand = randf()
	var pos: Vector2
	if rand < 0.2:
		pos = get_parent().player.global_position
	else:
		pos = Vector2(randf_range( - 570, 570), randf_range(37 - 320, 37 + 320))
	var projectile = BOSS_1_PROJECTILE.instantiate()
	projectile.global_position = pos
	get_tree().current_scene.get_node("Projectiles").add_child(projectile)


func spawn_boss2_projectile(pos: Vector2, dir: Vector2):
	var projectile = BOSS_2_PROJECTILE.instantiate()
	projectile.global_position = pos
	projectile.direction = dir
	get_tree().current_scene.get_node("Projectiles").add_child(projectile)


func spawn_boss_4_summoned_effect(pos: Vector2):
	var fx = BOSS_4_SUMMONED_SKILL.instantiate()
	fx.global_position = pos
	get_tree().current_scene.get_node("Effects").add_child(fx)

func spawn_boss_5_summoned_effect(pos: Vector2):
	var fx = BOSS_5_SUMMONED_SKILL.instantiate()
	fx.global_position = pos
	get_tree().current_scene.get_node("Effects").add_child(fx)


func spawn_rat_potion_effect(pos: Vector2):
	SoundManager.play_sfx("PoisonPotion")
	var fx = RAT_POTION_EFFECT.instantiate()
	fx.global_position = pos
	get_tree().current_scene.get_node("Effects").add_child(fx)



func spwan_lighting_effect(reverse: bool):
	var timer: = 0.0
	SoundManager.play_sfx("Lighting1")
	while timer < 1.0:
		for i in 3:
			var fx1 = LIGHTING.instantiate()
			var fx2 = LIGHTING.instantiate()
			var pos1: = Vector2(randf_range(0, 570), randf_range(-320, 0) + 37) if reverse else Vector2(randf_range(0, 570), randf_range(0, 320) + 37)
			var pos2: = Vector2(randf_range(-570, 0), randf_range(0, 320) + 37) if reverse else Vector2(randf_range(-570, 0), randf_range(-320, 0) + 37)
			fx1.global_position = pos1
			fx2.global_position = pos2
			var dir = get_tree().current_scene.get_node("Effects")
			dir.add_child(fx1)
			dir.add_child(fx2)

		await get_tree().create_timer(0.05, false).timeout
		timer += 0.05


func time_stop_effect(arg: bool):
	if arg:
		SoundManager.play_sfx("TimeStop")
		%AnimationPlayer.play("time_stop_effect")
	else:
		SoundManager.play_sfx("TimeRestart")
		%AnimationPlayer.play("time_restart_effect")
