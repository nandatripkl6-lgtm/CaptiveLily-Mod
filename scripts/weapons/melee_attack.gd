extends Node2D

func _assign_player_damage_source(dmg_obj: Object, fallback_node: Node) -> void:
    if dmg_obj == null:
        return
    if dmg_obj.get("source") != null and is_instance_valid(dmg_obj.get("source")):
        return
    var tree := Engine.get_main_loop() as SceneTree
    var g_node := tree.root.get_node_or_null("Game") if tree != null else null
    var p_node = g_node.get("player") if g_node != null else null
    if p_node != null and is_instance_valid(p_node):
        dmg_obj.set("source", p_node)
    elif fallback_node != null and is_instance_valid(fallback_node):
        dmg_obj.set("source", fallback_node)

func _has_might_blessing_weapon() -> bool:
    if Game == null or Game.inventory_data == null:
        return false
    var arr = Game.inventory_data.items.get("noa_active_blessings", [])
    if arr is Array:
        for b in arr:
            if b is Dictionary and str(b.get("type", "")) == "might":
                return true
    return false

func _apply_might_weapon_dmg(base_amt: int) -> int:
    if _has_might_blessing_weapon():
        return maxi(1, int(round(float(base_amt) * 1.15)))
    return base_amt

@onready var melee_animation: AnimationPlayer = %MeleeAnimation
@onready var hitbox: Hitbox = $Hitbox
@onready var sprite_2d: Sprite2D = $Sprite2D


var damage: Damage
var _is_full_charge_slash: bool = false
var _full_charge_dir: Vector2 = Vector2.RIGHT
var _full_charge_hit_ids: Array[int] = []
var _full_charge_healed_this_swing: bool = false

func attack(weapon) -> void :
    sprite_2d.flip_h = false
    var dir: Vector2 = MobileInput.get_mobile_melee_direction(get_parent())
    if dir == Vector2.ZERO:
        dir = (get_global_mouse_position() - global_position).normalized()
    look_at(global_position + dir)
    if dir.x > 0:
        scale = Vector2(1, 1)
    else:
        scale = Vector2(1, -1)
    match weapon:
        "Sword":

            damage = Damage.new()
            _assign_player_damage_source(damage, self)
            damage.origin = Damage.Origin.WEAPON
            hitbox.damage = damage
            damage.amount = _apply_might_weapon_dmg(20)
            damage.damage_type = Damage.DamageType.MELEE
            damage.knockback = 200.0
            damage.direction = dir
            damage.cri_rate = 1.0 if Game.player_skill.is_power_of_maou_on else 0.1
            melee_animation.play("attack1")
            SoundManager.play_sfx("SwordNormal")
        "Katana":
            var k_lv: int = maxi(1, int(Game.inventory_data.items.get("katana_level", 1)))
            for blessing in Game.inventory_data.items.get("noa_active_blessings", []):
                if blessing is Dictionary and str(blessing.get("type", "")) == "might":
                    k_lv += 1
                    break
            var k_bonus: int = (k_lv - 1) * 12
            damage = Damage.new()
            _assign_player_damage_source(damage, self)
            damage.origin = Damage.Origin.WEAPON
            hitbox.damage = damage
            damage.amount = _apply_might_weapon_dmg(40 + k_bonus)
            damage.damage_type = Damage.DamageType.MELEE
            damage.knockback = 300.0
            damage.direction = dir
            damage.cri_rate = 1.0 if Game.player_skill.is_power_of_maou_on else 0.1
            melee_animation.play("katana_attack")
            SoundManager.play_sfx("SwordNormal")




func play_charge_start():
    pass

func play_charge_loop():
    rotation = 0
    scale = Vector2(1, 1)
    melee_animation.play("charge_loop")


