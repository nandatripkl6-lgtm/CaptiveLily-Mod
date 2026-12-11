
extends CharacterBody2D

class_name Player

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var char_shadow: Sprite2D = $"Char-shadow"

@onready var stats: PlayerStats = Game.player_stats
@onready var weapon_manager: WeaponManager = $WeaponManager
@onready var multiple_choices_icon: Node2D = $MultipleChoicesIcon
@onready var melee_attack: Node2D = $MeleeAttack

@onready var interaction_icon_1: AnimatedSprite2D = $MultipleChoicesIcon / InteractionIcon1
@onready var label_1: Label = $MultipleChoicesIcon / InteractionIcon1 / Label1
@onready var interaction_icon_2: AnimatedSprite2D = $MultipleChoicesIcon / InteractionIcon2
@onready var label_2: Label = $MultipleChoicesIcon / InteractionIcon2 / Label2
@onready var outline_manager: OutlineManager = $outline_manager

@export var animation_player: AnimationPlayer
@export var roll_timer: Timer
@export var invincible_timer: Timer
@export var limbo_hsm: LimboHSM

@export var max_stamina: float = 100.0
@export var stamina_regen: float = 25.0
@export var stamina: float = 100.0

var footstep_points: Array[Vector2] = []
@export var footstep_min_distance: = 15.0
@export var footstep_max_count: = 20
@export var maou: Maou
var _last_recorded_position: = Vector2.ZERO

var acceleration: = 1500.0

# =========================
# AUTO AIM
# =========================
@export var auto_aim_enabled: bool = false
@export var auto_aim_range: float = 500.0
@export var auto_dodge_enabled: bool = false
@export var auto_fire_enabled: bool = false

var roll_stamina: = 25.0

var direction: Vector2

var roll_requested: = false

var melee_holding: = false

var pending_damage: Damage = null

var interacting_with: Interactable
var interaction_options: Array = []
var current_option_index: = 0:
    set(v):
        current_option_index = v
        set_icon_UI()

var _invincible_next_id: = 1
var _invincible_requests: = {}
var maou_power_invincible_id = -1
var time_stop_invincible_id = -1

@export var is_in_slash_protection: = false
@export var core_module_slot: String = ""
@export var core_module_range: float = 440.0
var _core_module_timer: float = 0.0
var _cached_golem_stone_scene: PackedScene = null
var _active_core_fx_count: int = 0
var _noa_last_money_snapshot: int = 0
var _resume_melee_trace_active_v3: bool = false
var _resume_attack_diag_auto_elapsed: float = 0.0




func _ready() -> void :
    _last_recorded_position = global_position
    if Game.inventory_data != null:
        _noa_last_money_snapshot = int(Game.inventory_data.money)
        if not Game.inventory_data.money_changed.is_connected(_on_noa_inventory_money_changed):
            Game.inventory_data.money_changed.connect(_on_noa_inventory_money_changed)
        Game.inventory_data.item_get.connect(popup)
    Game.player = self
    auto_aim_enabled = Game.cheat_auto_aim
    auto_dodge_enabled = Game.cheat_auto_dodge
    auto_fire_enabled = Game.cheat_auto_fire
    auto_aim_enabled = Game.cheat_auto_aim
    auto_dodge_enabled = Game.cheat_auto_dodge
    auto_fire_enabled = Game.cheat_auto_fire
    Game.player_stats.died.connect(_on_player_died)
    Game.player_skill.skill_signal.connect(_skill_on)

    Game.cursor.check_weapon_cursor()
    if OS.is_debug_build():
        var diag_layer := CanvasLayer.new()
        diag_layer.name = "ResumeAttackDiagnostics"
        diag_layer.layer = 100
        diag_layer.process_mode = Node.PROCESS_MODE_ALWAYS
        var diag_button := Button.new()
        diag_button.name = "ResumeAttackDiagnosticButton"
        diag_button.text = "DIAG - ATTACK"
        diag_button.position = Vector2(24.0, 110.0)
        diag_button.custom_minimum_size = Vector2(140.0, 72.0)
        diag_button.focus_mode = Control.FOCUS_NONE
        diag_button.pressed.connect(_debug_print_resume_attack_state)
        diag_layer.add_child(diag_button)
        var diag_host: Node = get_tree().current_scene
        if diag_host == null:
            diag_host = get_tree().root
        diag_host.add_child(diag_layer)
        print("[RESUME_DIAG] Overlay created on ", OS.get_name(), " debug=", OS.is_debug_build())
    if Game.dialogue_manager.has_seen("3-0-Lili1") and Game.current_chapter == 3:
        $Sprite2D.self_modulate.a = 0.6


func popup(id):
    var path: = "res://resources/UI/icon/%s.png" % id
    if not ResourceLoader.exists(path):
        path = "res://weapons_system/attachment_sprite/%s.png" % id
        if not ResourceLoader.exists(path):
            return

    var picture: = load(path)
    var popup_inst = load("res://UI/popup_item.tscn").instantiate()
    popup_inst.texture = picture
    popup_inst.position = Vector2(0, -85)
    add_child(popup_inst)


func _on_player_died():
    interacting_with = null


func get_current_weapon() -> WeaponBase:
    return weapon_manager.current_weapon


func is_alive() -> bool:
    return limbo_hsm.get_active_state().name != "DeadState"


func can_roll() -> bool:
    return roll_timer.is_stopped() and stamina >= roll_stamina


func mouse_direction() -> Vector2:
    return (get_global_mouse_position() - global_position).normalized()


# =========================
# AUTO AIM TARGET SEARCH
# =========================
func get_auto_aim_target() -> Node2D:
    if not auto_aim_enabled:
        return null

    var best_target: Node2D = null
    var best_distance_squared: float = auto_aim_range * auto_aim_range

    var enemies = get_tree().get_nodes_in_group("enemies")

    for candidate in enemies:
        if not is_instance_valid(candidate):
            continue

        if not (candidate is Node2D):
            continue

        var enemy := candidate as Node2D

        if not enemy.has_method("get_body_center"):
            continue

        var enemy_stats = enemy.get("stats")

        if enemy_stats == null:
            continue

        var health = enemy_stats.get("health")

        if typeof(health) == TYPE_INT or typeof(health) == TYPE_FLOAT:
            if health <= 0:
                continue

        var target_position: Vector2 = enemy.get_body_center()

        var distance_squared := global_position.distance_squared_to(target_position)

        if distance_squared < best_distance_squared:
            best_distance_squared = distance_squared
            best_target = enemy

    return best_target


# =========================
# AUTO AIM POSITION
# =========================
func get_auto_aim_position() -> Vector2:
    var target := get_auto_aim_target()

    if target != null:
        return target.get_body_center()

    return get_global_mouse_position()


func is_controllable() -> bool:
    return not limbo_hsm.get_active_state().name in ["RollState", "DeadState", "HurtState", "PerfectRoll"]


func is_reloading() -> bool:
    var c_weapon = weapon_manager.current_weapon
    if c_weapon and "is_loading" in c_weapon and c_weapon.is_loading:
        return true
    else:
        return false


func set_outline(type: String) -> void :
    match type:
        "clean":
            outline_manager.release_outline("buffer")
        "normal":
            outline_manager.request_outline(
                "buffer",
                OutlineManager.PRIORITY_BUFFER,
                Color.WHITE,
                1.0,
                1.0
            )


func register_interactable(v: Interactable, options: Array) -> void :
    if not is_alive():
        return
    interacting_with = v
    interaction_options = options
    set_icon_UI()


func unregister_interactable() -> void :
    interacting_with = null
    interaction_options = []
    current_option_index = 0


func set_icon_UI():
    if interaction_options.is_empty():
        interaction_icon_1.hide()
        interaction_icon_2.hide()
        return

    if interaction_options.size() == 1:
        interaction_icon_1.show()
        interaction_icon_1.play("default")
        label_1.text = interaction_options[0]
        interaction_icon_2.hide()
        label_2.text = ""
        interaction_icon_1.self_modulate.a = 1.0
        label_1.self_modulate.a = 1.0
    elif interaction_options.size() == 2:
        interaction_icon_1.show()
        interaction_icon_1.play("arrow")
        label_1.text = interaction_options[0]
        interaction_icon_2.show()
        interaction_icon_2.play("arrow")
        label_2.text = interaction_options[1]
        if current_option_index == 0:
            interaction_icon_1.self_modulate.a = 1.0
            label_1.self_modulate.a = 1.0
            interaction_icon_2.self_modulate.a = 0.0
            label_2.self_modulate.a = 0.5
        elif current_option_index == 1:
            interaction_icon_1.self_modulate.a = 0.0
            label_1.self_modulate.a = 0.5
            interaction_icon_2.self_modulate.a = 1.0
            label_2.self_modulate.a = 1.0


func stamina_recover():
    stamina = max_stamina


func cancel_reload():
    var c_weapon = weapon_manager.current_weapon
    if c_weapon and c_weapon.has_method("cancel_reload"):
        c_weapon.cancel_reload()


func _input(event: InputEvent) -> void:
    if not (event is InputEventKey):
        return

    var key_event := event as InputEventKey
    if not key_event.pressed or key_event.echo or key_event.keycode != KEY_F10:
        return

    _debug_print_resume_attack_state()


func _debug_print_resume_attack_state() -> void:
    print("")
    print("========== RESUME ATTACK DIAGNOSTIC ==========")

    var state_name := "<null>"
    var active_state: Variant = null

    if is_instance_valid(limbo_hsm):
        active_state = limbo_hsm.get_active_state()
        if active_state != null:
            state_name = str(active_state.name)

    var controllable := (
        active_state != null
        and not state_name in ["RollState", "DeadState", "HurtState", "PerfectRoll"]
    )

    var ui_clear := false
    var ui_details: Array[String] = []

    if is_instance_valid(Game.UI):
        if Game.UI.has_method("is_ui_clear"):
            ui_clear = bool(Game.UI.call("is_ui_clear"))

        for panel_name in ["shop", "weapon_box", "pause_menu", "recollection_panel", "cg_gallery_panel"]:
            if panel_name in Game.UI:
                var panel_value: Variant = Game.UI.get(panel_name)

                if panel_value is CanvasItem:
                    ui_details.append("%s.visible=%s" % [panel_name, str(panel_value.visible)])
                else:
                    ui_details.append("%s.valid=%s" % [panel_name, str(is_instance_valid(panel_value))])

    var can_input := false
    if is_instance_valid(Game.UI):
        can_input = Game.can_player_input()

    var weapon_name := "<null>"
    var current_slot := -1

    if is_instance_valid(weapon_manager):
        current_slot = weapon_manager.current_slot
        if is_instance_valid(weapon_manager.current_weapon):
            weapon_name = weapon_manager.current_weapon.get_class()

    var quick_slots: Array[String] = [
        str(Game.weapon_current_stats.quick_slot_1),
        str(Game.weapon_current_stats.quick_slot_2),
        str(Game.weapon_current_stats.quick_slot_3),
        str(Game.weapon_current_stats.quick_slot_4),
        str(Game.weapon_current_stats.quick_slot_5)
    ]

    var health_value := -1
    if Game.player_stats != null:
        health_value = Game.player_stats.health

    print("SCENE=", get_tree().current_scene.name if get_tree().current_scene != null else "<null>")
    print("CAN_PLAYER_INPUT=", can_input)
    print("UI_IS_CLEAR=", ui_clear)
    print("UI_PANELS=", ", ".join(ui_details))
    print("GAME_PAUSE=", Game.pause)
    print("GAME_IS_IN_STORY=", Game.is_in_story)
    print("GAME_IS_IN_BATTLE=", Game.is_in_battle)
    print("PLAYER_STATE=", state_name)
    print("PLAYER_CONTROLLABLE=", controllable)
    print("PLAYER_HEALTH=", health_value)
    print("CURRENT_WEAPON=", weapon_name)
    print("CURRENT_SLOT=", current_slot)
    print("QUICK_SLOTS=", quick_slots)
    print("MELEE_HOLDING=", melee_holding)
    print("SHOOT_INPUT=", Input.is_action_pressed("shoot"))
    print("MELEE_INPUT=", Input.is_action_pressed("melee_attack"))
    print("EQUIPPED_CORES=", _get_equipped_core_modules_safe())
    print("CORE_MODULE_SLOT=", core_module_slot)
    print("GAME_EQUIPPED_CORE=", Game.equipped_core_module)
    print("========== END DIAGNOSTIC ==========")

func _unhandled_input(event):
    if not is_controllable() or not Game.can_player_input():
        return

    if event.is_action_pressed("roll") and can_roll():
        roll_requested = true
        roll_timer.start()

    if limbo_hsm.get_active_state().name == "BufferState":
        return

    if Game.is_in_battle:
        if event.is_action_pressed("skill_q"):
            Game.player_skill.power_of_maou_available()
        if event.is_action_pressed("skill_e"):
            Game.player_skill.law_of_time_available()
        if event.is_action_pressed("skill_t"):
            Game.player_skill.matter_creation_available()

    if limbo_hsm.get_active_state().name == "MeleeAttack":
        return

    if event.is_action_pressed("weapon_slot_1"):
        weapon_manager.switch_to_slot(1)
    if event.is_action_pressed("weapon_slot_2"):
        weapon_manager.switch_to_slot(2)
    if event.is_action_pressed("weapon_slot_3"):
        weapon_manager.switch_to_slot(3)
    if event.is_action_pressed("weapon_slot_4"):
        weapon_manager.switch_to_slot(4)
    if event.is_action_pressed("swith_weapon_next"):
        weapon_manager.switch_to_next()
    if event.is_action_pressed("swith_weapon_previous"):
        weapon_manager.switch_to_previous()

    if event.is_action_pressed("reload"):
        weapon_manager.reload()

    if interacting_with:
        if event.is_action_pressed("interact"):
            if interaction_options.size() == 1:
                interacting_with.interact(interaction_options[0])
            elif interaction_options.size() == 2:
                interacting_with.interact(interaction_options[current_option_index])
        if event.is_action_pressed("all_up") or event.is_action_pressed("all_down"):
            if interaction_options.size() == 2:
                if current_option_index == 0:
                    current_option_index = 1
                elif current_option_index == 1:
                    current_option_index = 0
            else:
                current_option_index = 0


func _process(delta: float) -> void :
    if OS.is_debug_build():
        var trace_pressed: bool = Input.is_action_pressed("melee_attack")

        if trace_pressed and not _resume_melee_trace_active_v3:
            var trace_state: String = "<invalid>"
            if is_instance_valid(limbo_hsm):
                var trace_active = limbo_hsm.get_active_state()
                if is_instance_valid(trace_active):
                    trace_state = str(trace_active.name)

            var trace_can_input: bool = false
            if Game != null:
                trace_can_input = Game.can_player_input()

            var trace_slot5: String = "<invalid>"
            if Game != null and is_instance_valid(Game.weapon_current_stats):
                trace_slot5 = str(Game.weapon_current_stats.quick_slot_5)

            var trace_weapon: String = "<null>"
            if is_instance_valid(weapon_manager) and is_instance_valid(weapon_manager.current_weapon):
                trace_weapon = str(weapon_manager.current_weapon.name)

            print(
                "[MELEE_TRACE] DOWN",
                " can_input=", trace_can_input,
                " state=", trace_state,
                " controllable=", is_controllable(),
                " quick_slot_5=", trace_slot5,
                " holding_before=", melee_holding,
                " current_weapon=", trace_weapon
            )

        elif not trace_pressed and _resume_melee_trace_active_v3:
            print(
                "[MELEE_TRACE] UP",
                " state=", limbo_hsm.get_active_state().name,
                " quick_slot_5=", Game.weapon_current_stats.quick_slot_5,
                " holding=", melee_holding
            )

        _resume_melee_trace_active_v3 = trace_pressed
    if OS.is_debug_build() and Game != null and (Game.is_in_battle or Game.is_endless_mode):
        _resume_attack_diag_auto_elapsed += delta
        if _resume_attack_diag_auto_elapsed >= 2.0:
            _resume_attack_diag_auto_elapsed = 0.0
            _debug_print_resume_attack_state()
    else:
        _resume_attack_diag_auto_elapsed = 0.0
    if roll_timer.is_stopped():
        stamina = clampf(stamina + stamina_regen * delta, 0, max_stamina)

    if interacting_with and Game.can_player_input():
        multiple_choices_icon.show()
    else:
        multiple_choices_icon.hide()

    if Input.is_action_just_released("melee_attack"):
        melee_holding = false

    if not Game.can_player_input():
        melee_holding = false
        return

    if is_controllable() and limbo_hsm.get_active_state().name != "BufferState":
        if get_tree().current_scene.name != "SafeRoom":
            attack()
            rotate_face()
        elif not is_zero_approx(direction.x):
            sprite_2d.flip_h = false if direction.x > 0 else true


