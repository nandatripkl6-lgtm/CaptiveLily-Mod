extends WeaponBase
class_name ThrowableWeapon

@onready var throw_position: Marker2D = $ThrowPosition

const GRENADE_HAND = preload("res://weapons_system/weapon_sprites/grenade_hand.png")
const GRENADE_HANDEMPTY = preload("res://weapons_system/weapon_sprites/grenade_handempty.png")

var charging: = false
var charge_time: = 0.0

var damage_amount: = 30
var knockback: = 200.0
var muzzle_velocity: = 700.0
var critical_rate: = 0.1
var range: = 200.0
var times: = 1

func _ready():
    get_stats_from_globals(weapon_type)
    check_sprite()


func get_stats_from_globals(weapon_name: String):
    var weapon_stats: Dictionary = Game.weapon_current_stats.weapon_stats[weapon_name]
    damage_amount = weapon_stats["damage"]
    range = weapon_stats["range"]
    times = weapon_stats["times"]
    knockback = weapon_stats["knockback"]
    critical_rate = weapon_stats["critical_rate"]
    muzzle_velocity = weapon_stats["muzzle_velocity"]



func start_charge():
    if not charging:
        var data = Game.weapon_current_stats.weapon_data[weapon_type]
        if data["ammo"] <= 0:
            SoundManager.play_sfx("empty_magazine")
            return
        charging = true
        charge_time = 0.0
        set_process(true)

func _process(delta):

    if charging:
        charge_time += delta
        charge_time = min(charge_time, 1.5)


func release_charge():
    if charging:
        var data = Game.weapon_current_stats.weapon_data[weapon_type]
        if not Game.player_skill.is_matter_creation_on:
            if not (Game != null and Game.cheat_unlimited_ammo):
                data["ammo"] -= 1
        charging = false
        set_process(false)
        throw_grenade()
        check_sprite()


func throw_grenade():
    var dir = Vector2(cos(get_parent().global_rotation), sin(get_parent().global_rotation))
    var pos = throw_position.global_position + Vector2(0, 42)

    var grenade = projectile_scene.instantiate()
    grenade.global_position = pos
    grenade.direction = dir
    grenade.power = charge_time
    grenade.range = range
    grenade.times = times
    grenade.damage_amount = damage_amount
    grenade.cri_rate = critical_rate
    grenade.knockback = knockback
    grenade.muzzle_velocity = muzzle_velocity

    var projectile_container = get_tree().current_scene.get_node_or_null("Projectiles")
    if projectile_container:
        projectile_container.add_child(grenade)


func check_sprite():
    var data = Game.weapon_current_stats.weapon_data[weapon_type]
    if data["ammo"] > 0:
        $Sprite2D.texture = GRENADE_HAND
    else:
        $Sprite2D.texture = GRENADE_HANDEMPTY
