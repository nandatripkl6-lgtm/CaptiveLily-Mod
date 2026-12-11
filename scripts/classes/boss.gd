extends CharacterBody2D
class_name Boss

signal died()

@onready var hitbox: Hitbox = $Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var stats: Stats = $Stats
@onready var facing: Node2D = $Facing
@onready var sprite_2d: Sprite2D = $Facing / Sprite2D

@export var move_speed: float = 100.0
@export var acceleration: float = 1500.0
@export var animation_player: AnimationPlayer
var is_blood: = true

var slow_id: = -1

var target: Player
var pending_damage: Array[Damage] = []
var processed_damages: Array[Damage] = []

func _ready():
	add_to_group("enemies")
	if not target:
		var player = get_tree().get_first_node_in_group("Player")
		target = player

	Game.UI.boss_hp_bar.show_boss_hp(self)
	hurtbox.mouse_entered.connect(_skill_locked)

	var damage = Damage.new()
	damage.knockback = 100.0
	damage.source = self
	hitbox.damage = damage

	hurtbox.visible = true


func _physics_process(delta: float) -> void :
	process_pending_damage()


func _on_hurtbox_hurt(damage: Damage) -> void :
	apply_damage(damage)


func apply_damage(damage):
	if stats.health <= 0:
		return
	pending_damage.append(damage)




func _on_stats_died() -> void :
	$Hitbox.monitoring = false
	$Hitbox.monitorable = false
	$Hurtbox.monitorable = false
	$BodyCollision.set_deferred("disabled", true)
	remove_from_group("enemies")


func get_body_center() -> Vector2:
	var center = hurtbox.get_child(0) as CollisionShape2D
	return center.global_position if center else global_position


func has_available_attack() -> int:

	return 0


func process_pending_damage():
	if pending_damage.is_empty():
		return
	for dmg: Damage in pending_damage:
		stats.take_damage(dmg)
	$HitFlash.flash()
	pending_damage.clear()


func hide_hp_bar():
	died.emit()
	Game.UI.boss_hp_bar.hide_boss_hp()


func drop_money():
	var mana_count: int = maxi(1, int(stats.max_health / 50))
	if Game != null and Game.inventory_data != null:
		Game.inventory_data.money += mana_count * 10
	if Game != null and Game.player_skill != null:
		var energy_gain: int = (50 if (Game.current_chapter == 4 and Game.current_level <= 3) else 10) * mana_count
		Game.player_skill.blessing_of_the_angel_current_energy += energy_gain
		Game.player_skill.matter_creation_current_energy += energy_gain
		Game.player_skill.law_of_time_current_energy += energy_gain
		Game.player_skill.power_of_maou_current_energy += energy_gain
	SoundManager.play_sfx("ManaAbsorb")

func set_time_scale_slow():
	slow_id = Game.time_scale_manager.request(0.1)


func set_time_scale_back():
	Game.time_scale_manager.release(slow_id)
	slow_id = -1


func _skill_locked():

	if not Game.player_skill.is_lock_searching:
		return
	Game.player_skill.try_add_lock(self)