func _physics_process(_delta: float) -> void :
    _update_core_module_auto_attack(get_physics_process_delta_time())
    direction = Input.get_vector("move_left", "move_right", "move_up", "move_down") if Game.can_player_input() else Vector2.ZERO

    if !maou:
        return
    if global_position.distance_to(maou.global_position) < 75.0:
        footstep_points.clear()
        return
    var dist = global_position.distance_to(_last_recorded_position)
    if dist > footstep_min_distance:
        footstep_points.append(global_position)
        _last_recorded_position = global_position
        if footstep_points.size() > footstep_max_count:
            footstep_points.pop_front()


func attack():
    if Game.weapon_current_stats.quick_slot_5 != "":
        if Input.is_action_pressed("melee_attack"):
            melee_holding = true
    if weapon_manager.current_weapon:
        if Input.is_action_pressed("shoot") or (auto_fire_enabled and weapon_manager.current_weapon is RangedWeapon and get_auto_aim_target() != null):
            if weapon_manager.current_weapon.has_method("start_charge"):
                weapon_manager.current_weapon.start_charge()
            else:
                weapon_manager.current_weapon.shoot()
        if Input.is_action_just_released("shoot"):
            if weapon_manager.current_weapon.has_method("release_charge"):
                weapon_manager.current_weapon.release_charge()


# =========================
# AUTO AIM ROTATION
# =========================


func rotate_face() -> void:
        var aim_position: Vector2 = get_auto_aim_position()

        if MobileInput.is_mobile_aim_active():
                aim_position = MobileInput.get_mobile_aim_position()

                var auto_target = get_auto_aim_target()
                if auto_target != null:
                        aim_position = auto_target.get_body_center()

        weapon_manager.rotate_face(aim_position)

        if aim_position.x > global_position.x:
                weapon_manager.scale.y = 1
                sprite_2d.flip_h = false
        else:
                weapon_manager.scale.y = -1
                sprite_2d.flip_h = true




func _on_hurtbox_hurt(damage: Damage) -> void :
    if stats.health <= 0:
        return
    if limbo_hsm.get_active_state().name in ["RollState", "PerfectRoll"]:
        return
    if is_in_slash_protection and damage.damage_type == damage.DamageType.PROJECTILE:
        return
    pending_damage = damage


func _sfx_footstep():
    SoundManager.play_sfx("Footstep3")


func _skill_on(skill_name, arg):
    match skill_name:
        "matter_creation":
            if arg:
                outline_manager.request_outline(
                    "matter_creation",
                    OutlineManager.PRIORITY_SKILL,
                    Color.CORAL,
                    2.0,
                    0.0
                )
            else:
                outline_manager.release_outline("matter_creation")

        "power_of_maou":
            if arg:
                outline_manager.request_outline(
                    "power_of_maou",
                    OutlineManager.PRIORITY_SKILL,
                    Color.CRIMSON,
                    2.0,
                    0.0
                )
                maou_power_invincible_id = request_invincible("power_of_maou")
            else:
                outline_manager.release_outline("power_of_maou")
                release_invincible(maou_power_invincible_id)
                maou_power_invincible_id = -1

        "law_of_time":
            if arg:
                Game.effect_manager.time_stop_effect(true)
                get_tree().paused = true
                PhysicsServer2D.set_active(true)
                time_stop_invincible_id = request_invincible("time_stop")
            else:
                Game.effect_manager.time_stop_effect(false)
                get_tree().paused = false
                release_invincible(time_stop_invincible_id)
                time_stop_invincible_id = -1


func request_invincible(source: String = "") -> int:
    var id: = _invincible_next_id
    _invincible_next_id += 1
    _invincible_requests[id] = source
    _update_invincible_state()
    return id


func release_invincible(id: int) -> void :
    if _invincible_requests.erase(id):
        _update_invincible_state()


func clear_all_invincible() -> void :
    _invincible_requests.clear()
    _update_invincible_state()


func is_invincible() -> bool:
    return not _invincible_requests.is_empty()


func _update_invincible_state() -> void :
    $Hurtbox / CollisionShape2D.set_deferred("disabled", is_invincible())
    $Hurtbox2 / CollisionShape2D.set_deferred("disabled", is_invincible())



func _has_noa_blessing(b_type: String) -> bool:
    if Game == null or Game.inventory_data == null:
        return false
    var arr = Game.inventory_data.items.get("noa_active_blessings", [])
    if arr is Array:
        for b in arr:
            if b is Dictionary and str(b.get("type", "")) == b_type:
                return true
    return false

func _get_equipped_core_modules_safe() -> Array[String]:
    var res: Array[String] = []
    if Game != null and Game.has_meta("equipped_core_modules"):
        var raw_ec = Game.get_meta("equipped_core_modules")
        if raw_ec is Array:
            for item in raw_ec:
                var cid := str(item)
                if cid != "" and not res.has(cid):
                    res.append(cid)
                    if res.size() >= 2:
                        break
    var single_id := _get_active_core_module_id()
    if res.is_empty() and single_id != "":
        res.append(single_id)
    return res

func _has_core_synergy(core_a: String, core_b: String) -> bool:
    var eq := _get_equipped_core_modules_safe()
    return eq.has(core_a) and eq.has(core_b)

func _on_noa_inventory_money_changed(current_money: int) -> void:
    var previous_money: int = _noa_last_money_snapshot
    _noa_last_money_snapshot = current_money

    var gained_coins: int = current_money - previous_money
    if gained_coins <= 0:
        return

    if Game == null or Game.inventory_data == null:
        return

    if Game.inventory_data.unlimited_money_enabled:
        return

    if not _noa_has_synergy("avarice", "chrono"):
        return

    if Game.player_skill != null:
        var energy_gain: int = gained_coins * 4
        var ps = Game.player_skill

        ps.blessing_of_the_angel_current_energy += energy_gain
        ps.matter_creation_current_energy += energy_gain
        ps.law_of_time_current_energy += energy_gain
        ps.power_of_maou_current_energy += energy_gain

    var cooldown_reduction: float = float(gained_coins) * 0.12

    for cid in _core_module_timers.keys():
        _core_module_timers[cid] = maxf(
            0.20,
            float(_core_module_timers[cid]) - cooldown_reduction
        )

    _core_module_timer = maxf(
        0.20,
        _core_module_timer - cooldown_reduction
    )

func _grant_core_coins(amount: int) -> void:
    if amount <= 0 or Game == null or Game.inventory_data == null:
        return

    if "money" in Game.inventory_data:
        Game.inventory_data.money += amount

    if _has_core_synergy("vital_ward", "gilded_surge"):
        var acc: int = int(get_meta("_blessed_treasury_acc", 0)) + amount
        while acc >= 100:
            acc -= 100
            _core_module_timer = maxf(0.12, _core_module_timer - 0.35)
        set_meta("_blessed_treasury_acc", acc)

    if _has_noa_blessing("vitality"):
        var threshold: int = 80 if _noa_has_synergy("avarice", "vitality") else 150
        var v_acc: int = int(get_meta("_gilded_vit_acc", 0)) + amount

        while v_acc >= threshold:
            if not _try_core_vitality_heal(2500):
                break
            v_acc -= threshold

        set_meta("_gilded_vit_acc", v_acc)

func _try_core_vitality_heal(cooldown_ms: int = 7500) -> bool:
    if Game == null or Game.player_stats == null:
        return false

    var effective_cooldown: int = 4000 if _noa_has_synergy("chrono", "vitality") else cooldown_ms
    var now_ms: int = Time.get_ticks_msec()
    var last_ms: int = int(get_meta("_core_vit_heal_ms", 0))

    if now_ms - last_ms < effective_cooldown:
        return false

    if Game.player_stats.is_full_heal():
        if _noa_has_synergy("avarice", "vitality"):
            set_meta("_core_vit_heal_ms", now_ms)
            if Game.inventory_data != null and "money" in Game.inventory_data:
                Game.inventory_data.money += 25
            return true
        return false

    set_meta("_core_vit_heal_ms", now_ms)
    Game.player_stats.heal(1)

    if Game.effect_manager != null and Game.effect_manager.has_method("spawn_heal_effect"):
        Game.effect_manager.spawn_heal_effect()

    if _noa_has_synergy("chrono", "vitality") and Game.player_skill != null:
        Game.player_skill.blessing_of_the_angel_current_energy += 15
        Game.player_skill.matter_creation_current_energy += 15
        Game.player_skill.law_of_time_current_energy += 15
        Game.player_skill.power_of_maou_current_energy += 15

    return true


func _noa_reduce_core_vitality_cooldown(reduction_ms: int = 600) -> void:
    var last_ms: int = int(get_meta("_core_vit_heal_ms", 0))
    if last_ms <= 0:
        return
    set_meta("_core_vit_heal_ms", maxi(0, last_ms - maxi(0, reduction_ms)))


# Revamp Noa Blessing: aturan universal untuk semua core.
const NOA_CHRONO_CD_MULT := 0.85
const NOA_VITALITY_HITS_PER_HEAL := 14
const NOA_VITALITY_HEAL_COOLDOWN_MS := 6000
const NOA_AVARICE_DMG_PER_100_COINS := 0.01
const NOA_AVARICE_DMG_CAP := 0.20

func _noa_core_has_tag(tag: String) -> bool:
    return _has_noa_blessing(tag)


func _noa_alive(n) -> bool:
    if n == null or not is_instance_valid(n) or not (n is Node2D):
        return false
    var st = n.get("stats")
    if st != null and "health" in st and st.health <= 0:
        return false
    return true

func _noa_direct_damage(target, amount: int, dmg_type: int = Damage.DamageType.PROJECTILE, knockback: float = 0.0) -> void:
    if amount <= 0 or not _noa_alive(target):
        return

    var tracked_enemy := target as Node2D
    if tracked_enemy != null:
        tracked_enemy.set_meta("_noa_core_hit_until", Time.get_ticks_msec() + 4000)
        _noa_track_enemy_death(tracked_enemy)

    var dmg := Damage.new()
    dmg.amount = amount
    dmg.damage_type = dmg_type
    dmg.source = self
    dmg.direction = (target.global_position - global_position).normalized()
    dmg.damage_position = target.global_position
    dmg.knockback = knockback

    var hurtbox = target.get_node_or_null("Hurtbox")
    if hurtbox != null and hurtbox.has_signal("hurt"):
        hurtbox.hurt.emit(dmg)
    else:
        var est = target.get("stats")
        if est != null and est.has_method("take_damage"):
            est.take_damage(dmg)

func _noa_has_synergy(blessing_a: String, blessing_b: String) -> bool:
    return _has_noa_blessing(blessing_a) and _has_noa_blessing(blessing_b)


func _noa_status_key(tag: String) -> String:
    match tag:
        "frost":
            return "_noa_slow_until"
        "blood":
            return "_noa_bleed_until"
        "flame":
            return "_noa_burn_until"
    return ""


func _noa_has_status(target: Node2D, tag: String) -> bool:
    if not is_instance_valid(target):
        return false
    var key := _noa_status_key(tag)
    if key == "":
        return false
    return int(target.get_meta(key, 0)) > Time.get_ticks_msec()


func _noa_mark_status(target: Node2D, tag: String, duration: float, tick_damage: int = 0) -> void:
    if not is_instance_valid(target) or duration <= 0.0:
        return

    var key := _noa_status_key(tag)
    if key == "":
        return

    var now_ms: int = Time.get_ticks_msec()
    var new_expiry: int = now_ms + maxi(1, int(round(duration * 1000.0)))
    var old_expiry: int = int(target.get_meta(key, 0))

    target.set_meta(key, maxi(old_expiry, new_expiry))

    if tick_damage > 0:
        target.set_meta("_noa_%s_tick_damage" % tag, tick_damage)

    _noa_track_enemy_death(target)


func _noa_track_enemy_death(target: Node2D) -> void:
    if not is_instance_valid(target):
        return
    if bool(target.get_meta("_noa_death_tracking", false)):
        return

    var stats_node = target.get("stats")
    if stats_node == null or not (stats_node is Object):
        return
    if not stats_node.has_signal("died"):
        return

    var callback: Callable = _on_noa_tracked_enemy_died.bind(target)
    if not stats_node.is_connected("died", callback):
        var connect_error: int = stats_node.connect("died", callback, CONNECT_ONE_SHOT)
        if connect_error != OK:
            return

    target.set_meta("_noa_death_tracking", true)


func _noa_apply_area_damage(center: Vector2, radius: float, amount: int, excluded: Node2D = null) -> void:
    if amount <= 0:
        return

    for node in get_tree().get_nodes_in_group("enemies"):
        if node == excluded or not _noa_alive(node):
            continue

        var enemy := node as Node2D
        if enemy == null:
            continue

        if enemy.global_position.distance_to(center) <= radius:
            _noa_direct_damage(
                enemy,
                amount,
                Damage.DamageType.EXPLOSION,
                0.0
            )


func _noa_apply_spread_dot(target: Node2D, tag: String, tick_damage: int) -> void:
    if not is_instance_valid(target) or not _noa_alive(target):
        return

    var dmg: int = maxi(1, tick_damage)

    match tag:
        "blood":
            _noa_dot(target, dmg, 4, 0.6, "_noa_bleed", false)
        "flame":
            _noa_dot(target, dmg, 4, 0.7, "_noa_burn", false)


func _noa_spread_blood_flame(source: Node2D, bleed_damage: int, burn_damage: int) -> void:
    if not is_instance_valid(source):
        return

    var center: Vector2 = source.global_position

    for node in get_tree().get_nodes_in_group("enemies"):
        if node == source or not _noa_alive(node):
            continue

        var enemy := node as Node2D
        if enemy == null:
            continue

        if enemy.global_position.distance_to(center) > 120.0:
            continue

        _noa_apply_spread_dot(enemy, "blood", bleed_damage)
        _noa_apply_spread_dot(enemy, "flame", burn_damage)


func _on_noa_tracked_enemy_died(target: Node2D) -> void:
    if not is_instance_valid(target):
        return
    if bool(target.get_meta("_noa_death_processed", false)):
        return

    target.set_meta("_noa_death_processed", true)

    if _noa_has_synergy("avarice", "might"):
        var core_hit_until: int = int(target.get_meta("_noa_core_hit_until", 0))
        if core_hit_until >= Time.get_ticks_msec():
            _grant_core_coins(8)

    var had_frost: bool = _noa_has_status(target, "frost")
    var had_bleed: bool = _noa_has_status(target, "blood")
    var had_burn: bool = _noa_has_status(target, "flame")

    var bleed_damage: int = int(target.get_meta("_noa_blood_tick_damage", 0))
    var burn_damage: int = int(target.get_meta("_noa_flame_tick_damage", 0))
    var death_position: Vector2 = target.global_position

    # Avarice: bonus koin berdasarkan status saat musuh mati.
    if had_frost and _noa_has_synergy("avarice", "frost"):
        _grant_core_coins(15)

    if had_bleed and _noa_has_synergy("avarice", "blood"):
        _grant_core_coins(18)

    if had_burn and _noa_has_synergy("avarice", "flame"):
        _grant_core_coins(16)

    # Blood + Vitality: pemulihan dua HP.
    if had_bleed:
        if _noa_has_synergy("blood", "vitality"):
            if Game != null and Game.player_stats != null:
                Game.player_stats.heal(2)
                if Game.effect_manager != null and Game.effect_manager.has_method("spawn_heal_effect"):
                    Game.effect_manager.spawn_heal_effect()
        else:
            # Mempertahankan efek penyembuhan Bleed lama.
            _try_core_vitality_heal(3000)

    # Flame + Vitality: satu HP dengan cooldown 3,5 detik.
    if had_burn and _noa_has_synergy("flame", "vitality"):
        _try_core_vitality_heal(3500)

    # Chrono + Flame: ledakan ketika musuh terbakar mati.
    if had_burn and _noa_has_synergy("chrono", "flame"):
        var explosion_damage: int = maxi(1, burn_damage * 5)
        _noa_apply_area_damage(
            death_position,
            110.0,
            explosion_damage,
            target
        )

    # Blood + Flame: penyebaran kedua efek dalam radius 120 px.
    if _noa_has_synergy("blood", "flame") and (had_bleed or had_burn):
        _noa_spread_blood_flame(
            target,
            maxi(1, bleed_damage),
            maxi(1, burn_damage)
        )

func _noa_slow_enemy(e: Node2D, factor: float, dur: float) -> void:
    if not is_instance_valid(e) or dur <= 0.0:
        return

    _noa_mark_status(e, "frost", dur)
    _apply_timed_enemy_speed_modifier(e, "noa_frost", factor, dur)

