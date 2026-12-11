class_name Enemy
extends CharacterBody2D

signal died(enemy: Node)

@onready var hitbox: Hitbox = $Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var stats: Stats = $Stats

@export var move_speed: float = 100.0
@export var acceleration: float = 1500.0
@export var attack_range: = 50.0
@export var strength: int = 20
@export var animation_player: AnimationPlayer
@export var is_blood: = true


@export var separation_radius: = 32.0
@export var lateral_bias: = 0.1

@export var has_hurt_state: = true

var target: Player
var pending_damage: Array[Damage] = []

func _ready():
	add_to_group("enemies")
	if not target:
		var player = get_tree().get_first_node_in_group("Player")
		target = player

	hurtbox.mouse_entered.connect(_skill_locked)


	var damage = Damage.new()
	damage.knockback = 100.0
	damage.source = self
	hitbox.damage = damage

	hurtbox.visible = true

func _on_hurtbox_hurt(damage: Damage) -> void :
	apply_damage(damage)

func _on_stats_died() -> void :
	$Hitbox.monitoring = false
	$Hitbox.set_deferred("monitorable", false)
	$Hurtbox.set_deferred("monitorable", false)
	$BodyCollision.set_deferred("disabled", true)
	drop_money()
	remove_from_group("enemies")
	died.emit(self)


func drop_money():
	var mana_count: int = int(strength / 10.0)
	if mana_count <= 0:
		return
	if Game != null and Game.inventory_data != null:
		Game.inventory_data.money += mana_count * 10
	if Game != null and Game.player_skill != null:
		var energy_gain: int = (50 if (Game.current_chapter == 4 and Game.current_level <= 3) else 10) * mana_count
		Game.player_skill.blessing_of_the_angel_current_energy += energy_gain
		Game.player_skill.matter_creation_current_energy += energy_gain
		Game.player_skill.law_of_time_current_energy += energy_gain
		Game.player_skill.power_of_maou_current_energy += energy_gain
	SoundManager.play_sfx("ManaAbsorb")

func _process(_delta: float) -> void :
	pass


func _on_hitbox_hit(_hurtbox: Variant) -> void :
	pass


func apply_damage(damage):
	if stats.health <= 0:
		return
	if has_hurt_state:
		pending_damage.append(damage)
	else:
		stats.take_damage(damage)
		$HitFlash.flash()


func get_body_center() -> Vector2:
	var center = hurtbox.get_child(0) as CollisionShape2D
	return center.global_position if center else global_position


func _skill_locked():

	if not Game.player_skill.is_lock_searching:
		return
	if stats.health == 0:
		return
	Game.player_skill.try_add_lock(self)



func moose_attack_sound():
	SoundManager.play_sfx("HitGroud")
