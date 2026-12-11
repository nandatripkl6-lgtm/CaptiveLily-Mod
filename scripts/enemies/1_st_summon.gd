extends StaticBody2D
class_name AttackTower

signal died(node)

@onready var hurtbox: Hurtbox = $Hurtbox
@onready var stats: Stats = $Stats
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var attack_level: Marker2D = $AttackLevel
@onready var effect: AnimatedSprite2D = $Facing / effect


const _1_ST_SUMMON_FIRE = preload("res://enemies/1_st_summon_fire.tscn")
const _1_ST_PROJECTILE = preload("res://enemies/1_st_projectile.tscn")
const _1_ST_LASER = preload("res://enemies/1_st_laser.tscn")

var target: Player
var pending_damage: Array[Damage] = []
var skill_timer: = 0.0
var is_skill_activeted: = false
var source: Boss

func _ready():
	add_to_group("enemies")
	if not target:
		var player = get_tree().get_first_node_in_group("Player")
		target = player
	if not source:
		var v1st = get_tree().get_first_node_in_group("1st")
		source = v1st

	hurtbox.mouse_entered.connect(_skill_locked)

	animation_player.play("idle")


func _process(delta: float) -> void :
	skill_timer += delta
	if skill_timer > 4.0 and not is_skill_activeted and stats.health > 0:
		attack()

func attack():
	is_skill_activeted = true
	var ran = randf()
	if global_position.distance_squared_to(target.global_position) < 10000.0:
		if is_1st_health():

			if ran < 0.6:
				skill_fire(3.0)
			elif ran > 0.8:
				skill_projectiles(1)
			else:
				skill_projectiles(2)
		else:

			if ran < 0.3:
				skill_fire(3.0)
			elif ran >= 0.4 and ran < 0.5:
				skill_projectiles(1)
			elif ran >= 0.5 and ran < 0.6:
				skill_projectiles(2)
			elif ran >= 0.6 and ran < 0.8:
				skill_laser_circle()
			else:
				skill_laser_aim()
	else:
		if is_1st_health():

			if ran < 0.5:
				skill_projectiles(1)
			else:
				skill_projectiles(2)
		else:

			if ran < 0.2:
				skill_projectiles(1)
			elif ran >= 0.2 and ran < 0.4:
				skill_projectiles(2)
			elif ran >= 0.4 and ran < 0.7:
				skill_laser_circle()
			else:
				skill_laser_aim()



func skill_laser_aim():

	for i in range(5):
		effect.show()
		effect.play()

		await effect.animation_finished
		effect.hide()

		var instance = _1_ST_LASER.instantiate()
		instance.global_position = effect.global_position
		get_tree().current_scene.get_node("Effects").add_child(instance)
	reset_skill_time()


func skill_laser_circle():
	effect.show()
	effect.play()

	await effect.animation_finished
	effect.hide()

	var instance = _1_ST_LASER.instantiate()
	instance.type = 2
	instance.source = self
	instance.global_position = effect.global_position
	instance.tree_exited.connect(reset_skill_time)
	get_tree().current_scene.get_node("Effects").add_child(instance)



func skill_fire(time: float):
	var instance = _1_ST_SUMMON_FIRE.instantiate()
	instance.source = self
	instance.play_time = time
	instance.global_position = attack_level.global_position
	instance.tree_exited.connect(reset_skill_time)
	get_tree().current_scene.get_node("Effects").add_child(instance)


func skill_projectiles(type: int):
	if type == 1:
		for i in range(8):
			SoundManager.play_sfx("MagicBall")
			var direction = attack_level.global_position.direction_to(target.sprite_2d.global_position)
			spawn_projectile(attack_level.global_position, direction)
			await get_tree().create_timer(0.5, false).timeout
	elif type == 2:
		SoundManager.play_sfx("MagicBall")
		for i in range(12):
			var angle = PI * i / 6.0
			var direction = Vector2(cos(angle), sin(angle))
			spawn_projectile(attack_level.global_position, direction)
	reset_skill_time()


func spawn_projectile(pos: Vector2, dir: Vector2):
	var projectile = _1_ST_PROJECTILE.instantiate()
	projectile.global_position = pos
	projectile.direction = dir
	get_tree().current_scene.get_node("Projectiles").add_child(projectile)



func reset_skill_time():
	skill_timer = 0.0
	is_skill_activeted = false




func _skill_locked():

	if not Game.player_skill.is_lock_searching:
		return
	Game.player_skill.try_add_lock(self)


func _on_hurtbox_hurt(damage: Damage) -> void :
	apply_damage(damage)


func apply_damage(damage):
	if stats.health <= 0:
		return
	pending_damage.append(damage)


func _physics_process(delta: float) -> void :
	process_pending_damage()


func get_body_center() -> Vector2:
	var center = hurtbox.get_child(0) as CollisionShape2D
	return center.global_position if center else global_position


func process_pending_damage():
	if pending_damage.is_empty():
		return
	for dmg: Damage in pending_damage:
		stats.take_damage(dmg)
	$HitFlash.flash()
	pending_damage.clear()


func _on_stats_died() -> void :
	died.emit(self)
	$Hurtbox.monitorable = false
	$CollisionShape2D.set_deferred("disabled", true)
	remove_from_group("enemies")
	animation_player.play("break")


func is_1st_health() -> bool:
	if source:
		return source.stats.health == source.stats.max_health
	else:
		return false