func _apply_timed_enemy_speed_modifier(target: Node2D, effect_id: String, multiplier: float, duration: float) -> void:
    if not is_instance_valid(target) or not ("move_speed" in target) or duration <= 0.0:
        return

    var current_speed: Variant = target.get("move_speed")
    if typeof(current_speed) != TYPE_FLOAT and typeof(current_speed) != TYPE_INT:
        return

    if not target.has_meta("_status_speed_base"):
        target.set_meta("_status_speed_base", float(current_speed))

    var modifiers: Dictionary = {}
    var raw_modifiers: Variant = target.get_meta("_status_speed_modifiers", {})
    if raw_modifiers is Dictionary:
        modifiers = raw_modifiers.duplicate(true)

    var serial: int = int(target.get_meta("_status_speed_serial", 0)) + 1
    target.set_meta("_status_speed_serial", serial)

    modifiers[effect_id] = {
        "multiplier": maxf(0.0, multiplier),
        "expires_at": Time.get_ticks_msec() + maxi(1, int(round(duration * 1000.0))),
        "serial": serial
    }
    target.set_meta("_status_speed_modifiers", modifiers)

    _recalculate_enemy_move_speed(target)

    var timer := get_tree().create_timer(duration, false)
    timer.timeout.connect(func() -> void:
        if not is_instance_valid(target):
            return
        var live_modifiers: Variant = target.get_meta("_status_speed_modifiers", {})
        if not (live_modifiers is Dictionary):
            return
        var live_entry: Variant = live_modifiers.get(effect_id, {})
        if not (live_entry is Dictionary):
            return
        if int(live_entry.get("serial", -1)) != serial:
            return
        live_modifiers.erase(effect_id)
        target.set_meta("_status_speed_modifiers", live_modifiers)
        _recalculate_enemy_move_speed(target)
    )


func _recalculate_enemy_move_speed(target: Node2D) -> void:
    if not is_instance_valid(target) or not target.has_meta("_status_speed_base"):
        return
    if not ("move_speed" in target):
        target.remove_meta("_status_speed_base")
        target.remove_meta("_status_speed_modifiers")
        return

    var base_speed: float = float(target.get_meta("_status_speed_base", 0.0))
    var modifiers: Dictionary = {}
    var raw_modifiers: Variant = target.get_meta("_status_speed_modifiers", {})
    if raw_modifiers is Dictionary:
        modifiers = raw_modifiers.duplicate(true)

    var now_ms: int = Time.get_ticks_msec()
    var combined_multiplier: float = 1.0

    for key in modifiers.keys():
        var entry: Variant = modifiers.get(key, {})
        if not (entry is Dictionary) or int(entry.get("expires_at", 0)) <= now_ms:
            modifiers.erase(key)
            continue
        combined_multiplier *= maxf(0.0, float(entry.get("multiplier", 1.0)))

    var effective_speed: float = base_speed * combined_multiplier
    target.set("move_speed", effective_speed)

    if modifiers.is_empty():
        target.remove_meta("_status_speed_base")
        target.remove_meta("_status_speed_modifiers")
        return

    target.set_meta("_status_speed_modifiers", modifiers)

    if "velocity" in target:
        var velocity_value: Variant = target.get("velocity")
        if velocity_value is Vector2:
            target.set("velocity", velocity_value.limit_length(maxf(0.0, effective_speed)))

func _noa_dot(
    e: Node2D,
    tick_dmg: int,
    ticks: int,
    interval: float,
    flag: String,
    _heal_on_kill: bool
) -> void:
    if not is_instance_valid(e) or not _noa_alive(e):
        return
    if ticks <= 0 or interval <= 0.0:
        return

    var status_tag: String = ""
    match flag:
        "_noa_bleed":
            status_tag = "blood"
        "_noa_burn":
            status_tag = "flame"

    var status_duration: float = float(ticks) * interval + 0.35
    var loop_until_key: String = flag + "_loop_until"
    var new_expiry: int = Time.get_ticks_msec() + int(round(status_duration * 1000.0))

    if status_tag != "":
        _noa_mark_status(e, status_tag, status_duration, tick_dmg)

    if bool(e.get_meta(flag, false)):
        e.set_meta(loop_until_key, new_expiry)
        return

    e.set_meta(flag, true)
    e.set_meta(loop_until_key, new_expiry)

    while is_instance_valid(e) and _noa_alive(e):
        if int(e.get_meta(loop_until_key, 0)) <= Time.get_ticks_msec():
            break

        await get_tree().create_timer(interval).timeout

        if not is_instance_valid(e) or not _noa_alive(e):
            break

        if int(e.get_meta(loop_until_key, 0)) <= Time.get_ticks_msec():
            break

        var current_tick_damage: int = tick_dmg
        if status_tag != "":
            current_tick_damage = int(
                e.get_meta("_noa_%s_tick_damage" % status_tag, tick_dmg)
            )

        _noa_direct_damage(e, maxi(1, current_tick_damage))

        # Blood + Chrono: setiap tick Bleed memberi 3 energi seluruh skill.
        if flag == "_noa_bleed" and _noa_has_synergy("blood", "chrono"):
            if Game != null and Game.player_skill != null:
                var ps = Game.player_skill
                ps.blessing_of_the_angel_current_energy += 3
                ps.matter_creation_current_energy += 3
                ps.law_of_time_current_energy += 3
                ps.power_of_maou_current_energy += 3
                ps.skill_energy_update.emit()

    if is_instance_valid(e):
        e.set_meta(flag, false)
        e.remove_meta(loop_until_key)

func _noa_draw_thunder_bolt(from_enemy: Node2D, to_enemy: Node2D) -> void:
    if not is_instance_valid(from_enemy) or not is_instance_valid(to_enemy):
        return
    if _active_core_fx_count >= 8:
        return

    _active_core_fx_count += 1

    var bolt := Line2D.new()
    bolt.z_index = 24
    bolt.width = 3.0
    bolt.default_color = Color(1.0, 0.95, 0.35, 0.95)
    bolt.points = PackedVector2Array([
        from_enemy.global_position,
        to_enemy.global_position
    ])

    var host: Node = get_parent() if get_parent() != null else self
    host.add_child(bolt)

    var tw := create_tween()
    tw.tween_property(bolt, "modulate:a", 0.0, 0.18)
    tw.tween_callback(func() -> void:
        _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
        if is_instance_valid(bolt):
            bolt.queue_free()
    )

func _noa_activate_thunder_vitality_speed() -> void:
    if not _noa_has_synergy("thunder", "vitality"):
        return

    var now_ms: int = Time.get_ticks_msec()
    var old_expiry: int = int(get_meta("_noa_thunder_vitality_speed_until", 0))
    var new_expiry: int = now_ms + 1500

    set_meta(
        "_noa_thunder_vitality_speed_until",
        maxi(old_expiry, new_expiry)
    )

    _noa_reduce_core_vitality_cooldown(500)


func _noa_get_movement_speed_multiplier() -> float:
    if not _noa_has_synergy("thunder", "vitality"):
        return 1.0

    var expiry: int = int(get_meta("_noa_thunder_vitality_speed_until", 0))
    if expiry > Time.get_ticks_msec():
        return 1.20

    return 1.0

func _noa_thunder_chain(src: Node2D, dmg_amount: int) -> void:
    if not _noa_alive(src):
        return

    var has_chrono_thunder: bool = _noa_has_synergy("chrono", "thunder")
    var has_might_thunder: bool = _noa_has_synergy("might", "thunder")
    var has_avarice_thunder: bool = _noa_has_synergy("avarice", "thunder")
    var has_frost_thunder: bool = _noa_has_synergy("frost", "thunder")
    var has_blood_thunder: bool = _noa_has_synergy("blood", "thunder")
    var has_flame_thunder: bool = _noa_has_synergy("flame", "thunder")
    var has_vitality_thunder: bool = _noa_has_synergy("thunder", "vitality")

    var max_jumps: int = 2 if has_chrono_thunder else 1
    var chain_range: float = 220.0 if (has_chrono_thunder or has_might_thunder) else 170.0

    var damage_ratio: float = 0.40
    if has_chrono_thunder:
        damage_ratio = 0.50
    if has_might_thunder:
        damage_ratio = 0.65

    var current: Node2D = src
    var visited: Array[Node2D] = [src]

    for _jump_index in range(max_jumps):
        if not is_instance_valid(current):
            break

        var best: Node2D = null
        var best_distance: float = chain_range

        for node in get_tree().get_nodes_in_group("enemies"):
            if not _noa_alive(node) or not (node is Node2D):
                continue

            var candidate := node as Node2D
            if visited.has(candidate) or not candidate.is_visible_in_tree():
                continue

            var distance: float = current.global_position.distance_to(candidate.global_position)
            if distance < best_distance:
                best_distance = distance
                best = candidate

        if best == null:
            break

        visited.append(best)

        var was_frosted: bool = _noa_has_status(best, "frost")

        if has_frost_thunder and was_frosted:
            var burst_damage: int = maxi(
                1,
                int(round(float(dmg_amount) * 0.55))
            )
            _noa_apply_area_damage(best.global_position, 95.0, burst_damage, best)

        if has_blood_thunder:
            var bleed_damage: int = maxi(
                1,
                int(round(float(dmg_amount) * 0.12))
            )
            _noa_dot(best, bleed_damage, 4, 0.6, "_noa_bleed", false)

            var blood_hits: int = int(get_meta("_noa_blood_thunder_hits", 0)) + 1
            if blood_hits >= 4:
                blood_hits -= 4

                if Game != null and Game.player_stats != null:
                    Game.player_stats.heal(1)
                    if Game.effect_manager != null and Game.effect_manager.has_method("spawn_heal_effect"):
                        Game.effect_manager.spawn_heal_effect()

            set_meta("_noa_blood_thunder_hits", blood_hits)

        if has_flame_thunder:
            var burn_damage: int = maxi(
                1,
                int(round(float(dmg_amount) * 0.10 * 1.25))
            )
            _noa_dot(best, burn_damage, 4, 0.7, "_noa_burn", false)

        var jump_damage: int = maxi(
            1,
            int(round(float(dmg_amount) * damage_ratio))
        )

        if has_flame_thunder:
            jump_damage = maxi(
                1,
                int(round(float(jump_damage) * 1.25))
            )

        _noa_direct_damage(best, jump_damage)
        _noa_draw_thunder_bolt(current, best)

        if has_avarice_thunder:
            _grant_core_coins(6)

        # Thunder + Vitality: boost kecepatan Player dan kurangi CD heal.
        if has_vitality_thunder:
            _noa_activate_thunder_vitality_speed()

        current = best

func _apply_noa_tag_effects(target: Node2D, dmg_amount: int) -> void:
    if not _noa_alive(target):
        return

    var was_frosted: bool = _noa_has_status(target, "frost")
    var was_bleeding: bool = _noa_has_status(target, "blood")
    var was_burning: bool = _noa_has_status(target, "flame")

    var has_frost: bool = _noa_core_has_tag("frost")
    var has_blood: bool = _noa_core_has_tag("blood")
    var has_flame: bool = _noa_core_has_tag("flame")

    # Flame + Frost: ledakan uap saat elemen berlawanan bertemu.
    var thermal_trigger: bool = (
        _noa_has_synergy("flame", "frost")
        and (
            (has_flame and was_frosted)
            or (has_frost and was_burning)
        )
    )

    if thermal_trigger:
        var steam_damage: int = maxi(
            1,
            int(round(float(dmg_amount) * 0.45))
        )
        # Radius 95 px dipakai sebagai nilai area ledakan.
        _noa_apply_area_damage(
            target.global_position,
            95.0,
            steam_damage
        )
        if not _noa_alive(target):
            return

    if has_frost:
        if was_frosted:
            if _noa_has_synergy("frost", "might"):
                _noa_direct_damage(
                    target,
                    maxi(1, int(round(float(dmg_amount) * 0.28))),
                    Damage.DamageType.EXPLOSION,
                    80.0
                )
            elif not _noa_has_synergy("chrono", "frost"):
                _noa_direct_damage(
                    target,
                    maxi(1, int(round(float(dmg_amount) * 0.15)))
                )

            if _noa_has_synergy("frost", "vitality"):
                _noa_reduce_core_vitality_cooldown(600)

            if not _noa_alive(target):
                return

        var frost_factor: float = (
            0.35 if _noa_has_synergy("frost", "vitality") else 0.5
        )
        var frost_duration: float = (
            2.6 if _noa_has_synergy("chrono", "frost") else 1.6
        )
        _noa_slow_enemy(target, frost_factor, frost_duration)

    if has_blood:
        if was_bleeding and _noa_has_synergy("blood", "might"):
            _noa_direct_damage(
                target,
                maxi(1, int(round(float(dmg_amount) * 0.15)))
            )
            if not _noa_alive(target):
                return

        var bleed_ratio: float = (
            0.20 if _noa_has_synergy("blood", "might") else 0.12
        )
        var bleed_ticks: int = (
            5 if _noa_has_synergy("blood", "chrono") else 4
        )
        var bleed_interval: float = (
            0.4 if _noa_has_synergy("blood", "chrono") else 0.6
        )

        _noa_dot(
            target,
            maxi(1, int(round(float(dmg_amount) * bleed_ratio))),
            bleed_ticks,
            bleed_interval,
            "_noa_bleed",
            true
        )

    if not _noa_alive(target):
        return

    if has_flame:
        if was_burning and _noa_has_synergy("flame", "might"):
            _noa_direct_damage(
                target,
                maxi(1, int(round(float(dmg_amount) * 0.15)))
            )
            if not _noa_alive(target):
                return

        var burn_ratio: float = (
            0.18 if _noa_has_synergy("flame", "might") else 0.10
        )
        var burn_ticks: int = (
            5 if _noa_has_synergy("chrono", "flame") else 4
        )
        var burn_interval: float = (
            0.45 if _noa_has_synergy("chrono", "flame") else 0.7
        )

        _noa_dot(
            target,
            maxi(1, int(round(float(dmg_amount) * burn_ratio))),
            burn_ticks,
            burn_interval,
            "_noa_burn",
            false
        )

    if not _noa_alive(target):
        return

    if _noa_core_has_tag("thunder"):
        _noa_thunder_chain(target, dmg_amount)

func _apply_blessing_core_mult(base_dmg: int) -> int:
    var out_dmg: float = float(base_dmg)

    if _has_noa_blessing("might"):
        out_dmg *= 1.20

    if _has_noa_blessing("chrono"):
        out_dmg *= 1.06

        if _noa_has_synergy("avarice", "chrono"):
            out_dmg *= 1.15

    if _has_noa_blessing("avarice") and Game != null and Game.inventory_data != null and "money" in Game.inventory_data:
        var per_100: float = NOA_AVARICE_DMG_PER_100_COINS
        var damage_cap: float = NOA_AVARICE_DMG_CAP

        if _noa_has_synergy("avarice", "might"):
            per_100 = 0.02
            damage_cap = 0.40

        var coin_bonus: float = minf(
            damage_cap,
            float(int(Game.inventory_data.money) / 100) * per_100
        )
        out_dmg *= 1.0 + coin_bonus

    if _noa_has_synergy("might", "vitality") and Game != null and Game.player_stats != null:
        if Game.player_stats.health * 2 > Game.player_stats.effective_max_health:
            out_dmg *= 1.15

    return maxi(1, int(round(out_dmg)))

func _get_active_core_module_id() -> String :
    if Game != null:
        var eq: String = str(Game.equipped_core_module)
        if eq != "":
            core_module_slot = eq
            return eq
        if Game.unlocked_core_modules.is_empty() and core_module_slot != "":
            return core_module_slot
        return ""
    if core_module_slot != "":
        return core_module_slot
    return ""

func _find_nearest_core_target(max_range: float) -> Node2D :
    var best_target: Node2D = null
    var best_dist: float = max_range
    for node in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(node) or not (node is Node2D):
            continue
        var n2d := node as Node2D
        if not n2d.is_visible_in_tree():
            continue
        var st = n2d.get("stats")
        if st != null and "health" in st and st.health <= 0:
            continue
        var d: float = global_position.distance_to(n2d.global_position)
        if d < best_dist:
            best_dist = d
            best_target = n2d
    return best_target