func play_weak_slash_attack():
    sprite_2d.flip_h = get_parent().sprite_2d.flip_h
    var dir: Vector2 = MobileInput.get_mobile_melee_direction(get_parent())
    if dir == Vector2.ZERO:
        dir = (get_global_mouse_position() - global_position).normalized()
    damage = Damage.new()
    _assign_player_damage_source(damage, self)
    damage.origin = Damage.Origin.WEAPON
    hitbox.damage = damage
    var k_lv_w: int = maxi(1, int(Game.inventory_data.items.get("katana_level", 1)))
    for blessing in Game.inventory_data.items.get("noa_active_blessings", []):
        if blessing is Dictionary and str(blessing.get("type", "")) == "might":
            k_lv_w += 1
            break
    var k_bonus_w : int = (k_lv_w - 1) * 16 if Game.weapon_current_stats.quick_slot_5 == "Katana" else 0
    damage.amount = _apply_might_weapon_dmg(70 + k_bonus_w)
    damage.damage_type = Damage.DamageType.MELEE
    damage.knockback = 400.0
    damage.direction = dir
    damage.cri_rate = 1.0 if Game.player_skill.is_power_of_maou_on else 0.1
    melee_animation.play("charge_skill_weak")
    var player = get_parent()
    Game.effect_manager.spawn_roll_smoke_effect(player.global_position, player.sprite_2d.flip_h)
    SoundManager.play_sfx("SwordSlash")



func play_slash_attack(is_in_time_stop: bool):
    sprite_2d.flip_h = get_parent().sprite_2d.flip_h
    var dir: Vector2 = MobileInput.get_mobile_melee_direction(get_parent())
    if dir == Vector2.ZERO:
        dir = (get_global_mouse_position() - global_position).normalized()
    damage = Damage.new()
    _assign_player_damage_source(damage, self)
    damage.origin = Damage.Origin.WEAPON
    hitbox.damage = damage
    var k_lv_s: int = maxi(1, int(Game.inventory_data.items.get("katana_level", 1)))
    for blessing in Game.inventory_data.items.get("noa_active_blessings", []):
        if blessing is Dictionary and str(blessing.get("type", "")) == "might":
            k_lv_s += 1
            break
    var k_bonus_s : int = (k_lv_s - 1) * 20 if Game.weapon_current_stats.quick_slot_5 == "Katana" else 0
    damage.amount = _apply_might_weapon_dmg(100 + k_bonus_s)
    damage.damage_type = Damage.DamageType.MELEE
    damage.knockback = 400.0
    damage.direction = dir
    damage.cri_rate = 1.0 if Game.player_skill.is_power_of_maou_on else 0.1
    if is_in_time_stop:
        melee_animation.play("charge_skill_short")
    else:
        melee_animation.play("charge_skill")
    var player = get_parent()
    Game.effect_manager.spawn_roll_smoke_effect(player.global_position, player.sprite_2d.flip_h)
    SoundManager.play_sfx("CharSlash")
    _is_full_charge_slash = true
    _full_charge_dir = dir.normalized() if dir != Vector2.ZERO else Vector2.RIGHT
    _full_charge_hit_ids.clear()
    _full_charge_healed_this_swing = false
    if Game != null and Game.weapon_current_stats.quick_slot_5 == "Katana" and Game.katana_core_module != "":
        _trigger_katana_full_charge_release(Game.katana_core_module, _full_charge_dir)


func stop():
    _is_full_charge_slash = false
    _full_charge_hit_ids.clear()
    _full_charge_healed_this_swing = false
    melee_animation.stop()
    get_parent().is_in_slash_protection = false
    $Hitbox / CollisionShape2D.set_deferred("disabled", true)
    $Hitbox / CollisionShape2D_Skill.set_deferred("disabled", true)
    $Hitbox / CollisionShape2D_Weak_Skill.set_deferred("disabled", true)
    rotation = 0
    scale = Vector2.ONE
    sprite_2d.flip_h = false
    hitbox.damage = null
    hide()
func _get_katana_core_level(core_id: String) -> int:
    if Game == null or Game.inventory_data == null or core_id == "":
        return 1
    return maxi(1, int(Game.inventory_data.items.get(core_id, 1)))

func _get_katana_level() -> int:
    if Game == null or Game.inventory_data == null:
        return 1
    return maxi(1, int(Game.inventory_data.items.get("katana_level", 1)))

func _resolve_enemy_from_hurtbox(target_area: Area2D) -> Node2D:
    if target_area == null or not is_instance_valid(target_area):
        return null
    var p := target_area.get_parent() as Node2D
    if p != null and p.is_in_group("enemies"):
        return p
    if target_area.owner is Node2D and (target_area.owner as Node2D).is_in_group("enemies"):
        return target_area.owner as Node2D
    return p

