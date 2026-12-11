
extends Node2D
class_name WeaponManager

var quick_slots: = {1: null, 2: null, 3: null, 4: null}
var current_weapon: WeaponBase = null
var current_slot: = 1


func _ready() -> void :
    if get_tree().current_scene.name != "SafeRoom":
        Game.weapon_current_stats.weapon_change.connect(get_weapon)
        get_weapon()


func find_weapon_scene(v: String) -> PackedScene:
    match v:
        "Revolver": return preload("res://weapons_system/revolver.tscn")
        "SMG": return preload("res://weapons_system/smg.tscn")
        "Rifle": return preload("res://weapons_system/rifle.tscn")
        "Shotgun": return preload("res://weapons_system/shotgun.tscn")
        "Sniper": return preload("res://weapons_system/sniper.tscn")
        "Grenade": return preload("res://weapons_system/grenade_thrower.tscn")
        "GrenadeLauncher": return preload("res://weapons_system/grenade_launcher.tscn")
        "RocketLauncher": return preload("res://weapons_system/rocket_launcher.tscn")
        _: return null


func get_weapon():
    quick_slots[1] = find_weapon_scene(Game.weapon_current_stats.quick_slot_1)
    quick_slots[2] = find_weapon_scene(Game.weapon_current_stats.quick_slot_2)
    quick_slots[3] = find_weapon_scene(Game.weapon_current_stats.quick_slot_3)
    quick_slots[4] = find_weapon_scene(Game.weapon_current_stats.quick_slot_4)

    if is_instance_valid(current_weapon):
        if quick_slots.get(current_slot, null) != null:
            return
        unequip_weapon()
    else:
        current_weapon = null

    # Pertahankan slot aktif jika masih terisi.
    # Jika kosong, cari slot lain yang memiliki senjata.
    var slot_order: Array[int] = [current_slot, 1, 2, 3, 4]

    for slot in slot_order:
        if quick_slots.get(slot, null) != null:
            switch_to_slot(slot)
            return
func equip_weapon(weapon_scene: PackedScene):
    unequip_weapon()
    current_weapon = weapon_scene.instantiate()
    add_child(current_weapon)
    Game.cursor.check_weapon_cursor()
    SoundManager.play_sfx("switch_weapon")


func unequip_weapon():
    if current_weapon:
        current_weapon.set_process(false)
        current_weapon.queue_free()
        current_weapon = null


func switch_to_slot(i: int):
    if get_tree().current_scene.name == "SafeRoom":
        return

    if quick_slots.has(i):
        var scene = quick_slots[i]
        if scene != null:
            current_slot = i
            equip_weapon(scene)


func switch_to_next():
    var total_slots = quick_slots.size()
    var i = current_slot

    for n in range(total_slots):
        i = (i % total_slots) + 1
        if quick_slots[i] != null:
            switch_to_slot(i)
            break


func switch_to_previous():
    var total_slots = quick_slots.size()
    var i = current_slot

    for n in range(total_slots):
        i = (i - 2 + total_slots) % total_slots + 1
        if quick_slots[i] != null:
            switch_to_slot(i)
            break


func reload():
    if current_weapon and current_weapon.has_method("reload"):
        current_weapon.reload()


# =========================
# AUTO AIM WEAPON ROTATION
# =========================
func rotate_face(target_position: Vector2) -> void:
    look_at(target_position)

    if current_weapon and "recoil_angle" in current_weapon:
        rotation += current_weapon.recoil_angle