func _apply_core_damage(target_enemy: Node2D, base_amount: int, dmg_type: int, knockback: float = 60.0) -> void:
    if not is_instance_valid(target_enemy):
        return

    var impact_position: Vector2 = target_enemy.global_position

    target_enemy.set_meta("_noa_core_hit_until", Time.get_ticks_msec() + 4000)
    _noa_track_enemy_death(target_enemy)


    var final_dmg: int = _apply_blessing_core_mult(base_amount)



    # Chrono + Might: setiap 5 hit Core memicu ledakan area.
    var trigger_time_explosion: bool = false
    if _noa_has_synergy("chrono", "might"):
        var hit_count: int = int(get_meta("_noa_chrono_might_hits", 0)) + 1
        if hit_count >= 5:
            hit_count = 0
            trigger_time_explosion = true
        set_meta("_noa_chrono_might_hits", hit_count)

    _apply_noa_tag_effects(target_enemy, final_dmg)

    var dmg := Damage.new()
    dmg.amount = final_dmg
    dmg.origin = Damage.Origin.CORE
    dmg.damage_type = dmg_type
    dmg.source = self
    dmg.direction = (target_enemy.global_position - global_position).normalized()
    dmg.damage_position = target_enemy.global_position
    dmg.knockback = knockback

    if _has_noa_blessing("chrono") and Game != null and Game.player_skill != null:
        Game.player_skill.matter_creation_current_energy += 18
        Game.player_skill.law_of_time_current_energy += 18
        Game.player_skill.power_of_maou_current_energy += 18
        Game.player_skill.skill_energy_update.emit()

    if _has_noa_blessing("vitality") and Game != null and Game.player_stats != null:
        var can_count_hits: bool = (
            not Game.player_stats.is_full_heal()
            or _noa_has_synergy("avarice", "vitality")
        )

        if can_count_hits:
            var required_hits: int = NOA_VITALITY_HITS_PER_HEAL

            if _noa_has_synergy("blood", "vitality"):
                required_hits = maxi(1, required_hits - 2)
            elif _noa_has_synergy("might", "vitality"):
                if Game.player_stats.health * 2 <= Game.player_stats.effective_max_health:
                    required_hits = maxi(1, required_hits - 2)

            var vit_hits: int = int(get_meta("_noa_vit_hits", 0)) + 1

            if vit_hits >= required_hits:
                if _try_core_vitality_heal(NOA_VITALITY_HEAL_COOLDOWN_MS):
                    vit_hits = 0
                else:
                    vit_hits = required_hits

            set_meta("_noa_vit_hits", vit_hits)

    var hurtbox := target_enemy.get_node_or_null("Hurtbox")
    if hurtbox != null and hurtbox.has_signal("hurt"):
        hurtbox.hurt.emit(dmg)
    else:
        var est = target_enemy.get("stats")
        if est != null and est.has_method("take_damage"):
            est.take_damage(dmg)

    if trigger_time_explosion:
        var explosion_damage: int = maxi(
            1,
            int(round(float(final_dmg) * 0.35))
        )
        # Radius 100 px dipakai sebagai nilai area ledakan waktu.
        _noa_apply_area_damage(
            impact_position,
            100.0,
            explosion_damage,
            target_enemy
        )

func _spawn_mini_crimson_slash(center_pos: Vector2, slash_dmg: int) -> void:
    if _active_core_fx_count < 8:
        _active_core_fx_count += 1
        var arc := Line2D.new()
        arc.global_position = center_pos
        arc.z_index = 24
        arc.width = 5.0
        arc.default_color = Color(1.0, 0.16, 0.38, 0.95)
        var pts := PackedVector2Array()
        for i in range(13):
            var a: float = -1.2 + (2.4 * float(i) / 12.0)
            pts.append(Vector2(cos(a), sin(a)) * 58.0)
        arc.points = pts
        if get_parent() != null:
            get_parent().add_child(arc)
        else:
            add_child(arc)
        var tw := create_tween()
        tw.tween_property(arc, "rotation", 1.8, 0.20)
        tw.parallel().tween_property(arc, "modulate:a", 0.0, 0.22)
        tw.tween_callback(func() -> void:
            _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
            if is_instance_valid(arc):
                arc.queue_free()
        )
    for node in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(node) or not (node is Node2D):
            continue
        var e2d := node as Node2D
        if not e2d.is_visible_in_tree():
            continue
        var est = e2d.get("stats")
        if est != null and est.health <= 0:
            continue
        if e2d.global_position.distance_to(center_pos) <= 68.0:
            _apply_core_damage(e2d, slash_dmg, Damage.DamageType.MELEE, 95.0)

func _spawn_red_valkyrie_chain(center: Vector2, angle: float, delay: float = 0.0) -> void:
    if _active_core_fx_count >= 8 or not is_inside_tree():
        return

    var chain_texture := load("res://characters/7th/valkyrie7th skill4 chain/chain.png") as Texture2D
    if chain_texture == null:
        return

    _active_core_fx_count += 1

    var host: Node = get_parent() if get_parent() != null else self
    var chain := Sprite2D.new()
    chain.texture = chain_texture
    chain.centered = true
    chain.z_index = 26
    chain.modulate = Color(1.0, 0.22, 0.28, 0.96)
    host.add_child(chain)

    var spawn_offset: Vector2 = Vector2.RIGHT.rotated(angle) * 4000.0
    chain.global_position = center + spawn_offset
    chain.rotation = (-spawn_offset).angle()

    var move_chain: Callable = func(t: float) -> void:
        if not is_instance_valid(chain):
            return
        var eased: float = 1.0 - pow(1.0 - t, 3.0)
        chain.global_position = center + spawn_offset.lerp(Vector2.ZERO, eased)

    var tw := chain.create_tween()
    if delay > 0.0:
        tw.tween_interval(delay)

    tw.tween_method(move_chain, 0.0, 1.0, 0.60)
    tw.tween_interval(0.08)
    tw.tween_property(chain, "modulate:a", 0.0, 0.20)
    tw.tween_callback(func() -> void:
        _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
        if is_instance_valid(chain):
            chain.queue_free()
    )


func _fire_red_chain_core(target_enemy: Node2D) -> void:
    if not is_instance_valid(target_enemy):
        return
    var rc_lv: int = maxi(1, int(Game.inventory_data.items.get("red_chain", 1)))
    if _has_noa_blessing("might"):
        rc_lv += 1
    var wave_bonus: int = int(Game.endless_wave) * 5 if Game.is_endless_mode else 0
    var total_dmg: int = 100 + (rc_lv - 1) * 20 + wave_bonus

    var shots: int = int(get_meta("_rc_shot_count", 0)) + 1
    var barrage: bool = shots >= 4
    set_meta("_rc_shot_count", 0 if barrage else shots)

    var targets: Array[Node2D] = [target_enemy]
    var extra: Array = []
    for node in get_tree().get_nodes_in_group("enemies"):
        if node == target_enemy or not _nc_is_alive_enemy(node):
            continue
        var dd: float = (node as Node2D).global_position.distance_to(target_enemy.global_position)
        if dd <= 220.0:
            extra.append([dd, node])
    extra.sort_custom(func(x, y): return x[0] < y[0])
    for i in range(mini(2, extra.size())):
        targets.append(extra[i][1])

    var main_pos: Vector2 = target_enemy.global_position
    for idx in range(targets.size()):
        var tgt: Node2D = targets[idx]
        _spawn_red_valkyrie_chain(
            tgt.global_position,
            randf_range(0.0, TAU),
            float(idx) * 0.035
        )
        var dmg_i: int = total_dmg if idx == 0 else int(round(float(total_dmg) * 0.70))
        _apply_core_damage(tgt, dmg_i, Damage.DamageType.PROJECTILE, 70.0)
        _rc_bind(tgt)

    if _has_noa_blessing("vitality"):
        var rc_hits: int = int(get_meta("_rc_vit_hits", 0)) + 1
        if rc_hits >= 4:
            set_meta("_rc_vit_hits", 0)
            _try_core_vitality_heal(8000)
        else:
            set_meta("_rc_vit_hits", rc_hits)

    if _has_noa_blessing("avarice") and is_instance_valid(target_enemy):
        var st_after = target_enemy.get("stats")
        if st_after != null and "health" in st_after and st_after.health <= 0:
            _grant_core_coins(15)

    if _has_core_synergy("red_chain", "crimson_eclipse"):
        _spawn_mini_crimson_slash(main_pos, 35 + rc_lv * 6)

    if _has_core_synergy("red_chain", "tempest_arc"):
        var syn_dmg: int = int(round(float(total_dmg) * 0.75))
        var bounced: Array[Node2D] = [target_enemy]
        var origin_p: Vector2 = main_pos
        for _b in range(2):
            var nxt: Node2D = null
            var best_d: float = 150.0
            for node in get_tree().get_nodes_in_group("enemies"):
                if not _nc_is_alive_enemy(node) or bounced.has(node as Node2D):
                    continue
                var d2: float = origin_p.distance_to((node as Node2D).global_position)
                if d2 < best_d:
                    best_d = d2
                    nxt = node as Node2D
            if nxt != null:
                bounced.append(nxt)
                _apply_core_damage(nxt, syn_dmg, Damage.DamageType.PROJECTILE, 55.0)
                origin_p = nxt.global_position

    if barrage:
        _rc_chain_barrage(main_pos, total_dmg)


func _rc_chain_barrage(center: Vector2, base_dmg: int) -> void:
    var radius: float = 120.0
    var dmg: int = int(round(float(base_dmg) * 1.20))
    var host: Node = get_parent() if get_parent() != null else self
    var fx_root := Node2D.new()
    fx_root.z_index = 25
    host.add_child(fx_root)
    var base_ang: float = randf() * TAU
    for i in range(6):
        var ang: float = base_ang + (float(i) / 6.0) * TAU
        _spawn_red_valkyrie_chain(center, ang, 0.03 * float(i))
    var ring := Line2D.new()
    ring.width = 4.0
    ring.closed = true
    ring.default_color = Color(1.0, 0.18, 0.22, 0.85)
    ring.points = _nc_circle(radius, 24)
    ring.position = center
    fx_root.add_child(ring)
    var tw := create_tween()
    tw.tween_interval(0.76)
    tw.tween_callback(_rc_barrage_hit.bind(center, dmg, radius))
    tw.tween_property(fx_root, "modulate:a", 0.0, 0.25)
    tw.tween_callback(func() -> void:
        if is_instance_valid(fx_root):
            fx_root.queue_free()
    )


func _rc_barrage_hit(center: Vector2, dmg: int, radius: float) -> void:
    var hits: int = 0
    for node in get_tree().get_nodes_in_group("enemies"):
        if not _nc_is_alive_enemy(node):
            continue
        var e2d := node as Node2D
        if e2d.global_position.distance_to(center) <= radius:
            _apply_core_damage(e2d, dmg, Damage.DamageType.EXPLOSION, 140.0)
            _rc_bind(e2d)
            hits += 1
    if hits > 0 and _has_noa_blessing("avarice"):
        _grant_core_coins(hits * 5)


func _rc_bind(e2d: Node2D) -> void:
    if not is_instance_valid(e2d) or e2d.has_meta("_rc_bound"):
        return

    if "velocity" in e2d:
        var velocity_value: Variant = e2d.get("velocity")
        if velocity_value is Vector2:
            e2d.set("velocity", velocity_value * 0.3)

    if not ("move_speed" in e2d):
        return

    e2d.set_meta("_rc_bound", true)
    _apply_timed_enemy_speed_modifier(e2d, "rc_bind", 0.4, 1.0)

    var timer := get_tree().create_timer(1.0, false)
    timer.timeout.connect(func() -> void:
        if is_instance_valid(e2d):
            e2d.remove_meta("_rc_bound")
    )

func _fire_golem_stone_core(target_enemy: Node2D) -> void :
    var proj_path := "res://enemies/boss_4_skill.tscn"
    if _cached_golem_stone_scene == null and ResourceLoader.exists(proj_path):
        _cached_golem_stone_scene = load(proj_path) as PackedScene
    var packed := _cached_golem_stone_scene
    if packed != null:
        var proj := packed.instantiate()
        proj.global_position = global_position
        if "skill_mode" in proj:
            proj.skill_mode = 1
        var proj_container := get_tree().current_scene.get_node_or_null("Projectiles") if get_tree().current_scene != null else null
        if proj_container != null:
            proj_container.add_child(proj)
        elif get_parent() != null:
            get_parent().add_child(proj)
    var wave_bonus: int = int(Game.endless_wave) * 5 if Game.is_endless_mode else 0
    _apply_core_damage(target_enemy, 45 + wave_bonus, Damage.DamageType.EXPLOSION, 110.0)

func _fire_tempest_arc_core(target_enemy: Node2D) -> void :
    var ta_lv: int = maxi(1, int(Game.inventory_data.items.get("tempest_arc", 1)))
    if _has_noa_blessing("might"):
        ta_lv += 1
    var syn_superconduct: bool = _has_core_synergy("tempest_arc", "frost_monolith")
    var syn_arcane_mint: bool = _has_core_synergy("tempest_arc", "gilded_surge")
    var mult: float = 1.30 if syn_superconduct else 1.0
    var main_dmg: int = int(round(float(68 + (ta_lv - 1) * 14 + (int(Game.endless_wave) * 5 if Game.is_endless_mode else 0)) * mult))
    var bounce_dmg: int = int(round(float(48 + (ta_lv - 1) * 10 + (int(Game.endless_wave) * 4 if Game.is_endless_mode else 0)) * mult))
    var max_bounces: int = 4 if _has_noa_blessing("chrono") else 3
    var bounce_range: float = 155.0

    var hit_targets: Array[Node2D] = []
    if is_instance_valid(target_enemy):
        hit_targets.append(target_enemy)

    var curr_origin: Vector2 = target_enemy.global_position if is_instance_valid(target_enemy) else global_position
    for _b in range(max_bounces):
        var next_enemy: Node2D = null
        var best_d: float = bounce_range
        for node in get_tree().get_nodes_in_group("enemies"):
            if not is_instance_valid(node) or not (node is Node2D):
                continue
            var e2d := node as Node2D
            if hit_targets.has(e2d) or not e2d.is_visible_in_tree():
                continue
            var est = e2d.get("stats")
            if est != null and est.health <= 0:
                continue
            var d: float = curr_origin.distance_to(e2d.global_position)
            if d < best_d:
                best_d = d
                next_enemy = e2d
        if next_enemy == null:
            break
        hit_targets.append(next_enemy)
        curr_origin = next_enemy.global_position

    if _active_core_fx_count < 8 and not hit_targets.is_empty():
        _active_core_fx_count += 1
        var fx_root := Node2D.new()
        fx_root.z_index = 25
        if get_parent() != null:
            get_parent().add_child(fx_root)
        else:
            add_child(fx_root)

        var prev_pt: Vector2 = global_position + Vector2(0.0, -14.0)
        for idx_h in range(hit_targets.size()):
            var tgt := hit_targets[idx_h]
            if not is_instance_valid(tgt):
                continue
            var end_pt: Vector2 = tgt.global_position + Vector2(0.0, -10.0)
            var mid1: Vector2 = prev_pt.lerp(end_pt, 0.33) + (end_pt - prev_pt).orthogonal().normalized() * randf_range(-18.0, 18.0)
            var mid2: Vector2 = prev_pt.lerp(end_pt, 0.67) + (end_pt - prev_pt).orthogonal().normalized() * randf_range(-18.0, 18.0)

            var aura_bolt := Line2D.new()
            aura_bolt.width = 8.0 if idx_h == 0 else 6.0
            aura_bolt.default_color = Color(0.10, 0.72, 1.0, 0.65)
            aura_bolt.points = PackedVector2Array([prev_pt, mid1, mid2, end_pt])
            fx_root.add_child(aura_bolt)

            var bolt := Line2D.new()
            bolt.width = 4.2 if idx_h == 0 else 3.2
            bolt.default_color = Color(0.35, 0.95, 1.0, 1.0)
            bolt.points = PackedVector2Array([prev_pt, mid1, mid2, end_pt])
            fx_root.add_child(bolt)

            var core_bolt := Line2D.new()
            core_bolt.width = 2.0
            core_bolt.default_color = Color(0.96, 1.0, 1.0, 1.0)
            core_bolt.points = bolt.points
            fx_root.add_child(core_bolt)

            var spark := Polygon2D.new()
            var sp_pts := PackedVector2Array()
            for s_i in range(8):
                var s_ang: float = (float(s_i) / 8.0) * TAU
                var s_rad: float = 12.0 if s_i % 2 == 0 else 5.0
                sp_pts.append(end_pt + Vector2(cos(s_ang), sin(s_ang)) * s_rad)
            spark.polygon = sp_pts
            spark.color = Color(0.55, 0.96, 1.0, 0.95)
            fx_root.add_child(spark)

            prev_pt = end_pt

        var tw := create_tween()
        tw.tween_interval(0.14)
        tw.tween_property(fx_root, "modulate:a", 0.0, 0.28)
        tw.tween_callback(func() -> void:
            _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
            if is_instance_valid(fx_root):
                fx_root.queue_free()
        )

    for idx_dmg in range(hit_targets.size()):
        var tgt_e := hit_targets[idx_dmg]
        if is_instance_valid(tgt_e):
            var dmg_val: int = main_dmg if idx_dmg == 0 else bounce_dmg
            _apply_core_damage(tgt_e, dmg_val, Damage.DamageType.PROJECTILE, 65.0)
            if syn_superconduct and "velocity" in tgt_e:
                tgt_e.velocity *= 0.25
            if syn_arcane_mint:
                _grant_core_coins(6)
            if _has_noa_blessing("avarice"):
                _grant_core_coins(5)

    if _has_noa_blessing("vitality") and not hit_targets.is_empty():
        if velocity.length() > 1.0:
            velocity *= 1.15