func _deal_katana_core_damage(enemy: Node2D, amount: int, kb_dir: Vector2 = Vector2.ZERO, kb_force: float = 0.0) -> void:
    if enemy == null or not is_instance_valid(enemy):
        return
    var hb := enemy.get_node_or_null("Hurtbox") as Hurtbox
    if hb == null:
        hb = enemy.find_child("Hurtbox", true, false) as Hurtbox
    if hb != null:
        var dmg := Damage.new()
        _assign_player_damage_source(dmg, self)
        dmg.origin = Damage.Origin.CORE
        dmg.amount = maxi(1, _apply_might_weapon_dmg(amount))
        dmg.damage_type = Damage.DamageType.MELEE
        dmg.knockback = kb_force
        dmg.direction = kb_dir
        dmg.cri_rate = 1.0 if (Game != null and Game.player_skill != null and Game.player_skill.is_power_of_maou_on) else 0.1
        hb.receive_hit(dmg)
    elif enemy.has_method("take_damage"):
        enemy.take_damage(maxi(1, _apply_might_weapon_dmg(amount)))

func _spawn_katana_ring_vfx(world_pos: Vector2, radius: float, col: Color, dur: float = 0.35) -> void:
    var root := get_tree().current_scene
    if root == null:
        return
    var ring := Line2D.new()
    ring.width = 4.5
    ring.default_color = col
    ring.closed = true
    ring.top_level = true
    ring.global_position = world_pos
    var pts := PackedVector2Array()
    for i in range(24):
        var a: float = (TAU * float(i)) / 24.0
        pts.append(Vector2(cos(a), sin(a)) * radius)
    ring.points = pts
    root.add_child(ring)
    var tw := ring.create_tween()
    tw.set_parallel(true)
    tw.tween_property(ring, "scale", Vector2(1.22, 1.22), dur)
    tw.tween_property(ring, "modulate:a", 0.0, dur)
    tw.chain().tween_callback(ring.queue_free)

func _spawn_katana_beam_vfx(from_pos: Vector2, to_pos: Vector2, col: Color, w: float = 14.0, dur: float = 0.28) -> void:
    var root := get_tree().current_scene
    if root == null:
        return
    var line := Line2D.new()
    line.width = w
    line.default_color = col
    line.top_level = true
    line.points = PackedVector2Array([from_pos, to_pos])
    root.add_child(line)
    var tw := line.create_tween()
    tw.set_parallel(true)
    tw.tween_property(line, "width", 1.0, dur)
    tw.tween_property(line, "modulate:a", 0.0, dur)
    tw.chain().tween_callback(line.queue_free)

func _freeze_enemy_temporarily(enemy: Node2D, duration: float, tint_col: Color, end_burst_dmg: int = 0) -> void:
    if enemy == null or not is_instance_valid(enemy):
        return
    if enemy.has_meta("_katana_frozen") and bool(enemy.get_meta("_katana_frozen")):
        return
    enemy.set_meta("_katana_frozen", true)
    var prev_mode := enemy.process_mode
    var prev_mod := enemy.modulate
    enemy.process_mode = Node.PROCESS_MODE_DISABLED
    enemy.modulate = tint_col
    var t := get_tree().create_timer(duration, false)
    t.timeout.connect(func() -> void:
        if is_instance_valid(enemy):
            enemy.process_mode = prev_mode
            enemy.modulate = prev_mod
            enemy.set_meta("_katana_frozen", false)
            if end_burst_dmg > 0:
                _spawn_katana_ring_vfx(enemy.global_position, 44.0, tint_col, 0.25)
                _deal_katana_core_damage(enemy, end_burst_dmg)
    )

