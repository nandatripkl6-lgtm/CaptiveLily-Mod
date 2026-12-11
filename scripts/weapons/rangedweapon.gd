extends WeaponBase
class_name RangedWeapon



@onready var muzzle: Marker2D = $Muzzle

@onready var fire_animation: AnimationPlayer = $FireAnimation

@onready var weapon_sprite: Sprite2D = $WeaponSprite

@onready var reload_bar: Node2D = $ReloadBar
@onready var reload_progress_bar: TextureProgressBar = $ReloadBar / ReloadProgressBar




@export var shell_sprite: CompressedTexture2D

@export var kick_max: = 15.0

@export var bullet_length: = 1.0

@export var recoil_decay_speed: = 15.0

@export var is_heavy_weapon: = false


var can_shoot: = true

var is_loading: = false

var recoil_angle: = 0.0

var shell_scene = preload("res://weapons_system/shell.tscn")

var kick_offset: = 0.0


var reload_tween: Tween = null
var reload_cancelled: = false


var damage_amount: = 30
var magazine_size: = 5
var reload_time: = 0.25
var fire_rate: = 2.5
var recoil_strength: = 12.0
var knockback: = 200.0
var penetration: = 0
var muzzle_velocity: = 700.0
var critical_rate: = 0.1
var range: = 200.0
var times: = 1


func _ready():
    get_stats_from_globals(weapon_type)


func get_stats_from_globals(weapon_name: String):
    var weapon_stats: Dictionary = Game.weapon_current_stats.weapon_stats[weapon_name]
    damage_amount = weapon_stats["damage"]
    magazine_size = weapon_stats["magazine_size"]
    reload_time = weapon_stats["reload_time"]
    fire_rate = weapon_stats["fire_rate"]
    recoil_strength = weapon_stats["recoil_strength"]
    if weapon_name not in ["GrenadeLauncher", "RocketLauncher"]:
        penetration = weapon_stats["penetration"]
    else:
        range = weapon_stats["range"]
        times = weapon_stats["times"]
    knockback = weapon_stats["knockback"]
    muzzle_velocity = weapon_stats["muzzle_velocity"]
    critical_rate = weapon_stats["critical_rate"]


func _process(delta: float) -> void :

    recoil_angle = move_toward(recoil_angle, 0.0, deg_to_rad(recoil_decay_speed) * delta)

    if kick_offset != 0.0:
        kick_offset = move_toward(kick_offset, 0.0, recoil_decay_speed * delta)
        position.x = kick_offset
        Game.cursor.set_cursor_size( - kick_offset * 0.1)

    reload_bar.global_position = Game.player.global_position + Vector2(-23, -88)
    reload_bar.global_rotation = 0

func shoot():
    if not can_shoot or is_loading or not visible:
            return

    var ammo_data: Dictionary = Game.weapon_current_stats.weapon_data[weapon_type]
    if Game != null and Game.cheat_unlimited_ammo:
            Game.refresh_cheat_unlimited_ammo()

    if ammo_data["ammo"] <= 0:
            reload()
            return


    recoil_angle += deg_to_rad(randf_range( - recoil_strength, recoil_strength))

    fire_bullet()
    var unlim: bool = (Game != null and Game.cheat_unlimited_ammo)
    if not Game.player_skill.is_matter_creation_on and not unlim:
            ammo_data["ammo"] -= 1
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
    if "penetration" in bullet:
        bullet.penetration = penetration
    if "range" in bullet:
        bullet.range = range
        bullet.times = times
    else:
        bullet.scale.x = bullet_length
    bullet.knockback = knockback
    bullet.muzzle_velocity = muzzle_velocity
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


func eject_shell():
    if not shell_sprite:
        return
    var shell = shell_scene.instantiate() as Shell
    shell.sprite = shell_sprite
    shell.global_position = weapon_sprite.global_position
    var rot = get_parent().global_rotation + deg_to_rad(randf_range(-15, 15))
    var dir = Vector2(cos(rot), sin(rot))
    var speed = randf_range(0, 200)
    shell.linear_velocity = dir * speed
    var shell_container = get_tree().current_scene.get_node_or_null("Decoration")
    if shell_container:
        shell_container.add_child(shell)


func reload():
    var ammo_data: Dictionary = Game.weapon_current_stats.weapon_data[weapon_type]


    if ammo_data["ammo"] >= magazine_size or is_loading or not visible:
        return


    if ammo_data["remain_ammo"] == 0:
        SoundManager.play_sfx("empty_magazine")
        return

    is_loading = true
    reload_cancelled = false

    reload_progress_bar.value = 0.0
    reload_progress_bar.show()
    reload_tween = get_tree().create_tween()
    reload_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
    reload_tween.tween_property(reload_progress_bar, "value", 1.0, reload_time).from(0.0)
    reload_tween.tween_callback(reload_progress_bar.hide)
    await reload_tween.finished

    if reload_cancelled:
        return

    var reload_amount = magazine_size - ammo_data["ammo"]
    var actual_reload = min(reload_amount, ammo_data["remain_ammo"])
    ammo_data["ammo"] += actual_reload
    ammo_data["remain_ammo"] -= actual_reload

    SoundManager.play_sfx("reload")
    is_loading = false
    reload_tween = null


func cancel_reload():
    if not is_loading:
        return

    reload_cancelled = true
    is_loading = false

    if reload_tween:
        reload_tween.kill()
        reload_tween = null

    _end_reload_ui()


func _end_reload_ui():
    reload_progress_bar.hide()
    reload_progress_bar.value = 0.0