func _fire_abyssal_sovereign_core(target_enemy: Node2D) -> void :
    var center_pos: Vector2 = target_enemy.global_position if is_instance_valid(target_enemy) else global_position
    var ab_lv: int = maxi(1, int(Game.inventory_data.items.get("abyssal_sovereign", 1)))
    if _has_noa_blessing("chrono"):
        ab_lv += 1
    var syn_paradox: bool = _has_core_synergy("abyssal_sovereign", "law_of_time_order")
    var syn_void_harvest: bool = _has_core_synergy("abyssal_sovereign", "crimson_eclipse")
    var syn_midas: bool = _has_core_synergy("abyssal_sovereign", "gilded_surge")

    var base_rad: float = minf(120.0, 95.0 + float(ab_lv - 1) * 5.0)
    var void_radius: float = base_rad * (1.20 if syn_paradox else 1.0)
    var dmg_mult: float = 1.0 + (0.25 if syn_paradox else 0.0) + (0.30 if syn_void_harvest else 0.0)
    var void_dmg: int = int(round(float(105 + (ab_lv - 1) * 22 + (int(Game.endless_wave) * 7 if Game.is_endless_mode else 0)) * dmg_mult))
    var pull_cap: float = 38.0 if _has_noa_blessing("might") else 28.0

    if _active_core_fx_count < 8:
        _active_core_fx_count += 1
        var fx_root := Node2D.new()
        fx_root.global_position = center_pos
        fx_root.z_index = 25
        if get_parent() != null:
            get_parent().add_child(fx_root)
        else:
            add_child(fx_root)

        var void_halo := Polygon2D.new()
        var halo_pts := PackedVector2Array()
        for i in range(24):
            var ang: float = (float(i) / 24.0) * TAU
            halo_pts.append(Vector2(cos(ang), sin(ang)) * (void_radius * 0.72))
        void_halo.polygon = halo_pts
        void_halo.color = Color(0.55, 0.12, 0.85, 0.34)
        fx_root.add_child(void_halo)

        var outer_eclipse := Line2D.new()
        outer_eclipse.width = 5.5
        outer_eclipse.closed = true
        outer_eclipse.default_color = Color(1.0, 0.28, 0.52, 1.0)
        var ring_pts := PackedVector2Array()
        for i in range(24):
            var ang: float = (float(i) / 24.0) * TAU
            ring_pts.append(Vector2(cos(ang), sin(ang)) * void_radius)
        outer_eclipse.points = ring_pts
        outer_eclipse.scale = Vector2(1.18, 1.18)
        fx_root.add_child(outer_eclipse)

        var eclipse_ring := Line2D.new()
        eclipse_ring.width = 4.0
        eclipse_ring.closed = true
        eclipse_ring.default_color = Color(1.0, 0.78, 0.25, 0.95)
        var mid_pts := PackedVector2Array()
        for i in range(20):
            var ang: float = (float(i) / 20.0) * TAU
            mid_pts.append(Vector2(cos(ang), sin(ang)) * 34.0)
        eclipse_ring.points = mid_pts
        fx_root.add_child(eclipse_ring)

        var void_core := Polygon2D.new()
        var core_pts := PackedVector2Array()
        for i in range(18):
            var ang: float = (float(i) / 18.0) * TAU
            core_pts.append(Vector2(cos(ang), sin(ang)) * 26.0)
        void_core.polygon = core_pts
        void_core.color = Color(0.18, 0.04, 0.32, 0.98)
        fx_root.add_child(void_core)

        var tw := create_tween()
        tw.tween_property(outer_eclipse, "scale", Vector2(0.32, 0.32), 0.22)
        tw.parallel().tween_property(void_core, "scale", Vector2(1.55, 1.55), 0.22)
        tw.tween_interval(0.08)
        tw.tween_property(fx_root, "modulate:a", 0.0, 0.18)
        tw.tween_callback(func() -> void:
            _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
            if is_instance_valid(fx_root):
                fx_root.queue_free()
        )

    var hit_count: int = 0
    for node in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(node) or not (node is Node2D):
            continue
        var e2d := node as Node2D
        if not e2d.is_visible_in_tree():
            continue
        var est = e2d.get("stats")
        if est != null and est.health <= 0:
            continue
        var dist_to_void: float = e2d.global_position.distance_to(center_pos)
        if dist_to_void <= void_radius:
            var pull_vec: Vector2 = center_pos - e2d.global_position
            if pull_vec.length() > 14.0:
                e2d.global_position += pull_vec.normalized() * minf(pull_cap, pull_vec.length() * 0.52)
            _apply_core_damage(e2d, void_dmg, Damage.DamageType.EXPLOSION, 55.0)
            hit_count += 1

    if hit_count > 0 and _has_noa_blessing("avarice"):
        _grant_core_coins(hit_count * 6)
    if hit_count >= 4 and _has_noa_blessing("vitality"):
        _try_core_vitality_heal(9000)
    if syn_void_harvest:
        _spawn_mini_crimson_slash(center_pos, 42 + ab_lv * 8)
    if syn_midas:
        _grant_core_coins(18)
        _spawn_radial_golden_bolts(center_pos, 6, 36 + ab_lv * 6)

func _fire_golem_core(target_enemy: Node2D) -> void :
    var center_pos: Vector2 = target_enemy.global_position if is_instance_valid(target_enemy) else global_position
    var gc_lv: int = maxi(1, int(Game.inventory_data.items.get("golem_core", 1)))
    if _has_noa_blessing("might"):
        gc_lv += 1
    var quake_radius: float = minf(125.0, 95.0 + float(gc_lv - 1) * 5.0)
    var dup_bonus: int = (gc_lv - 1) * 18
    var wave_bonus: int = int(Game.endless_wave) * 6 if Game.is_endless_mode else 0
    var base_quake_dmg: int = 84 + dup_bonus + wave_bonus
    var direct_pillar_dmg: int = int(round(float(base_quake_dmg) * 1.25))
    var kb_val: float = 320.0 if _has_core_synergy("golem_core", "vital_ward") else (300.0 if _has_noa_blessing("might") else 220.0)

    if _active_core_fx_count < 6:
        _active_core_fx_count += 1
        var fx_root := Node2D.new()
        fx_root.global_position = center_pos
        fx_root.z_index = 6
        if get_parent() != null:
            get_parent().add_child(fx_root)
        else:
            add_child(fx_root)

        var shock_ring := Line2D.new()
        shock_ring.width = 4.2
        shock_ring.default_color = Color(0.95, 0.58, 0.16, 0.92)
        var ring_pts := PackedVector2Array()
        for i in range(25):
            var ang: float = (float(i) / 24.0) * TAU
            ring_pts.append(Vector2(cos(ang), sin(ang)) * quake_radius)
        shock_ring.points = ring_pts
        shock_ring.scale = Vector2(0.25, 0.25)
        fx_root.add_child(shock_ring)

        for k in range(8):
            var crack := Line2D.new()
            crack.width = 2.6 if k % 2 == 0 else 1.8
            crack.default_color = Color(0.45, 0.36, 0.28, 0.90)
            var c_ang: float = (float(k) / 8.0) * TAU + 0.2
            var dir_v := Vector2(cos(c_ang), sin(c_ang))
            crack.points = PackedVector2Array([dir_v * 14.0, dir_v * (quake_radius * 0.92)])
            fx_root.add_child(crack)

        var pillar := Polygon2D.new()
        pillar.polygon = PackedVector2Array([
            Vector2(-15.0, -54.0),
            Vector2(15.0, -54.0),
            Vector2(19.0, 6.0),
            Vector2(0.0, 14.0),
            Vector2(-19.0, 6.0),
        ])
        pillar.color = Color(0.36, 0.32, 0.29, 0.96)
        pillar.position = Vector2(0.0, -90.0)
        fx_root.add_child(pillar)

        var rune_core := Polygon2D.new()
        rune_core.polygon = PackedVector2Array([
            Vector2(0.0, -34.0),
            Vector2(7.0, -22.0),
            Vector2(0.0, -10.0),
            Vector2(-7.0, -22.0),
        ])
        rune_core.color = Color(1.0, 0.68, 0.18, 0.98)
        pillar.add_child(rune_core)

        var tw := create_tween()
        tw.tween_property(pillar, "position:y", 0.0, 0.11)
        tw.parallel().tween_property(shock_ring, "scale", Vector2(1.0, 1.0), 0.24)
        tw.tween_property(fx_root, "modulate:a", 0.0, 0.24)
        tw.tween_callback(func() -> void:
            _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
            if is_instance_valid(fx_root):
                fx_root.queue_free()
        )

    var hit_cnt: int = 0
    if is_instance_valid(target_enemy):
        _apply_core_damage(target_enemy, direct_pillar_dmg, Damage.DamageType.EXPLOSION, kb_val)
        hit_cnt += 1

    var syn_glacial: bool = _has_core_synergy("golem_core", "frost_monolith")
    for node in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(node) or not (node is Node2D) or node == target_enemy:
            continue
        var e2d := node as Node2D
        if not e2d.is_visible_in_tree():
            continue
        var est = e2d.get("stats")
        if est != null and est.health <= 0:
            continue
        var d_center: float = e2d.global_position.distance_to(center_pos)
        if d_center <= quake_radius:
            var extra_glacial: int = 45 if (syn_glacial and e2d.has_meta("_frost_chilled")) else 0
            _apply_core_damage(e2d, base_quake_dmg + extra_glacial, Damage.DamageType.EXPLOSION, kb_val * 0.85)
            hit_cnt += 1
            if "velocity" in e2d:
                var push_dir: Vector2 = (e2d.global_position - center_pos).normalized()
                if push_dir == Vector2.ZERO:
                    push_dir = Vector2.RIGHT
                e2d.velocity = push_dir * 165.0

    if hit_cnt >= 3 and _has_noa_blessing("vitality"):
        _try_core_vitality_heal(9000)
    if _has_noa_blessing("avarice") and randf() < 0.35:
        _grant_core_coins(20)
    if _has_core_synergy("golem_core", "vital_ward"):
        _fire_vital_ward_core(target_enemy, center_pos)
    if _has_core_synergy("golem_core", "crimson_eclipse"):
        _spawn_mini_crimson_slash(center_pos, 48 + gc_lv * 8)

func _fire_law_of_time_order_core(target_enemy: Node2D) -> void :
    var center_pos: Vector2 = target_enemy.global_position if is_instance_valid(target_enemy) else global_position
    var lot_lv: int = maxi(1, int(Game.inventory_data.items.get("law_of_time_order", 1)))
    if _has_noa_blessing("chrono"):
        lot_lv += 1
    var has_might: bool = _has_noa_blessing("might")
    var has_vit: bool = _has_noa_blessing("vitality")
    var has_avarice: bool = _has_noa_blessing("avarice")
    var syn_stasis: bool = _has_core_synergy("law_of_time_order", "frost_monolith")
    var syn_paradox: bool = _has_core_synergy("abyssal_sovereign", "law_of_time_order")

    var base_rad: float = minf(155.0, 125.0 + float(lot_lv - 1) * 5.0)
    var area_radius: float = base_rad * (1.20 if has_might else 1.0) * (1.15 if syn_paradox else 1.0)
    var wave_bonus: int = int(Game.endless_wave) * 5 if Game.is_endless_mode else 0
    var seal_dmg: int = 110 + (lot_lv - 1) * 20 + wave_bonus
    var orb_dmg: int = 35 + (lot_lv - 1) * 7 + int(round(float(wave_bonus) * 0.5))
    var laser_dmg: int = 85 + (lot_lv - 1) * 16 + wave_bonus

    var casts: int = int(get_meta("_lot_cast_count", 0)) + 1
    var trigger_sweep: bool = casts >= 3
    set_meta("_lot_cast_count", 0 if trigger_sweep else casts)

    var host: Node = get_parent() if get_parent() != null else self
    if _active_core_fx_count < 8:
        _active_core_fx_count += 1
        var fx_root := Node2D.new()
        fx_root.global_position = center_pos
        fx_root.z_index = 22
        host.add_child(fx_root)

        var seal_fill := Polygon2D.new()
        seal_fill.polygon = _nc_circle(area_radius * 0.92, 24)
        seal_fill.color = Color(0.42, 0.14, 0.72, 0.24)
        fx_root.add_child(seal_fill)

        var outer_ring := Line2D.new()
        outer_ring.width = 4.2
        outer_ring.closed = true
        outer_ring.default_color = Color(0.78, 0.32, 1.0, 0.96)
        outer_ring.points = _nc_circle(area_radius, 28)
        fx_root.add_child(outer_ring)

        var inner_ring := Line2D.new()
        inner_ring.width = 2.5
        inner_ring.closed = true
        inner_ring.default_color = Color(1.0, 0.85, 0.30, 0.95)
        inner_ring.points = _nc_circle(area_radius * 0.54, 24)
        fx_root.add_child(inner_ring)

        # Jarum jam Evelyn di pusat segel waktu.
        var clock_hands := Node2D.new()
        clock_hands.z_index = 2
        fx_root.add_child(clock_hands)

        var hour_hand := Line2D.new()
        hour_hand.width = 3.4
        hour_hand.default_color = Color(1.0, 0.86, 0.36, 1.0)
        hour_hand.points = PackedVector2Array([
            Vector2(0.0, 4.0),
            Vector2(-area_radius * 0.025, -area_radius * 0.30)
        ])
        clock_hands.add_child(hour_hand)

        var minute_hand := Line2D.new()
        minute_hand.width = 2.5
        minute_hand.default_color = Color(0.92, 0.78, 1.0, 0.98)
        minute_hand.points = PackedVector2Array([
            Vector2.ZERO,
            Vector2(area_radius * 0.34, area_radius * 0.08)
        ])
        clock_hands.add_child(minute_hand)

        var clock_pin := Polygon2D.new()
        clock_pin.polygon = PackedVector2Array([
            Vector2(0.0, -7.0),
            Vector2(7.0, 0.0),
            Vector2(0.0, 7.0),
            Vector2(-7.0, 0.0)
        ])
        clock_pin.color = Color(1.0, 0.94, 0.58, 1.0)
        clock_hands.add_child(clock_pin)

        for h in range(12):
            var hang: float = (TAU / 12.0) * float(h)
            var tick := Line2D.new()
            tick.width = 2.8 if h % 3 == 0 else 1.5
            tick.default_color = Color(1.0, 0.90, 0.42, 0.96) if h % 3 == 0 else Color(0.86, 0.48, 1.0, 0.88)
            tick.points = PackedVector2Array([Vector2.ZERO, Vector2(cos(hang), sin(hang)) * (area_radius * 0.90)])
            fx_root.add_child(tick)

        var tw := create_tween()
        tw.tween_property(fx_root, "scale", Vector2(1.14, 1.14), 0.32)
        tw.parallel().tween_property(fx_root, "rotation", 0.52, 0.32)
        tw.parallel().tween_property(fx_root, "modulate:a", 0.0, 0.36)
        tw.tween_callback(func() -> void:
            _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
            if is_instance_valid(fx_root):
                fx_root.queue_free()
        )

    var hit_count: int = 0
    for node in get_tree().get_nodes_in_group("enemies"):
        if not _nc_is_alive_enemy(node):
            continue
        var en2d := node as Node2D
        if center_pos.distance_to(en2d.global_position) <= area_radius:
            var hf: Node = en2d.get_node_or_null("HitFlash")
            if hf != null and hf.has_method("flash"):
                hf.call("flash")
            _apply_core_damage(en2d, seal_dmg, Damage.DamageType.EXPLOSION, 110.0)
            _lot_apply_time_stasis(en2d, has_vit, syn_stasis)
            hit_count += 1

    if hit_count == 0 and is_instance_valid(target_enemy) and _nc_is_alive_enemy(target_enemy):
        _apply_core_damage(target_enemy, seal_dmg, Damage.DamageType.EXPLOSION, 110.0)
        _lot_apply_time_stasis(target_enemy, has_vit, syn_stasis)
        hit_count = 1

    if hit_count > 0 and has_avarice:
        _grant_core_coins(hit_count * 5)
    if hit_count >= 4 and has_vit:
        _try_core_vitality_heal(8500)

    _lot_spawn_clock_orbs(center_pos, orb_dmg, has_might, has_avarice)

    if trigger_sweep:
        _lot_clockwork_laser_sweep(center_pos, laser_dmg, has_might, has_avarice)


func _lot_apply_time_stasis(en2d: Node2D, full_stop: bool, syn_stasis: bool) -> void:
    if not is_instance_valid(en2d):
        return

    if syn_stasis:
        en2d.set_meta("_frost_chilled", true)

    var mult: float = 0.0 if full_stop else 0.25
    var dur: float = 1.0 if full_stop else 1.2

    if "velocity" in en2d:
        var velocity_value: Variant = en2d.get("velocity")
        if velocity_value is Vector2:
            en2d.set("velocity", velocity_value * mult)

    if en2d.has_meta("_lot_stasis_active") or not ("move_speed" in en2d):
        return

    en2d.set_meta("_lot_stasis_active", true)
    _apply_timed_enemy_speed_modifier(en2d, "lot_stasis", mult, dur)

    var timer := get_tree().create_timer(dur, false)
    timer.timeout.connect(func() -> void:
        if is_instance_valid(en2d):
            en2d.remove_meta("_lot_stasis_active")
    )