func _trigger_katana_full_charge_release(core_id: String, dir: Vector2) -> void:
    var player := get_parent() as Node2D
    if player == null or not is_instance_valid(player):
        return
    var origin := player.global_position
    var k_lv := _get_katana_level()
    var c_lv := _get_katana_core_level(core_id)
    var enemies := get_tree().get_nodes_in_group("enemies")

    match core_id:
        "law_of_time_order":
            # Temporal Severance: Segel jam ungu-emas saat full charge dilepas
            _spawn_katana_ring_vfx(origin + dir * 55.0, 125.0, Color(0.78, 0.48, 1.0, 0.95), 0.45)
        "red_chain":
            # Crimson Lash Pull: Rantai merah 340px menarik musuh ke depan tebasan
            var reach: float = 340.0
            var end_pt := origin + dir * reach
            _spawn_katana_beam_vfx(origin, end_pt, Color(1.0, 0.18, 0.22, 0.95), 10.0, 0.30)
            var chain_dmg: int = 120 + (c_lv - 1) * 22 + (k_lv - 1) * 10
            for e in enemies:
                if e is Node2D and is_instance_valid(e):
                    var rel: Vector2 = e.global_position - origin
                    var along: float = rel.dot(dir)
                    var perp: float = absf(rel.cross(dir))
                    if along >= 10.0 and along <= reach and perp <= 72.0:
                        e.global_position = e.global_position.lerp(origin + dir * 48.0, 0.72)
                        _deal_katana_core_damage(e, chain_dmg, -dir, 140.0)
        "golem_core":
            # Tectonic Cleave: 3 pilar granit beruntun di jalur tebasan
            var pillar_dmg: int = 85 + (c_lv - 1) * 18 + (k_lv - 1) * 12
            for step in range(1, 4):
                var p_pos := origin + dir * (float(step) * 75.0)
                _spawn_katana_ring_vfx(p_pos, 64.0, Color(0.86, 0.66, 0.36, 0.95), 0.38)
                for e in enemies:
                    if e is Node2D and is_instance_valid(e) and e.global_position.distance_to(p_pos) <= 72.0:
                        _deal_katana_core_damage(e, pillar_dmg, dir, 320.0)
                        _freeze_enemy_temporarily(e, 0.8, Color(0.95, 0.78, 0.48, 1.0), 0)
        "abyssal_sovereign":
            # Eclipse Singularity: Lubang hitam di ujung tebasan menyedot musuh 1.4s lalu meledak
            var hole_pos := origin + dir * 130.0
            _spawn_katana_ring_vfx(hole_pos, 155.0, Color(0.45, 0.15, 0.78, 0.95), 0.75)
            var void_dmg: int = 110 + (c_lv - 1) * 22 + (k_lv - 1) * 14
            for e in enemies:
                if e is Node2D and is_instance_valid(e) and e.global_position.distance_to(hole_pos) <= 155.0:
                    e.global_position = e.global_position.lerp(hole_pos, 0.65)
            var t := get_tree().create_timer(0.65, false)
            t.timeout.connect(func() -> void:
                if not is_inside_valid_tree():
                    return
                _spawn_katana_ring_vfx(hole_pos, 135.0, Color(0.75, 0.30, 1.0, 1.0), 0.35)
                for e2 in get_tree().get_nodes_in_group("enemies"):
                    if e2 is Node2D and is_instance_valid(e2) and e2.global_position.distance_to(hole_pos) <= 145.0:
                        _deal_katana_core_damage(e2, void_dmg, (e2.global_position - hole_pos).normalized(), 260.0)
            )
        "gilded_surge":
            # Golden Harvest Arc: Kipas 5 bilah emas ke depan
            var blade_dmg: int = 36 + (c_lv - 1) * 9 + (k_lv - 1) * 8
            for idx in range(-2, 3):
                var ang := float(idx) * 0.18
                var b_dir := dir.rotated(ang)
                var b_end := origin + b_dir * 320.0
                _spawn_katana_beam_vfx(origin, b_end, Color(1.0, 0.85, 0.22, 0.95), 7.0, 0.26)
                for e in enemies:
                    if e is Node2D and is_instance_valid(e):
                        var rel: Vector2 = e.global_position - origin
                        var along: float = rel.dot(b_dir)
                        var perp: float = absf(rel.cross(b_dir))
                        if along >= 8.0 and along <= 320.0 and perp <= 34.0:
                            _deal_katana_core_damage(e, blade_dmg, b_dir, 140.0)
        "crimson_eclipse":
            # Blood Moon Dance: 3 gelombang sabit merah 360 derajat
            var slash_dmg: int = 62 + (c_lv - 1) * 14 + (k_lv - 1) * 10
            for wave_i in range(3):
                var r_sz: float = 110.0 + float(wave_i) * 28.0
                _spawn_katana_ring_vfx(origin, r_sz, Color(1.0, 0.14, 0.34, 0.95), 0.32 + float(wave_i) * 0.08)
            for e in enemies:
                if e is Node2D and is_instance_valid(e) and e.global_position.distance_to(origin) <= 165.0:
                    _deal_katana_core_damage(e, slash_dmg, (e.global_position - origin).normalized(), 210.0)
        "seraphic_rail":
            # Judgment Horizon Beam: Laser suci 620px menembus seluruh musuh segaris
            var beam_len: float = 620.0
            var beam_end := origin + dir * beam_len
            _spawn_katana_beam_vfx(origin, beam_end, Color(1.0, 0.95, 0.65, 1.0), 22.0, 0.36)
            var rail_dmg: int = 145 + (c_lv - 1) * 28 + (k_lv - 1) * 18
            for e in enemies:
                if e is Node2D and is_instance_valid(e):
                    var rel: Vector2 = e.global_position - origin
                    var along: float = rel.dot(dir)
                    var perp: float = absf(rel.cross(dir))
                    if along >= 0.0 and along <= beam_len and perp <= 46.0:
                        _deal_katana_core_damage(e, rail_dmg, dir, 260.0)
        "bone_reaper":
            # Bone Whirl: putaran pedang tulang 360 derajat
            var bw_dmg: int = 60 + (c_lv - 1) * 14 + (k_lv - 1) * 10
            _spawn_katana_ring_vfx(origin, 150.0, Color(0.93, 0.90, 0.78, 0.95), 0.40)
            _spawn_katana_ring_vfx(origin, 105.0, Color(0.75, 0.70, 0.60, 0.95), 0.30)
            for e in enemies:
                if e is Node2D and is_instance_valid(e) and e.global_position.distance_to(origin) <= 150.0:
                    _deal_katana_core_damage(e, bw_dmg, (e.global_position - origin).normalized(), 230.0)
        "warchief_totem":
            # Warchief Bonfire: api unggun di depan tebasan, membakar 3 kali
            var fire_pos := origin + dir * 110.0
            var fire_dmg: int = 30 + (c_lv - 1) * 8 + (k_lv - 1) * 6
            for tick_i in range(3):
                var tm := get_tree().create_timer(float(tick_i) * 0.8 + 0.01, false)
                tm.timeout.connect(func() -> void:
                    if not is_inside_tree():
                        return
                    _spawn_katana_ring_vfx(fire_pos, 110.0, Color(1.0, 0.52, 0.12, 0.95), 0.5)
                    for e3 in get_tree().get_nodes_in_group("enemies"):
                        if e3 is Node2D and is_instance_valid(e3) and e3.global_position.distance_to(fire_pos) <= 110.0:
                            _deal_katana_core_damage(e3, fire_dmg, (e3.global_position - fire_pos).normalized(), 60.0)
                )
        "soul_lantern":
            # Soul Barrage: 5 bola jiwa ke 5 musuh terdekat
            var soul_dmg: int = 40 + (c_lv - 1) * 10 + (k_lv - 1) * 8
            var near: Array = []
            for e in enemies:
                if e is Node2D and is_instance_valid(e) and e.global_position.distance_to(origin) <= 340.0:
                    near.append(e)
            near.sort_custom(func(x, y): return x.global_position.distance_to(origin) < y.global_position.distance_to(origin))
            for si in range(mini(5, near.size())):
                var s_tgt: Node2D = near[si]
                _spawn_katana_beam_vfx(origin, s_tgt.global_position, Color(0.55, 0.92, 1.0, 0.95), 6.0, 0.28)
                _deal_katana_core_damage(s_tgt, soul_dmg, (s_tgt.global_position - origin).normalized(), 120.0)
        "silver_waltz":
            # Ninefold Lightning Iaido: garis bidik perak + 9 tebasan kilat + ledakan petir Valette
            var lock_pos: Vector2 = origin + dir * 120.0
            var best_along: float = 220.0
            for e in enemies:
                if e is Node2D and is_instance_valid(e):
                    var rel: Vector2 = e.global_position - origin
                    var along: float = rel.dot(dir)
                    var perp: float = absf(rel.cross(dir))
                    if along >= 20.0 and along <= best_along and perp <= 75.0:
                        best_along = along
                        lock_pos = e.global_position
            _spawn_katana_beam_vfx(origin, lock_pos, Color(0.90, 0.96, 1.0, 0.95), 7.0, 0.25)
            _spawn_katana_ring_vfx(lock_pos, 115.0, Color(0.84, 0.92, 1.0, 0.90), 0.42)
            var slash_dmg: int = 55 + (c_lv - 1) * 12 + (k_lv - 1) * 8
            var bolt_dmg: int = 165 + (c_lv - 1) * 32 + (k_lv - 1) * 18
            for si in range(9):
                var tm := get_tree().create_timer(0.04 * float(si) + 0.01, false)
                tm.timeout.connect(func() -> void:
                    if not is_inside_tree():
                        return
                    var ang: float = randf() * PI
                    var s_dir := Vector2.RIGHT.rotated(ang)
                    var off := Vector2(randf_range(-42.0, 42.0), randf_range(-42.0, 42.0))
                    var p_mid: Vector2 = lock_pos + off
                    _spawn_katana_beam_vfx(p_mid - s_dir * 85.0, p_mid + s_dir * 85.0, Color(0.95, 0.98, 1.0, 1.0), 6.0, 0.16)
                    for e2 in get_tree().get_nodes_in_group("enemies"):
                        if e2 is Node2D and is_instance_valid(e2) and e2.global_position.distance_to(lock_pos) <= 115.0:
                            _deal_katana_core_damage(e2, slash_dmg, (e2.global_position - lock_pos).normalized(), 70.0)
                )
            var fin_tm := get_tree().create_timer(0.40, false)
            fin_tm.timeout.connect(func() -> void:
                if not is_inside_tree():
                    return
                _spawn_katana_beam_vfx(lock_pos + Vector2(0.0, -320.0), lock_pos, Color(0.75, 0.92, 1.0, 1.0), 16.0, 0.30)
                _spawn_katana_ring_vfx(lock_pos, 165.0, Color(0.80, 0.94, 1.0, 1.0), 0.36)
                for e3 in get_tree().get_nodes_in_group("enemies"):
                    if e3 is Node2D and is_instance_valid(e3) and e3.global_position.distance_to(lock_pos) <= 165.0:
                        _deal_katana_core_damage(e3, bolt_dmg, (e3.global_position - lock_pos).normalized(), 260.0)
                        _freeze_enemy_temporarily(e3, 0.8, Color(0.82, 0.94, 1.0, 1.0), 0)
            )