func _lot_spawn_clock_orbs(center: Vector2, orb_dmg: int, has_might: bool, has_avarice: bool) -> void:
    var host: Node = get_parent() if get_parent() != null else self
    var reach: float = 340.0 if has_might else 290.0
    var hit_rad: float = 34.0 if has_might else 26.0
    var hit_ids: Array[int] = []
    for i in range(12):
        var ang: float = (PI * float(i)) / 6.0
        var dir: Vector2 = Vector2(cos(ang), sin(ang))
        var start_p: Vector2 = center + dir * 24.0
        var end_p: Vector2 = center + dir * reach
        var orb := Node2D.new()
        orb.z_index = 24
        orb.global_position = start_p
        host.add_child(orb)

        var halo := Polygon2D.new()
        halo.polygon = _nc_circle(9.5 if has_might else 7.5, 10)
        halo.color = Color(0.76, 0.30, 1.0, 0.55)
        orb.add_child(halo)

        var core := Polygon2D.new()
        core.polygon = _nc_circle(5.0 if has_might else 4.0, 8)
        core.color = Color(1.0, 0.90, 0.42, 1.0)
        orb.add_child(core)

        var step_cb: Callable = func(t: float) -> void:
            if not is_instance_valid(orb):
                return
            var cur_p: Vector2 = start_p.lerp(end_p, t)
            orb.global_position = cur_p
            for node in get_tree().get_nodes_in_group("enemies"):
                if not _nc_is_alive_enemy(node):
                    continue
                var e2d := node as Node2D
                var eid: int = e2d.get_instance_id()
                if hit_ids.has(eid):
                    continue
                if e2d.global_position.distance_to(cur_p) <= hit_rad:
                    hit_ids.append(eid)
                    _apply_core_damage(e2d, orb_dmg, Damage.DamageType.PROJECTILE, 45.0)
                    if has_avarice:
                        _grant_core_coins(3)

        var tw := orb.create_tween()
        tw.tween_method(step_cb, 0.0, 1.0, 0.42)
        tw.tween_callback(func() -> void:
            if is_instance_valid(orb):
                orb.queue_free()
        )


func _lot_clockwork_laser_sweep(center: Vector2, laser_dmg: int, has_might: bool, has_avarice: bool) -> void:
    var host: Node = get_parent() if get_parent() != null else self
    var beam_len: float = 340.0 if has_might else 290.0
    var beam_w: float = 28.0 if has_might else 22.0

    # 1. Laser bidik lurus ke musuh dengan HP tertinggi di sekitar segel
    var strongest: Node2D = null
    var best_hp: float = -1.0
    for node in get_tree().get_nodes_in_group("enemies"):
        if not _nc_is_alive_enemy(node):
            continue
        var e2d := node as Node2D
        if e2d.global_position.distance_to(center) <= beam_len + 60.0:
            var st = e2d.get("stats")
            var hp_val: float = float(st.health) if (st != null and "health" in st) else 1.0
            if hp_val > best_hp:
                best_hp = hp_val
                strongest = e2d

    if strongest != null:
        var aim_dir: Vector2 = (strongest.global_position - center).normalized()
        if aim_dir == Vector2.ZERO:
            aim_dir = Vector2.RIGHT
        var aim_fx := Node2D.new()
        aim_fx.z_index = 26
        host.add_child(aim_fx)
        var outer_b := Line2D.new()
        outer_b.width = beam_w * 0.75
        outer_b.default_color = Color(0.82, 0.35, 1.0, 0.72)
        outer_b.points = PackedVector2Array([center, center + aim_dir * beam_len])
        aim_fx.add_child(outer_b)
        var core_b := Line2D.new()
        core_b.width = 5.0
        core_b.default_color = Color(1.0, 0.94, 0.55, 1.0)
        core_b.points = outer_b.points
        aim_fx.add_child(core_b)
        var atw := aim_fx.create_tween()
        atw.tween_property(aim_fx, "modulate:a", 0.0, 0.28)
        atw.tween_callback(func() -> void:
            if is_instance_valid(aim_fx):
                aim_fx.queue_free()
        )
        _lot_damage_line(center, aim_dir, beam_len, beam_w, laser_dmg, has_avarice)

    # 2. Menara Waktu Evelyn: laser sapu berputar 180 derajat selama 0.75 detik
    var tower_fx := Node2D.new()
    tower_fx.global_position = center
    tower_fx.z_index = 26
    host.add_child(tower_fx)

    var tower_clock_ring := Line2D.new()
    tower_clock_ring.width = 2.4
    tower_clock_ring.closed = true
    tower_clock_ring.default_color = Color(1.0, 0.84, 0.38, 0.92)
    tower_clock_ring.points = _nc_circle(42.0, 20)
    tower_fx.add_child(tower_clock_ring)

    var tower_clock_hand := Line2D.new()
    tower_clock_hand.width = 2.8
    tower_clock_hand.default_color = Color(1.0, 0.96, 0.72, 1.0)
    tower_clock_hand.points = PackedVector2Array([
        Vector2.ZERO,
        Vector2(0.0, -35.0)
    ])
    tower_fx.add_child(tower_clock_hand)

    var spire := Polygon2D.new()
    spire.polygon = PackedVector2Array([Vector2(0.0, -34.0), Vector2(12.0, 0.0), Vector2(0.0, 14.0), Vector2(-12.0, 0.0)])
    spire.color = Color(1.0, 0.85, 0.30, 0.96)
    tower_fx.add_child(spire)

    var sweep_outer := Line2D.new()
    sweep_outer.width = beam_w * 0.70
    sweep_outer.default_color = Color(0.75, 0.25, 1.0, 0.70)
    sweep_outer.points = PackedVector2Array([Vector2.ZERO, Vector2(beam_len, 0.0)])
    tower_fx.add_child(sweep_outer)

    var sweep_core := Line2D.new()
    sweep_core.width = 4.5
    sweep_core.default_color = Color(1.0, 0.96, 0.75, 1.0)
    sweep_core.points = sweep_outer.points
    tower_fx.add_child(sweep_core)

    var start_ang: float = randf() * TAU
    var swept_ids: Array[int] = []
    var sweep_cb: Callable = func(t: float) -> void:
        if not is_instance_valid(tower_fx):
            return
        var cur_ang: float = start_ang + PI * t
        tower_fx.rotation = cur_ang
        var d_vec: Vector2 = Vector2.RIGHT.rotated(cur_ang)
        for node in get_tree().get_nodes_in_group("enemies"):
            if not _nc_is_alive_enemy(node):
                continue
            var e2d := node as Node2D
            var eid: int = e2d.get_instance_id()
            if swept_ids.has(eid):
                continue
            var rel: Vector2 = e2d.global_position - center
            var along: float = rel.dot(d_vec)
            if along >= 0.0 and along <= beam_len and absf(rel.cross(d_vec)) <= beam_w:
                swept_ids.append(eid)
                _apply_core_damage(e2d, laser_dmg, Damage.DamageType.PROJECTILE, 125.0)
                if has_avarice:
                    _grant_core_coins(8)

    var stw := tower_fx.create_tween()
    stw.tween_method(sweep_cb, 0.0, 1.0, 0.75)
    stw.tween_property(tower_fx, "modulate:a", 0.0, 0.20)
    stw.tween_callback(func() -> void:
        if is_instance_valid(tower_fx):
            tower_fx.queue_free()
    )


func _lot_damage_line(origin: Vector2, dir: Vector2, length: float, half_w: float, dmg: int, has_avarice: bool) -> void:
    var hits: int = 0
    for node in get_tree().get_nodes_in_group("enemies"):
        if not _nc_is_alive_enemy(node):
            continue
        var e2d := node as Node2D
        var rel: Vector2 = e2d.global_position - origin
        var along: float = rel.dot(dir)
        if along >= 0.0 and along <= length and absf(rel.cross(dir)) <= half_w:
            _apply_core_damage(e2d, dmg, Damage.DamageType.PROJECTILE, 130.0)
            hits += 1
    if hits > 0 and has_avarice:
        _grant_core_coins(hits * 8)

func _fire_vital_ward_core(_target_enemy: Node2D, override_pos: Vector2 = Vector2.INF) -> void:
    var center_pos: Vector2 = global_position if override_pos == Vector2.INF else override_pos
    var vw_lv: int = maxi(1, int(Game.inventory_data.items.get("vital_ward", 1)))
    var pulse_radius: float = 165.0 if _has_noa_blessing("might") else (130.0 + float(vw_lv - 1) * 4.0)
    var wave_bonus: int = int(Game.endless_wave) * 4 if Game.is_endless_mode else 0
    var pulse_dmg: int = 80 + (vw_lv - 1) * 16 + wave_bonus

    if _active_core_fx_count < 8:
        _active_core_fx_count += 1
        var ring := Line2D.new()
        ring.global_position = center_pos
        ring.z_index = 22
        ring.width = 4.5
        ring.closed = true
        ring.default_color = Color(0.28, 0.96, 0.56, 0.95)
        var pts := PackedVector2Array()
        for i in range(28):
            var a: float = (float(i) / 28.0) * TAU
            pts.append(Vector2(cos(a), sin(a)) * pulse_radius)
        ring.points = pts
        ring.scale = Vector2(0.25, 0.25)
        if get_parent() != null:
            get_parent().add_child(ring)
        else:
            add_child(ring)
        var tw := create_tween()
        tw.tween_property(ring, "scale", Vector2(1.0, 1.0), 0.24)
        tw.parallel().tween_property(ring, "modulate:a", 0.0, 0.30)
        tw.tween_callback(func() -> void:
            _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
            if is_instance_valid(ring):
                ring.queue_free()
        )

    var hit_cnt: int = 0
    for node in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(node) or not (node is Node2D):
            continue
        var e2d := node as Node2D
        if not e2d.is_visible_in_tree():
            continue
        var est = e2d.get("stats")
        if est != null and est.health <= 0:
            continue
        if e2d.global_position.distance_to(center_pos) <= pulse_radius:
            _apply_core_damage(e2d, pulse_dmg, Damage.DamageType.EXPLOSION, 175.0)
            hit_cnt += 1

    if _has_noa_blessing("chrono") and Game != null and Game.player_skill != null:
        Game.player_skill.matter_creation_current_energy += 10
        Game.player_skill.law_of_time_current_energy += 10
        Game.player_skill.power_of_maou_current_energy += 10
        Game.player_skill.skill_energy_update.emit()

    if hit_cnt > 0 and _has_noa_blessing("avarice"):
        _grant_core_coins(12)

    var cycle_req: int = 4 if _has_noa_blessing("vitality") else 6
    var step_inc: int = 2 if _has_core_synergy("vital_ward", "seraphic_rail") else 1
    var pulses: int = int(get_meta("_vw_pulses", 0)) + step_inc
    if pulses >= cycle_req:
        set_meta("_vw_pulses", 0)
        if Game != null and Game.player_stats != null:
            Game.player_stats.heal(1)
            if Game.effect_manager != null and Game.effect_manager.has_method("spawn_heal_effect"):
                Game.effect_manager.spawn_heal_effect()
    else:
        set_meta("_vw_pulses", pulses)

    if _has_core_synergy("vital_ward", "seraphic_rail"):
        var beams_fired: int = 0
        for node in get_tree().get_nodes_in_group("enemies"):
            if beams_fired >= 3:
                break
            if not is_instance_valid(node) or not (node is Node2D):
                continue
            var e2d := node as Node2D
            if not e2d.is_visible_in_tree():
                continue
            var est = e2d.get("stats")
            if est != null and est.health <= 0:
                continue
            if e2d.global_position.distance_to(center_pos) <= 320.0:
                _apply_core_damage(e2d, int(round(float(pulse_dmg) * 0.85)), Damage.DamageType.PROJECTILE, 60.0)
                beams_fired += 1

func _spawn_radial_golden_bolts(origin_pos: Vector2, count: int, bolt_dmg: int) -> void:
    var candidates: Array[Node2D] = []
    for node in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(node) or not (node is Node2D):
            continue
        var e2d := node as Node2D
        if not e2d.is_visible_in_tree():
            continue
        var est = e2d.get("stats")
        if est != null and est.health <= 0:
            continue
        if e2d.global_position.distance_to(origin_pos) <= 340.0:
            candidates.append(e2d)
    if candidates.is_empty():
        return
    for i in range(count):
        var tgt: Node2D = candidates[i % candidates.size()]
        if is_instance_valid(tgt):
            _apply_core_damage(tgt, bolt_dmg, Damage.DamageType.PROJECTILE, 45.0)

func _fire_gilded_surge_core(target_enemy: Node2D) -> void:
    var gs_lv: int = maxi(1, int(Game.inventory_data.items.get("gilded_surge", 1)))
    var cur_coins: int = int(Game.inventory_data.money) if (Game != null and Game.inventory_data != null and "money" in Game.inventory_data) else 0
    var wealth_mult: float = 1.0 + minf(0.50, float(int(cur_coins / 100)) * 0.01)
    if _has_core_synergy("vital_ward", "gilded_surge"):
        wealth_mult += 0.20
    var wave_bonus: int = int(Game.endless_wave) * 1 if Game.is_endless_mode else 0
    var bolt_dmg: int = int(round(float(26 + (gs_lv - 1) * 7 + wave_bonus) * wealth_mult))
    var bolt_count: int = 5 if _has_noa_blessing("avarice") else 3
    var base_dir: Vector2 = (target_enemy.global_position - global_position).normalized() if is_instance_valid(target_enemy) else Vector2.RIGHT
    if base_dir == Vector2.ZERO:
        base_dir = Vector2.RIGHT

    var targets_pool: Array[Node2D] = []
    for node in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(node) or not (node is Node2D):
            continue
        var e2d := node as Node2D
        if not e2d.is_visible_in_tree():
            continue
        var est = e2d.get("stats")
        if est != null and est.health <= 0:
            continue
        if e2d.global_position.distance_to(global_position) <= 380.0:
            targets_pool.append(e2d)

    if _active_core_fx_count < 8:
        _active_core_fx_count += 1
        var fx_root := Node2D.new()
        fx_root.z_index = 24
        if get_parent() != null:
            get_parent().add_child(fx_root)
        else:
            add_child(fx_root)
        for b in range(bolt_count):
            var spread_ang: float = (float(b) - float(bolt_count - 1) * 0.5) * 0.22
            var dir_v := base_dir.rotated(spread_ang)
            var ray := Line2D.new()
            ray.width = 4.0
            ray.default_color = Color(1.0, 0.85, 0.18, 0.96)
            ray.points = PackedVector2Array([global_position, global_position + dir_v * 260.0])
            fx_root.add_child(ray)
        var tw := create_tween()
        tw.tween_property(fx_root, "modulate:a", 0.0, 0.20)
        tw.tween_callback(func() -> void:
            _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
            if is_instance_valid(fx_root):
                fx_root.queue_free()
        )

    if not targets_pool.is_empty():
        for b in range(bolt_count):
            var hit_t: Node2D = targets_pool[b % targets_pool.size()]
            if is_instance_valid(hit_t):
                _apply_core_damage(hit_t, bolt_dmg, Damage.DamageType.PROJECTILE, 45.0)
                if _has_noa_blessing("might") and targets_pool.size() > 1:
                    var pierce_t: Node2D = targets_pool[(b + 1) % targets_pool.size()]
                    if is_instance_valid(pierce_t) and pierce_t != hit_t:
                        _apply_core_damage(pierce_t, int(round(float(bolt_dmg) * 0.70)), Damage.DamageType.PROJECTILE, 35.0)

    var coin_gain: int = 16 if _has_noa_blessing("avarice") else 8
    _grant_core_coins(coin_gain)

func _fire_crimson_eclipse_core(_target_enemy: Node2D) -> void:
    var ce_lv: int = maxi(1, int(Game.inventory_data.items.get("crimson_eclipse", 1)))
    if _has_noa_blessing("might"):
        ce_lv += 1
    var slash_rad: float = 150.0 if _has_noa_blessing("chrono") else (125.0 + float(ce_lv - 1) * 4.0)
    var wave_bonus: int = int(Game.endless_wave) * 5 if Game.is_endless_mode else 0
    var slash_dmg: int = 78 + (ce_lv - 1) * 16 + wave_bonus
    var bleed_dmg: int = 15 + ce_lv * 3

    if _active_core_fx_count < 8:
        _active_core_fx_count += 1
        var ring := Line2D.new()
        ring.global_position = global_position
        ring.z_index = 24
        ring.width = 6.5
        ring.closed = true
        ring.default_color = Color(0.96, 0.14, 0.42, 0.96)
        var pts := PackedVector2Array()
        for i in range(28):
            var a: float = (float(i) / 28.0) * TAU
            pts.append(Vector2(cos(a), sin(a)) * slash_rad)
        ring.points = pts
        if get_parent() != null:
            get_parent().add_child(ring)
        else:
            add_child(ring)
        var tw := create_tween()
        tw.tween_property(ring, "rotation", TAU, 0.25)
        tw.parallel().tween_property(ring, "modulate:a", 0.0, 0.28)
        tw.tween_callback(func() -> void:
            _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
            if is_instance_valid(ring):
                ring.queue_free()
        )

    var hits: int = 0
    var bleed_targets: Array[Node2D] = []
    for node in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(node) or not (node is Node2D):
            continue
        var e2d := node as Node2D
        if not e2d.is_visible_in_tree():
            continue
        var est = e2d.get("stats")
        if est != null and est.health <= 0:
            continue
        if e2d.global_position.distance_to(global_position) <= slash_rad:
            _apply_core_damage(e2d, slash_dmg, Damage.DamageType.MELEE, 120.0)
            bleed_targets.append(e2d)
            hits += 1

    if not bleed_targets.is_empty():
        var bleed_tw := create_tween()
        bleed_tw.tween_interval(0.32)
        bleed_tw.tween_callback(func() -> void:
            for bt in bleed_targets:
                if is_instance_valid(bt):
                    _apply_core_damage(bt, bleed_dmg, Damage.DamageType.MELEE, 30.0)
        )

    if hits > 0 and _has_noa_blessing("avarice"):
        _grant_core_coins(hits * 10)
    if hits > 0 and _has_noa_blessing("vitality"):
        var ce_acc: int = int(get_meta("_ce_vit_hits", 0)) + hits
        if ce_acc >= 8:
            set_meta("_ce_vit_hits", 0)
            _try_core_vitality_heal(7000)
        else:
            set_meta("_ce_vit_hits", ce_acc)

func _fire_frost_monolith_core(target_enemy: Node2D) -> void:
    var center_pos: Vector2 = target_enemy.global_position if is_instance_valid(target_enemy) else global_position
    var fm_lv: int = maxi(1, int(Game.inventory_data.items.get("frost_monolith", 1)))
    var syn_stasis: bool = _has_core_synergy("law_of_time_order", "frost_monolith")
    var mult: float = 1.25 if syn_stasis else 1.0
    var wave_bonus: int = int(Game.endless_wave) * 5 if Game.is_endless_mode else 0
    var main_dmg: int = int(round(float(64 + (fm_lv - 1) * 15 + wave_bonus) * mult))
    var shard_dmg: int = int(round(float(42 + (fm_lv - 1) * 10 + wave_bonus) * mult))
    var frost_rad: float = 110.0 + float(fm_lv - 1) * 4.0
    var shard_count: int = 6 if _has_noa_blessing("might") else 4

    if _active_core_fx_count < 8:
        _active_core_fx_count += 1
        var fx_root := Node2D.new()
        fx_root.global_position = center_pos
        fx_root.z_index = 22
        if get_parent() != null:
            get_parent().add_child(fx_root)
        else:
            add_child(fx_root)

        var ring := Line2D.new()
        ring.width = 4.0
        ring.closed = true
        ring.default_color = Color(0.45, 0.90, 1.0, 0.95)
        var pts := PackedVector2Array()
        for i in range(20):
            var a: float = (float(i) / 20.0) * TAU
            pts.append(Vector2(cos(a), sin(a)) * frost_rad)
        ring.points = pts
        fx_root.add_child(ring)

        for s in range(shard_count):
            var s_ang: float = (float(s) / float(shard_count)) * TAU
            var shard_line := Line2D.new()
            shard_line.width = 3.2
            shard_line.default_color = Color(0.75, 0.96, 1.0, 0.98)
            shard_line.points = PackedVector2Array([Vector2.ZERO, Vector2(cos(s_ang), sin(s_ang)) * (frost_rad * 1.15)])
            fx_root.add_child(shard_line)

        var tw := create_tween()
        tw.tween_property(fx_root, "scale", Vector2(1.18, 1.18), 0.24)
        tw.parallel().tween_property(fx_root, "modulate:a", 0.0, 0.28)
        tw.tween_callback(func() -> void:
            _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
            if is_instance_valid(fx_root):
                fx_root.queue_free()
        )

    var chilled_hits: int = 0
    for node in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(node) or not (node is Node2D):
            continue
        var e2d := node as Node2D
        if not e2d.is_visible_in_tree():
            continue
        var est = e2d.get("stats")
        if est != null and est.health <= 0:
            continue
        var dist_c: float = e2d.global_position.distance_to(center_pos)
        if dist_c <= frost_rad:
            var was_chilled: bool = e2d.has_meta("_frost_chilled")
            e2d.set_meta("_frost_chilled", true)
            _apply_core_damage(e2d, main_dmg + (shard_dmg if was_chilled else 0), Damage.DamageType.EXPLOSION, 90.0)
            if "velocity" in e2d:
                e2d.velocity *= (0.12 if _has_noa_blessing("chrono") else 0.25)
            chilled_hits += 1
            if was_chilled and _has_noa_blessing("avarice"):
                _grant_core_coins(18)

    if chilled_hits >= 3 and _has_noa_blessing("vitality"):
        _try_core_vitality_heal(8000)

func _fire_seraphic_rail_core(target_enemy: Node2D) -> void:
    var sr_lv: int = maxi(1, int(Game.inventory_data.items.get("seraphic_rail", 1)))
    var syn_judgment: bool = _has_core_synergy("red_chain", "seraphic_rail")
    var syn_prism: bool = _has_core_synergy("law_of_time_order", "seraphic_rail")
    var mult: float = 1.30 if syn_judgment else 1.0
    var wave_bonus: int = int(Game.endless_wave) * 5 if Game.is_endless_mode else 0
    var beam_dmg: int = int(round(float(135 + (sr_lv - 1) * 26 + wave_bonus) * mult))
    var beam_len: float = 560.0
    var half_width: float = 40.0 if _has_noa_blessing("might") else 26.0

    var base_dir: Vector2 = (target_enemy.global_position - global_position).normalized() if is_instance_valid(target_enemy) else Vector2.RIGHT
    if base_dir == Vector2.ZERO:
        base_dir = Vector2.RIGHT

    var beam_dirs: Array[Vector2] = [base_dir]
    if syn_prism:
        beam_dirs.append(base_dir.rotated(0.436))
        beam_dirs.append(base_dir.rotated(-0.436))

    if _active_core_fx_count < 8:
        _active_core_fx_count += 1
        var fx_root := Node2D.new()
        fx_root.z_index = 25
        if get_parent() != null:
            get_parent().add_child(fx_root)
        else:
            add_child(fx_root)
        for b_idx in range(beam_dirs.size()):
            var d_vec: Vector2 = beam_dirs[b_idx]
            var outer_beam := Line2D.new()
            outer_beam.width = (half_width * 0.75) if b_idx == 0 else (half_width * 0.45)
            outer_beam.default_color = Color(1.0, 0.88, 0.35, 0.65)
            outer_beam.points = PackedVector2Array([global_position, global_position + d_vec * beam_len])
            fx_root.add_child(outer_beam)

            var core_beam := Line2D.new()
            core_beam.width = 5.0 if b_idx == 0 else 3.2
            core_beam.default_color = Color(1.0, 1.0, 0.96, 1.0)
            core_beam.points = outer_beam.points
            fx_root.add_child(core_beam)

        var tw := create_tween()
        tw.tween_property(fx_root, "modulate:a", 0.0, 0.24)
        tw.tween_callback(func() -> void:
            _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
            if is_instance_valid(fx_root):
                fx_root.queue_free()
        )

    var pierced_count: int = 0
    for node in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(node) or not (node is Node2D):
            continue
        var e2d := node as Node2D
        if not e2d.is_visible_in_tree():
            continue
        var est = e2d.get("stats")
        if est != null and est.health <= 0:
            continue
        var rel_v: Vector2 = e2d.global_position - global_position
        for b_idx in range(beam_dirs.size()):
            var d_vec: Vector2 = beam_dirs[b_idx]
            var along: float = rel_v.dot(d_vec)
            if along >= 0.0 and along <= beam_len:
                var perp: float = absf(rel_v.cross(d_vec))
                if perp <= half_width:
                    var d_apply: int = beam_dmg if b_idx == 0 else int(round(float(beam_dmg) * 0.60))
                    _apply_core_damage(e2d, d_apply, Damage.DamageType.PROJECTILE, 110.0)
                    pierced_count += 1
                    break

    if pierced_count > 0 and _has_noa_blessing("avarice"):
        _grant_core_coins(pierced_count * 8)
    if pierced_count >= 3 and _has_noa_blessing("vitality"):
        _try_core_vitality_heal(8000)

func _dispatch_single_core_fire(cid: String, target_enemy: Node2D) -> float:
    set_meta("_noa_cur_core", cid)
    match cid:
        "red_chain":
            _fire_red_chain_core(target_enemy)
            return 1.05
        "golem_stone":
            _fire_golem_stone_core(target_enemy)
            return 1.45
        "law_of_time_order":
            _fire_law_of_time_order_core(target_enemy)
            return 1.15
        "golem_core":
            _fire_golem_core(target_enemy)
            return 1.40
        "tempest_arc":
            _fire_tempest_arc_core(target_enemy)
            return 1.15
        "abyssal_sovereign":
            _fire_abyssal_sovereign_core(target_enemy)
            return 1.55
        "vital_ward":
            _fire_vital_ward_core(target_enemy)
            return 1.35 if _has_noa_blessing("vitality") else 1.80
        "gilded_surge":
            _fire_gilded_surge_core(target_enemy)
            return 1.05
        "crimson_eclipse":
            _fire_crimson_eclipse_core(target_enemy)
            return 1.20
        "frost_monolith":
            _fire_frost_monolith_core(target_enemy)
            return 1.35
        "seraphic_rail":
            _fire_seraphic_rail_core(target_enemy)
            return 1.65
        "bone_reaper":
            _fire_bone_reaper_core(target_enemy)
            return 4.0
        "warchief_totem":
            _fire_warchief_totem_core(target_enemy)
            return 10.0
        "soul_lantern":
            _fire_soul_lantern_core(target_enemy)
            return 5.0
        "silver_waltz":
            _fire_silver_waltz_core(target_enemy)
            return 2.20
        _:
            return 0.5

const CORE_MODULE_WEAPON_HITS_PER_TRIGGER: int = 4
var _core_module_timers: Dictionary = {}
var _core_module_weapon_hit_charges: Dictionary = {}

func _update_core_module_auto_attack(delta: float) -> void :
    var active_cores := _get_equipped_core_modules_safe()
    if active_cores.is_empty():
        _core_module_timers.clear()
        _core_module_weapon_hit_charges.clear()
        return
    if Game == null or Game.pause or Game.is_in_story:
        return
    if not Game.is_in_battle and not Game.is_endless_mode:
        return

    for cid in _core_module_timers.keys():
        if not active_cores.has(str(cid)):
            _core_module_timers.erase(cid)
            _core_module_weapon_hit_charges.erase(cid)
            continue
        _core_module_timers[cid] = maxf(0.0, float(_core_module_timers[cid]) - delta)

func _on_weapon_hit_registered(hit_enemy: Node2D) -> void:
    if Game == null or Game.pause or Game.is_in_story:
        return
    if not Game.is_in_battle and not Game.is_endless_mode:
        return

    var active_cores := _get_equipped_core_modules_safe()
    if active_cores.is_empty():
        return

    var target_enemy: Node2D = hit_enemy if _nc_is_alive_enemy(hit_enemy) else _find_nearest_core_target(core_module_range)
    if target_enemy == null:
        return

    var avarice_cd_mult: float = 0.88 if (_has_noa_blessing("avarice") and active_cores.has("law_of_time_order")) else 1.0
    var chrono_cd_mult: float = NOA_CHRONO_CD_MULT if _has_noa_blessing("chrono") else 1.0
    for cid in active_cores:
        var hit_charge: int = int(_core_module_weapon_hit_charges.get(cid, 0)) + 1
        if hit_charge < CORE_MODULE_WEAPON_HITS_PER_TRIGGER:
            _core_module_weapon_hit_charges[cid] = hit_charge
            continue

        if float(_core_module_timers.get(cid, 0.0)) > 0.0:
            _core_module_weapon_hit_charges[cid] = CORE_MODULE_WEAPON_HITS_PER_TRIGGER
            continue

        _core_module_weapon_hit_charges[cid] = 0
        var base_cd: float = _dispatch_single_core_fire(cid, target_enemy)
        _core_module_timers[cid] = maxf(0.20, base_cd * avarice_cd_mult * chrono_cd_mult)

func _nc_is_alive_enemy(node: Node) -> bool:
    if not is_instance_valid(node) or not (node is Node2D):
        return false
    var n2d := node as Node2D
    if not n2d.is_visible_in_tree():
        return false
    var st = n2d.get("stats")
    if st != null and "health" in st and st.health <= 0:
        return false
    return true


func _nc_circle(radius: float, steps: int = 14) -> PackedVector2Array:
    var pts := PackedVector2Array()
    for i in range(steps):
        var ang: float = (float(i) / float(steps)) * TAU
        pts.append(Vector2(cos(ang), sin(ang)) * radius)
    return pts


func _fire_bone_reaper_core(_target_enemy: Node2D) -> void:
    var br_lv: int = maxi(1, int(Game.inventory_data.items.get("bone_reaper", 1)))
    if _has_noa_blessing("might"):
        br_lv += 1
    var mult: float = 1.30 if _has_core_synergy("bone_reaper", "crimson_eclipse") else 1.0
    var wave_bonus: int = int(Game.endless_wave) * 4 if Game.is_endless_mode else 0
    var dmg: int = int(round(float(65 + (br_lv - 1) * 13 + wave_bonus) * mult))
    var radius: float = 95.0
    var spin_root: Node2D = null
    if _active_core_fx_count < 8:
        _active_core_fx_count += 1
        spin_root = Node2D.new()
        spin_root.z_index = 24
        add_child(spin_root)
        for k in range(2):
            var blade := Node2D.new()
            blade.rotation = PI * float(k)
            spin_root.add_child(blade)
            var shaft := Line2D.new()
            shaft.width = 7.0
            shaft.default_color = Color(0.93, 0.90, 0.80, 1.0)
            shaft.points = PackedVector2Array([Vector2(24.0, 0.0), Vector2(radius, 0.0)])
            blade.add_child(shaft)
            var edge := Line2D.new()
            edge.width = 2.0
            edge.default_color = Color(1.0, 1.0, 0.95, 1.0)
            edge.points = shaft.points
            blade.add_child(edge)
            var knob := Polygon2D.new()
            knob.polygon = _nc_circle(8.0, 10)
            knob.position = Vector2(radius, 0.0)
            knob.color = Color(0.93, 0.90, 0.80, 1.0)
            blade.add_child(knob)
        var spin_tw := spin_root.create_tween()
        spin_tw.tween_property(spin_root, "rotation", TAU * 3.0, 2.0)
    var tw := create_tween()
    for _i in range(4):
        tw.tween_interval(0.5)
        tw.tween_callback(_bone_reaper_tick.bind(dmg, radius))
    tw.tween_callback(func() -> void:
        if spin_root != null:
            _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
            if is_instance_valid(spin_root):
                spin_root.queue_free()
    )


func _bone_reaper_tick(dmg: int, radius: float) -> void:
    var hits: int = 0
    for node in get_tree().get_nodes_in_group("enemies"):
        if not _nc_is_alive_enemy(node):
            continue
        var e2d := node as Node2D
        if e2d.global_position.distance_to(global_position) <= radius + 20.0:
            _apply_core_damage(e2d, dmg, Damage.DamageType.MELEE, 120.0)
            hits += 1
    if hits > 0 and _has_noa_blessing("avarice"):
        _grant_core_coins(hits * 3)
    if hits >= 3 and _has_noa_blessing("vitality") and randf() < 0.25:
        _try_core_vitality_heal(8000)


func _fire_warchief_totem_core(_target_enemy: Node2D) -> void:
    var wt_lv: int = maxi(1, int(Game.inventory_data.items.get("warchief_totem", 1)))
    if _has_noa_blessing("might"):
        wt_lv += 1
    var mult: float = 1.30 if _has_core_synergy("warchief_totem", "golem_core") else 1.0
    var wave_bonus: int = int(Game.endless_wave) * 4 if Game.is_endless_mode else 0
    var tick_dmg: int = int(round(float(90 + (wt_lv - 1) * 18 + wave_bonus) * mult))
    var radius: float = 145.0
    var center: Vector2 = global_position
    var fx_root: Node2D = null
    if _active_core_fx_count < 6:
        _active_core_fx_count += 1
        fx_root = Node2D.new()
        fx_root.global_position = center
        fx_root.z_index = 6
        if get_parent() != null:
            get_parent().add_child(fx_root)
        else:
            add_child(fx_root)
        var ring := Line2D.new()
        ring.width = 3.0
        ring.closed = true
        ring.default_color = Color(1.0, 0.50, 0.12, 0.65)
        ring.points = _nc_circle(radius, 28)
        fx_root.add_child(ring)
        var pole := Polygon2D.new()
        pole.polygon = PackedVector2Array([Vector2(-9.0, -46.0), Vector2(9.0, -46.0), Vector2(11.0, 0.0), Vector2(-11.0, 0.0)])
        pole.color = Color(0.16, 0.45, 0.24, 1.0)
        fx_root.add_child(pole)
        for ex in [-5.0, 5.0]:
            var eye := Polygon2D.new()
            eye.polygon = PackedVector2Array([Vector2(ex - 2.0, -36.0), Vector2(ex + 2.0, -36.0), Vector2(ex + 2.0, -32.0), Vector2(ex - 2.0, -32.0)])
            eye.color = Color(1.0, 0.72, 0.15, 1.0)
            fx_root.add_child(eye)
        var flame := Polygon2D.new()
        flame.position = Vector2(0.0, -46.0)
        flame.polygon = PackedVector2Array([Vector2(0.0, -28.0), Vector2(11.0, 0.0), Vector2(-11.0, 0.0)])
        flame.color = Color(1.0, 0.55, 0.10, 0.95)
        fx_root.add_child(flame)
        var flame_in := Polygon2D.new()
        flame_in.polygon = PackedVector2Array([Vector2(0.0, -16.0), Vector2(5.0, 0.0), Vector2(-5.0, 0.0)])
        flame_in.color = Color(1.0, 0.88, 0.25, 1.0)
        flame.add_child(flame_in)
        var flick := flame.create_tween().set_loops()
        flick.tween_property(flame, "scale", Vector2(1.2, 0.85), 0.18)
        flick.tween_property(flame, "scale", Vector2(0.9, 1.15), 0.18)
    var tw := create_tween()
    for _i in range(5):
        tw.tween_callback(_warchief_totem_tick.bind(center, tick_dmg, radius))
        tw.tween_interval(1.0)
    tw.tween_callback(func() -> void:
        if fx_root != null:
            _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
            if is_instance_valid(fx_root):
                fx_root.queue_free()
    )