func is_inside_valid_tree() -> bool:
    return is_inside_tree() and get_tree() != null

func on_katana_full_charge_hit(target_area: Area2D) -> void:
    if not _is_full_charge_slash:
        return
    if Game == null or Game.weapon_current_stats.quick_slot_5 != "Katana":
        return
    var core_id: String = Game.katana_core_module
    if core_id == "":
        return
    var enemy := _resolve_enemy_from_hurtbox(target_area)
    if enemy == null or not is_instance_valid(enemy):
        return
    var eid: int = enemy.get_instance_id()
    if _full_charge_hit_ids.has(eid):
        return
    _full_charge_hit_ids.append(eid)

    var player := get_parent() as Node2D
    var k_lv := _get_katana_level()
    var c_lv := _get_katana_core_level(core_id)

    match core_id:
        "law_of_time_order":
            # Time Stop singkat (1.6s + 0.15s/lv) + ledakan temporal saat berakhir
            var stop_dur: float = 1.6 + float(c_lv - 1) * 0.15
            var burst_dmg: int = 65 + (c_lv - 1) * 18 + (k_lv - 1) * 12
            _spawn_katana_ring_vfx(enemy.global_position, 52.0, Color(0.84, 0.52, 1.0, 1.0), 0.40)
            _freeze_enemy_temporarily(enemy, stop_dur, Color(0.75, 0.45, 1.0, 1.0), burst_dmg)
        "tempest_arc":
            # Thunderclap Flash: Petir sian memantul hingga 5 musuh + speed surge singkat
            var arc_dmg: int = 58 + (c_lv - 1) * 14 + (k_lv - 1) * 10
            var visited: Array[int] = [eid]
            var curr_pos := enemy.global_position
            _spawn_katana_ring_vfx(curr_pos, 42.0, Color(0.35, 0.92, 1.0, 1.0), 0.25)
            for _bounce in range(5):
                var best_e: Node2D = null
                var best_d: float = 240.0
                for cand in get_tree().get_nodes_in_group("enemies"):
                    if cand is Node2D and is_instance_valid(cand) and not visited.has(cand.get_instance_id()):
                        var d := curr_pos.distance_to(cand.global_position)
                        if d < best_d:
                            best_d = d
                            best_e = cand
                if best_e == null:
                    break
                visited.append(best_e.get_instance_id())
                _spawn_katana_beam_vfx(curr_pos, best_e.global_position, Color(0.35, 0.95, 1.0, 0.95), 6.0, 0.22)
                _deal_katana_core_damage(best_e, arc_dmg, (best_e.global_position - curr_pos).normalized(), 120.0)
                curr_pos = best_e.global_position
        "vital_ward":
            # Emerald Siphon Slash: Gelombang hijau + heal +1 HP jika kena >= 2 musuh atau Boss
            var is_boss: bool = ("max_health" in enemy and int(enemy.max_health) >= 500)
            if player != null and is_instance_valid(player):
                _spawn_katana_ring_vfx(player.global_position, 130.0, Color(0.35, 1.0, 0.62, 0.95), 0.32)
            if not _full_charge_healed_this_swing and (_full_charge_hit_ids.size() >= 2 or is_boss):
                _full_charge_healed_this_swing = true
                if Game.player_stats != null and Game.player_stats.health < Game.player_stats.max_health:
                    Game.player_stats.health += 1
        "gilded_surge":
            # Bonus koin +25 (+5/lv) per musuh tertebas
            var bonus_coins: int = 25 + (c_lv - 1) * 5
            if Game.inventory_data != null and "coins" in Game.inventory_data:
                Game.inventory_data.coins += bonus_coins
        "crimson_eclipse":
            # Delayed bleed slash pada musuh tertebas
            var bleed_dmg: int = 28 + c_lv * 6 + k_lv * 4
            var t := get_tree().create_timer(0.45, false)
            t.timeout.connect(func() -> void:
                if is_instance_valid(enemy):
                    _spawn_katana_ring_vfx(enemy.global_position, 38.0, Color(1.0, 0.16, 0.32, 0.95), 0.22)
                    _deal_katana_core_damage(enemy, bleed_dmg)
            )
        "silver_waltz":
            # Tarik ringan musuh tertebas ke titik kombo 9 tebasan + tanda petir
            var pull_target: Vector2 = (player.global_position + Vector2.RIGHT.rotated(player.rotation) * 120.0) if (player != null and is_instance_valid(player)) else enemy.global_position
            enemy.global_position = enemy.global_position.lerp(pull_target, 0.45)
            _spawn_katana_ring_vfx(enemy.global_position, 46.0, Color(0.88, 0.95, 1.0, 0.95), 0.25)
        "frost_monolith":
            # Glacial Horizon: Bekukan musuh 2.0s & pecahkan serpihan es ke sekitar
            var shard_dmg: int = 44 + (c_lv - 1) * 10 + (k_lv - 1) * 8
            _spawn_katana_ring_vfx(enemy.global_position, 56.0, Color(0.50, 0.88, 1.0, 1.0), 0.35)
            _freeze_enemy_temporarily(enemy, 2.0, Color(0.55, 0.88, 1.0, 1.0), 0)
            for other in get_tree().get_nodes_in_group("enemies"):
                if other is Node2D and is_instance_valid(other) and other != enemy and other.global_position.distance_to(enemy.global_position) <= 135.0:
                    _spawn_katana_beam_vfx(enemy.global_position, other.global_position, Color(0.65, 0.94, 1.0, 0.9), 5.0, 0.22)
                    _deal_katana_core_damage(other, shard_dmg, (other.global_position - enemy.global_position).normalized(), 150.0)