func _warchief_totem_tick(center: Vector2, dmg: int, radius: float) -> void:
    var hits: int = 0
    for node in get_tree().get_nodes_in_group("enemies"):
        if not _nc_is_alive_enemy(node):
            continue
        var e2d := node as Node2D
        if e2d.global_position.distance_to(center) <= radius:
            _apply_core_damage(e2d, dmg, Damage.DamageType.EXPLOSION, 10.0)
            hits += 1
    if hits > 0 and _has_noa_blessing("avarice"):
        _grant_core_coins(hits * 2)
    if hits >= 3 and _has_noa_blessing("vitality") and randf() < 0.25:
        _try_core_vitality_heal(8000)


func _fire_soul_lantern_core(_target_enemy: Node2D) -> void:
    var sl_lv: int = maxi(1, int(Game.inventory_data.items.get("soul_lantern", 1)))
    if _has_noa_blessing("might"):
        sl_lv += 1
    var orb_count: int = 6 if _has_core_synergy("soul_lantern", "law_of_time_order") else 4
    var wave_bonus: int = int(Game.endless_wave) * 4 if Game.is_endless_mode else 0
    var dmg: int = 80 + (sl_lv - 1) * 16 + wave_bonus
    var ranked: Array = []
    for node in get_tree().get_nodes_in_group("enemies"):
        if _nc_is_alive_enemy(node):
            var d: float = (node as Node2D).global_position.distance_to(global_position)
            if d <= 460.0:
                ranked.append([d, node])
    if ranked.is_empty():
        return
    ranked.sort_custom(func(a, b): return a[0] < b[0])
    var host: Node = get_parent() if get_parent() != null else self
    for i in range(orb_count):
        var tgt: Node2D = ranked[i % ranked.size()][1]
        var orb := Node2D.new()
        orb.z_index = 26
        host.add_child(orb)
        var a0: float = (float(i) / float(orb_count)) * TAU
        orb.global_position = global_position + Vector2(cos(a0), sin(a0)) * 20.0 + Vector2(0.0, -14.0)
        var glow := Polygon2D.new()
        glow.polygon = _nc_circle(10.0, 12)
        glow.color = Color(0.40, 0.82, 1.0, 0.50)
        orb.add_child(glow)
        var body := Polygon2D.new()
        body.polygon = _nc_circle(5.0, 10)
        body.color = Color(0.88, 1.0, 1.0, 1.0)
        orb.add_child(body)
        var start: Vector2 = orb.global_position
        var fly: Callable = func(t: float) -> void:
            if not is_instance_valid(orb):
                return
            var end_p: Vector2 = orb.get_meta("end_p", start)
            if is_instance_valid(tgt):
                end_p = tgt.global_position + Vector2(0.0, -10.0)
                orb.set_meta("end_p", end_p)
            orb.global_position = start.lerp(end_p, t) + Vector2(0.0, -sin(t * PI) * 26.0)
        var land: Callable = func() -> void:
            if is_instance_valid(tgt) and _nc_is_alive_enemy(tgt):
                _apply_core_damage(tgt, dmg, Damage.DamageType.PROJECTILE, 45.0)
                if _has_noa_blessing("avarice"):
                    _grant_core_coins(4)
                if _has_noa_blessing("vitality") and randf() < 0.20:
                    _try_core_vitality_heal(8000)
            if is_instance_valid(orb):
                orb.queue_free()
        var otw := orb.create_tween()
        otw.tween_interval(0.10 * float(i))
        otw.tween_method(fly, 0.0, 1.0, 0.55)
        otw.tween_callback(land)


func _fire_silver_waltz_core(target_enemy: Node2D) -> void:
    var sw_lv: int = maxi(1, int(Game.inventory_data.items.get("silver_waltz", 1)))
    var has_might: bool = _has_noa_blessing("might")
    var has_vit: bool = _has_noa_blessing("vitality")
    var has_avarice: bool = _has_noa_blessing("avarice")
    if has_might:
        sw_lv += 1

    var syn_storm: bool = _has_core_synergy("silver_waltz", "tempest_arc")
    var max_t: int = 6 if syn_storm else 4
    var mult: float = 1.25 if syn_storm else 1.0
    var wave_bonus: int = int(Game.endless_wave) * 7 if Game.is_endless_mode else 0
    var slash_dmg: int = int(round(float(130 + (sw_lv - 1) * 22 + wave_bonus) * mult))
    var multi_dmg: int = int(round(float(25 + (sw_lv - 1) * 5 + int(round(float(wave_bonus) * 0.15))) * mult))
    var bolt_dmg: int = int(round(float(200 + (sw_lv - 1) * 30 + wave_bonus) * mult))
    var aoe_rad: float = 55.0 * (1.25 if has_might else 1.0)

    var casts: int = int(get_meta("_sw_cast_count", 0)) + 1
    var trigger_ninefold: bool = casts >= 3
    set_meta("_sw_cast_count", 0 if trigger_ninefold else casts)

    var ranked: Array = []
    for node in get_tree().get_nodes_in_group("enemies"):
        if _nc_is_alive_enemy(node):
            var d: float = (node as Node2D).global_position.distance_to(global_position)
            if d <= 440.0:
                ranked.append([d, node])
    if ranked.is_empty():
        if is_instance_valid(target_enemy) and _nc_is_alive_enemy(target_enemy):
            ranked.append([global_position.distance_to(target_enemy.global_position), target_enemy])
        else:
            return
    ranked.sort_custom(func(a, b): return a[0] < b[0])

    var picked: Array[Node2D] = []
    for i in range(mini(max_t, ranked.size())):
        picked.append(ranked[i][1])

    var host: Node = get_parent() if get_parent() != null else self
    if _active_core_fx_count < 8:
        _active_core_fx_count += 1
        var fx_root := Node2D.new()
        fx_root.z_index = 25
        host.add_child(fx_root)
        var prev: Vector2 = global_position + Vector2(0.0, -14.0)
        for tgt in picked:
            var end_pt: Vector2 = tgt.global_position + Vector2(0.0, -10.0)
            var trail := Line2D.new()
            trail.width = 3.2
            trail.default_color = Color(0.84, 0.92, 1.0, 0.65)
            trail.points = PackedVector2Array([prev, end_pt])
            fx_root.add_child(trail)
            for sgn in [-1.0, 1.0]:
                var slash := Line2D.new()
                slash.width = 4.5
                slash.default_color = Color(0.95, 0.98, 1.0, 1.0)
                slash.points = PackedVector2Array([
                    end_pt + Vector2(-aoe_rad * 0.65, -aoe_rad * 0.65 * sgn),
                    end_pt + Vector2(aoe_rad * 0.65, aoe_rad * 0.65 * sgn)
                ])
                fx_root.add_child(slash)
            prev = end_pt
        var tw := create_tween()
        tw.tween_interval(0.12)
        tw.tween_property(fx_root, "modulate:a", 0.0, 0.24)
        tw.tween_callback(func() -> void:
            _active_core_fx_count = maxi(0, _active_core_fx_count - 1)
            if is_instance_valid(fx_root):
                fx_root.queue_free()
        )

    var hit_enemies: Array[Node2D] = []
    for tgt2 in picked:
        if not is_instance_valid(tgt2):
            continue
        var c_pos: Vector2 = tgt2.global_position
        for node in get_tree().get_nodes_in_group("enemies"):
            if not _nc_is_alive_enemy(node):
                continue
            var e2d := node as Node2D
            if e2d.global_position.distance_to(c_pos) <= aoe_rad and not hit_enemies.has(e2d):
                hit_enemies.append(e2d)
                _apply_core_damage(e2d, slash_dmg, Damage.DamageType.MELEE, 125.0)
                if has_avarice:
                    _grant_core_coins(6)

    if hit_enemies.size() >= 3 and has_vit:
        _try_core_vitality_heal(8000)

    if trigger_ninefold:
        var focus_pos: Vector2 = picked[0].global_position if is_instance_valid(picked[0]) else global_position
        _sw_ninefold_judgment(focus_pos, multi_dmg, bolt_dmg, has_might, has_vit, has_avarice, syn_storm)


func _sw_ninefold_judgment(center: Vector2, multi_dmg: int, bolt_dmg: int, has_might: bool, has_vit: bool, has_avarice: bool, syn_storm: bool) -> void:
    var host: Node = get_parent() if get_parent() != null else self
    var slash_rad: float = 115.0 * (1.25 if has_might else 1.0)
    var bolt_rad: float = 175.0 * (1.25 if has_might else 1.0)
    var hit_tally := [0]

    # Garis fokus Iaido dari posisi Player menuju titik eksekusi.
    var lock_line := Line2D.new()
    lock_line.top_level = true
    lock_line.z_index = 26
    lock_line.width = 6.0
    lock_line.default_color = Color(0.84, 0.94, 1.0, 0.96)
    lock_line.points = PackedVector2Array([
        global_position + Vector2(0.0, -14.0),
        center
    ])
    host.add_child(lock_line)

    var lock_tw := lock_line.create_tween()
    lock_tw.tween_property(lock_line, "modulate:a", 0.0, 0.24)
    lock_tw.tween_callback(func() -> void:
        if is_instance_valid(lock_line):
            lock_line.queue_free()
    )

    for i in range(9):
        var tm := get_tree().create_timer(0.05 * float(i), false)
        tm.timeout.connect(func() -> void:
            if not is_inside_tree():
                return
            var slash_step: float = (float(i) - 4.0) / 4.0
            var ang: float = slash_step * PI * 0.34
            var dir_v := Vector2.RIGHT.rotated(ang)
            var side_offset: float = float((i % 3) - 1) * 16.0
            var p: Vector2 = center + dir_v.orthogonal() * side_offset
            var ln := Line2D.new()
            ln.z_index = 26
            ln.width = 5.0
            ln.default_color = Color(0.92, 0.96, 1.0, 0.98)
            ln.points = PackedVector2Array([p - dir_v * (slash_rad * 0.85), p + dir_v * (slash_rad * 0.85)])
            host.add_child(ln)
            var ltw := ln.create_tween()
            ltw.tween_property(ln, "modulate:a", 0.0, 0.18)
            ltw.tween_callback(func() -> void:
                if is_instance_valid(ln):
                    ln.queue_free()
            )
            for node in get_tree().get_nodes_in_group("enemies"):
                if not _nc_is_alive_enemy(node):
                    continue
                var e2d := node as Node2D
                if e2d.global_position.distance_to(center) <= slash_rad:
                    _apply_core_damage(e2d, multi_dmg, Damage.DamageType.MELEE, 75.0)
                    hit_tally[0] += 1
                    if has_avarice:
                        _grant_core_coins(6)
        )

    var fin_tm := get_tree().create_timer(0.48, false)
    fin_tm.timeout.connect(func() -> void:
        if not is_inside_tree():
            return
        if hit_tally[0] >= 6 and has_vit:
            _try_core_vitality_heal(7000)

        var fx := Node2D.new()
        fx.global_position = center
        fx.z_index = 27
        host.add_child(fx)

        var sky_bolt := Line2D.new()
        sky_bolt.width = 16.0
        sky_bolt.default_color = Color(0.72, 0.90, 1.0, 0.95)
        sky_bolt.points = PackedVector2Array([
            Vector2(-12.0, -340.0),
            Vector2(8.0, -280.0),
            Vector2(-7.0, -220.0),
            Vector2(10.0, -160.0),
            Vector2(-5.0, -95.0),
            Vector2.ZERO
        ])
        fx.add_child(sky_bolt)

        var core_bolt := Line2D.new()
        core_bolt.width = 6.0
        core_bolt.default_color = Color(1.0, 1.0, 1.0, 1.0)
        core_bolt.points = sky_bolt.points
        fx.add_child(core_bolt)

        var ring := Line2D.new()
        ring.width = 4.5
        ring.closed = true
        ring.default_color = Color(0.82, 0.94, 1.0, 0.96)
        ring.points = _nc_circle(bolt_rad, 28)
        fx.add_child(ring)

        var ftw := fx.create_tween()
        ftw.tween_property(ring, "scale", Vector2(1.16, 1.16), 0.24)
        ftw.parallel().tween_property(fx, "modulate:a", 0.0, 0.30)
        ftw.tween_callback(func() -> void:
            if is_instance_valid(fx):
                fx.queue_free()
        )

        var struck: Array[Node2D] = []
        for node in get_tree().get_nodes_in_group("enemies"):
            if not _nc_is_alive_enemy(node):
                continue
            var e2d := node as Node2D
            if e2d.global_position.distance_to(center) <= bolt_rad:
                struck.append(e2d)
                _apply_core_damage(e2d, bolt_dmg, Damage.DamageType.EXPLOSION, 180.0)
                _sw_lightning_paralyze(e2d)

        if not struck.is_empty() and has_avarice:
            _grant_core_coins(25)

        if syn_storm and not struck.is_empty():
            var bounce_dmg: int = int(round(float(bolt_dmg) * 0.65))
            var origin_b: Vector2 = center
            for _b in range(3):
                var nxt: Node2D = null
                var best_d: float = 220.0
                for node in get_tree().get_nodes_in_group("enemies"):
                    if not _nc_is_alive_enemy(node) or struck.has(node as Node2D):
                        continue
                    var d2: float = origin_b.distance_to((node as Node2D).global_position)
                    if d2 < best_d:
                        best_d = d2
                        nxt = node as Node2D
                if nxt != null:
                    struck.append(nxt)
                    var arc_ln := Line2D.new()
                    arc_ln.z_index = 26
                    arc_ln.width = 4.0
                    arc_ln.default_color = Color(0.55, 0.92, 1.0, 0.95)
                    arc_ln.points = PackedVector2Array([origin_b, nxt.global_position])
                    host.add_child(arc_ln)
                    var atw := arc_ln.create_tween()
                    atw.tween_property(arc_ln, "modulate:a", 0.0, 0.20)
                    atw.tween_callback(func() -> void:
                        if is_instance_valid(arc_ln):
                            arc_ln.queue_free()
                    )
                    _apply_core_damage(nxt, bounce_dmg, Damage.DamageType.PROJECTILE, 90.0)
                    _sw_lightning_paralyze(nxt)
                    origin_b = nxt.global_position
    )


func _sw_lightning_paralyze(e2d: Node2D) -> void:
    if not is_instance_valid(e2d):
        return

    if "velocity" in e2d:
        var velocity_value: Variant = e2d.get("velocity")
        if velocity_value is Vector2:
            e2d.set("velocity", Vector2.ZERO)

    var p_serial: int = int(e2d.get_meta("_sw_paralyze_serial", 0)) + 1
    e2d.set_meta("_sw_paralyze_serial", p_serial)
    e2d.set_meta("_sw_paralyzed", true)

    if not e2d.has_meta("_sw_orig_modulate"):
        e2d.set_meta("_sw_orig_modulate", e2d.modulate)
    e2d.modulate = Color(0.78, 0.92, 1.0, 1.0)

    if "move_speed" in e2d:
        _apply_timed_enemy_speed_modifier(e2d, "sw_paralyze", 0.0, 0.8)

    var timer := get_tree().create_timer(0.8, false)
    timer.timeout.connect(func() -> void:
        if not is_instance_valid(e2d):
            return
        if int(e2d.get_meta("_sw_paralyze_serial", 0)) != p_serial:
            return
        e2d.remove_meta("_sw_paralyzed")
        if e2d.has_meta("_sw_orig_modulate"):
            e2d.modulate = e2d.get_meta("_sw_orig_modulate")
            e2d.remove_meta("_sw_orig_modulate")
    )

