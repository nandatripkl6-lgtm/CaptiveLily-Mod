extends Level

signal endless_milestone_reward_selected(reward_id: String)

const WAVE_TIER_1 := [
    "res://enemies/bat.tscn",
    "res://enemies/rat.tscn",
    "res://enemies/spider.tscn",
    "res://enemies/skeleton.tscn",
    "res://enemies/undead.tscn",
    "res://enemies/goblin.tscn",
]

const WAVE_TIER_2 := [
    "res://enemies/viper.tscn",
    "res://enemies/orc.tscn",
    "res://enemies/orc_warrior.tscn",
    "res://enemies/assassin.tscn",
    "res://enemies/pot.tscn",
]

const WAVE_TIER_3 := [
    "res://enemies/moose.tscn",
    "res://enemies/demon.tscn",
    "res://enemies/demon_lava.tscn",
]

const BOSS_POOL := [
    "res://enemies/stone_golem.tscn",
    "res://enemies/elemental_boss.tscn",
    "res://enemies/sword_skeleton.tscn",
    "res://enemies/orc_mage.tscn",
    "res://enemies/mage_skeleton.tscn",
    "res://enemies/1_st.tscn",
    "res://enemies/moose.tscn",
    "res://enemies/demon.tscn",
    "res://enemies/demon_lava.tscn",
    "res://enemies/pot.tscn",
    "res://enemies/viper.tscn",
    "valette",
    "red_valkyrie",
    "evelyn",
]

const ARENA_MIN := Vector2(-460.0, -230.0)
const ARENA_MAX := Vector2(460.0, 330.0)

const SUI_PORTRAIT_DEFAULT := "res://resources/illustration/Sui/Sui_01.png"
const SUI_PORTRAIT_SMILE := "res://resources/illustration/Sui/Sui_03.png"
const SUI_INTRO_LINES := [
    {
        "portrait": SUI_PORTRAIT_DEFAULT,
        "text": "Kau sudah berhasil menuntaskan semuanya, ya, Rudo. Kerja bagus."
    },
    {
        "portrait": SUI_PORTRAIT_SMILE,
        "text": "Kalau kau masih belum puas dan ingin menguji sejauh mana batas kemampuanmu... arena ini selalu terbuka untukmu."
    },
    {
        "portrait": SUI_PORTRAIT_DEFAULT,
        "text": "Tenang saja. Setiap kali kau berhasil menumbangkan bos, aku akan menunggumu di toko untuk memperkuat senjatamu."
    }
]

var current_wave: int = 0
var total_kills: int = 0
var best_wave: int = 0
var active_enemies: Array[Node] = []
var wave_in_progress: bool = false
var is_game_over: bool = false
var _cached_item_get_info_scene: PackedScene = null
var spawn_points: Array[Vector2] = []
var boss_heart_rolled_ids: Dictionary = {}
var red_valkyrie_ref: Node = null
var red_chain_dropped: bool = false
var red_chain_cooldown: float = 0.0
var valette_boss_ref: Node = null
var valette_katana_dropped: bool = false
var evelyn_boss_ref: Node = null
var evelyn_loot_dropped: bool = false
var stone_golem_boss_ref: Node = null
var golem_core_dropped: bool = false
var tempest_arc_dropped: bool = false
var abyssal_sovereign_dropped: bool = false
var elemental_boss_ref: Node = null
var first_boss_ref: Node = null
var sword_skeleton_boss_ref: Node = null
var orc_mage_boss_ref: Node = null
var mage_skeleton_boss_ref: Node = null
var bone_reaper_dropped: bool = false
var warchief_totem_dropped: bool = false
var soul_lantern_dropped: bool = false
var silver_waltz_dropped: bool = false
var core_boss_refs: Dictionary = {}
var core_boss_dropped: Dictionary = {}
var checkpoint_wave: int = 0
var max_active_mobs_cap: int = 14

var hud_layer: CanvasLayer
var wave_label: Label
var detail_label: Label
var banner_label: Label
var game_over_panel: PanelContainer

func _ready() -> void:
    super()
    Game.is_endless_mode = true
    Game.is_in_battle = true
    Game.is_in_story = false
    Game.pause = false

    for gate_path in ["Room/FightingRoomGate", "Room/FightingRoomGate2"]:
        var gate := get_node_or_null(gate_path)
        if gate != null:
            gate.set("is_opened", false)

    var save_info: Dictionary = Config.load_save_info()
    best_wave = int(save_info.get("EndlessBestWave", 0))

    var saved_cp_wave := int(save_info.get("EndlessCheckpointWave", 0))
    var _snapshot_restored: bool = false
    if saved_cp_wave >= 5 and Game.endless_wave <= 1:
        checkpoint_wave = saved_cp_wave
        current_wave = saved_cp_wave
        Game.endless_wave = saved_cp_wave
        total_kills = int(save_info.get("EndlessCheckpointKills", total_kills))
        var cp_katana := int(save_info.get("EndlessCheckpointKatana", 0))
        var cp_ktn_core := str(save_info.get("EndlessCheckpointKatanaCore", ""))
        if cp_ktn_core != "":
            Game.set_katana_core_module(cp_ktn_core)
        if cp_katana > int(Game.inventory_data.items.get("katana_level", 0)):
            Game.inventory_data.items["katana_level"] = cp_katana
        var cp_rc := int(save_info.get("EndlessCheckpointRedChain", 0))
        if cp_rc > int(Game.inventory_data.items.get("red_chain", 0)):
            Game.inventory_data.items["red_chain"] = cp_rc
        var cp_lot := int(save_info.get("EndlessCheckpointLawOfTime", 0))
        if cp_lot > int(Game.inventory_data.items.get("law_of_time_order", 0)):
            Game.inventory_data.items["law_of_time_order"] = cp_lot
            Game.unlock_core_module("law_of_time_order", true)
        var cp_gc := int(save_info.get("EndlessCheckpointGolemCore", 0))
        if cp_gc > int(Game.inventory_data.items.get("golem_core", 0)):
            Game.inventory_data.items["golem_core"] = cp_gc
            Game.unlock_core_module("golem_core", true)
        var cp_ta := int(save_info.get("EndlessCheckpointTempestArc", 0))
        if cp_ta > int(Game.inventory_data.items.get("tempest_arc", 0)):
            Game.inventory_data.items["tempest_arc"] = cp_ta
            Game.unlock_core_module("tempest_arc", true)
        var cp_ab := int(save_info.get("EndlessCheckpointAbyssalSovereign", 0))
        if cp_ab > int(Game.inventory_data.items.get("abyssal_sovereign", 0)):
            Game.inventory_data.items["abyssal_sovereign"] = cp_ab
            Game.unlock_core_module("abyssal_sovereign", true)
        for extra_pair in [
            ["EndlessCheckpointVitalWard", "vital_ward"],
            ["EndlessCheckpointGildedSurge", "gilded_surge"],
            ["EndlessCheckpointCrimsonEclipse", "crimson_eclipse"],
            ["EndlessCheckpointFrostMonolith", "frost_monolith"],
            ["EndlessCheckpointSeraphicRail", "seraphic_rail"],
            ["EndlessCheckpointBoneReaper", "bone_reaper"],
            ["EndlessCheckpointWarchiefTotem", "warchief_totem"],
            ["EndlessCheckpointSoulLantern", "soul_lantern"],
            ["EndlessCheckpointSilverWaltz", "silver_waltz"],
        ]:
            var cp_v := int(save_info.get(extra_pair[0], 0))
            if cp_v > int(Game.inventory_data.items.get(extra_pair[1], 0)):
                Game.inventory_data.items[extra_pair[1]] = cp_v
                Game.unlock_core_module(extra_pair[1], true)
        var cp_eq := str(save_info.get("EndlessCheckpointEquippedCore", ""))
        if cp_eq != "":
            var _restored_cores: Array[String] = []
            for _part in cp_eq.split(","):
                var _sid := str(_part).strip_edges()
                if _sid != "" and not _restored_cores.has(_sid):
                    _restored_cores.append(_sid)
            if _restored_cores.size() > 2:
                _restored_cores = _restored_cores.slice(_restored_cores.size() - 2)
            Game.set_meta("equipped_core_modules", _restored_cores)
            for _rc in _restored_cores:
                Game.equip_core_module(_rc)
            if not _restored_cores.is_empty() and is_instance_valid(player) and "core_module_slot" in player:
                player.core_module_slot = _restored_cores[_restored_cores.size() - 1]
        _snapshot_restored = _restore_endless_checkpoint_snapshot(save_info)
    else:
        current_wave = Game.endless_wave
    total_kills = Game.endless_kills

    if current_wave <= 1 and checkpoint_wave < 5:
        _setup_endless_loadout()
    else:
        Game.weapon_current_stats.update_stats()
        if not _snapshot_restored:
            Game.weapon_current_stats.full_reload_all_weapons()
            Game.weapon_current_stats.update_stats()

    _collect_valid_spawn_points()
    _build_endless_hud()

    SoundManager.play_bgm(load("res://sound/bgm/bgm_battleroom.ogg"))

    if not is_game_over and is_inside_tree():
        _start_next_wave()

func _show_sui_welcome_intro() -> void:
    Game.is_in_story = true

    var intro_layer := CanvasLayer.new()
    intro_layer.layer = 30
    add_child(intro_layer)

    var root_ctrl := Control.new()
    root_ctrl.anchor_right = 1.0
    root_ctrl.anchor_bottom = 1.0
    root_ctrl.mouse_filter = Control.MOUSE_FILTER_STOP
    intro_layer.add_child(root_ctrl)

    var dimmer := ColorRect.new()
    dimmer.anchor_right = 1.0
    dimmer.anchor_bottom = 1.0
    dimmer.color = Color(0.0, 0.0, 0.0, 0.28)
    dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root_ctrl.add_child(dimmer)

    var portrait := TextureRect.new()
    portrait.anchor_left = -0.14
    portrait.anchor_right = 0.58
    portrait.anchor_top = -0.16
    portrait.anchor_bottom = 1.48
    portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    portrait.flip_h = true
    portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root_ctrl.add_child(portrait)

    var name_panel := PanelContainer.new()
    name_panel.anchor_left = 0.31
    name_panel.anchor_right = 0.41
    name_panel.anchor_top = 0.655
    name_panel.anchor_bottom = 0.725
    name_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var name_style := StyleBoxFlat.new()
    name_style.bg_color = Color(0.0, 0.0, 0.0, 0.58)
    name_style.content_margin_left = 14
    name_style.content_margin_right = 14
    name_style.content_margin_top = 4
    name_style.content_margin_bottom = 4
    name_panel.add_theme_stylebox_override("panel", name_style)
    root_ctrl.add_child(name_panel)

    var name_lbl := Label.new()
    name_lbl.text = "Sui"
    name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    name_lbl.add_theme_font_size_override("font_size", 21)
    name_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
    name_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
    name_lbl.add_theme_constant_override("outline_size", 3)
    name_panel.add_child(name_lbl)

    var dialog_panel := PanelContainer.new()
    dialog_panel.anchor_left = 0.31
    dialog_panel.anchor_right = 0.76
    dialog_panel.anchor_top = 0.735
    dialog_panel.anchor_bottom = 0.935
    dialog_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var box_style := StyleBoxFlat.new()
    box_style.bg_color = Color(0.0, 0.0, 0.0, 0.58)
    box_style.content_margin_left = 20
    box_style.content_margin_right = 28
    box_style.content_margin_top = 14
    box_style.content_margin_bottom = 18
    dialog_panel.add_theme_stylebox_override("panel", box_style)
    root_ctrl.add_child(dialog_panel)

    var msg_lbl := Label.new()
    msg_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    msg_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    msg_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
    msg_lbl.add_theme_font_size_override("font_size", 20)
    msg_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
    msg_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
    msg_lbl.add_theme_constant_override("outline_size", 3)
    dialog_panel.add_child(msg_lbl)

    var next_arrow := Label.new()
    next_arrow.text = ""
    next_arrow.anchor_left = 0.725
    next_arrow.anchor_right = 0.755
    next_arrow.anchor_top = 0.88
    next_arrow.anchor_bottom = 0.93
    next_arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    next_arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    next_arrow.add_theme_font_size_override("font_size", 16)
    next_arrow.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
    next_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root_ctrl.add_child(next_arrow)

    var pulse := create_tween().set_loops()
    pulse.tween_property(next_arrow, "modulate:a", 0.25, 0.55)
    pulse.tween_property(next_arrow, "modulate:a", 1.0, 0.55)

    var state := {"idx": 0, "total_chars": 0, "done": false, "type_tween": null}

    var show_line := func(index: int) -> void:
        var entry: Dictionary = SUI_INTRO_LINES[index]
        var p_path: String = entry["portrait"]
        if ResourceLoader.exists(p_path):
            portrait.texture = load(p_path)
        var line_text: String = entry["text"]
        msg_lbl.text = line_text
        var char_count: int = line_text.length()
        state["total_chars"] = char_count
        msg_lbl.visible_characters = 0
        next_arrow.visible = false
        if state["type_tween"] != null and is_instance_valid(state["type_tween"]):
            state["type_tween"].kill()
        var tw := create_tween()
        state["type_tween"] = tw
        tw.tween_property(msg_lbl, "visible_characters", char_count, maxf(0.25, float(char_count) / 42.0))
        tw.tween_callback(func() -> void:
            next_arrow.visible = true
        )

    show_line.call(0)

    var on_advance := func() -> void:
        if state["done"]:
            return
        var total_c: int = state["total_chars"]
        if msg_lbl.visible_characters < total_c:
            if state["type_tween"] != null and is_instance_valid(state["type_tween"]):
                state["type_tween"].kill()
            msg_lbl.visible_characters = total_c
            next_arrow.visible = true
            return

        SoundManager.play_sfx("CursorMoveA")
        var next_i: int = int(state["idx"]) + 1
        if next_i < SUI_INTRO_LINES.size():
            state["idx"] = next_i
            show_line.call(next_i)
        else:
            state["done"] = true
            if is_instance_valid(pulse):
                pulse.kill()
            intro_layer.queue_free()
            Game.is_in_story = false

    root_ctrl.gui_input.connect(func(ev: InputEvent) -> void:
        if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
            on_advance.call()
        elif ev is InputEventScreenTouch and ev.pressed:
            on_advance.call()
    )

    while not state["done"] and is_inside_tree():
        await get_tree().process_frame

func _setup_endless_loadout() -> void :
    var starter_weapons := ["Revolver", "Sword"]
    for w_name in Game.weapon_current_stats.weapon_data.keys():
        var is_starter: bool = w_name in starter_weapons
        Game.weapon_current_stats.weapon_data[w_name]["is_obtained"] = 1 if is_starter else 0
        if is_starter:
            if Game.weapon_current_stats.maximum_ammo.has(w_name):
                Game.weapon_current_stats.weapon_data[w_name]["remain_ammo"] = Game.weapon_current_stats.maximum_ammo[w_name]
            if Game.weapon_current_stats.weapon_stats.has(w_name) and Game.weapon_current_stats.weapon_stats[w_name].has("magazine_size"):
                Game.weapon_current_stats.weapon_data[w_name]["ammo"] = int(Game.weapon_current_stats.weapon_stats[w_name]["magazine_size"])
        else:
            Game.weapon_current_stats.weapon_data[w_name]["remain_ammo"] = 0
            if Game.weapon_current_stats.weapon_data[w_name].has("ammo"):
                Game.weapon_current_stats.weapon_data[w_name]["ammo"] = 0

    for att_key in Game.weapon_current_stats.attachment_data.keys():
        var arr: Array = Game.weapon_current_stats.attachment_data[att_key]
        if arr.size() >= 1 and int(arr[0]) < 1:
            arr[0] = 1

    Game.weapon_current_stats.quick_slot_1 = "Revolver"
    Game.weapon_current_stats.quick_slot_2 = ""
    Game.weapon_current_stats.quick_slot_3 = ""
    Game.weapon_current_stats.quick_slot_4 = ""
    Game.weapon_current_stats.quick_slot_5 = "Sword"
    Game.weapon_current_stats.update_stats()

    for skill_id in ["body_of_plunder", "matter_creation", "power_of_maou", "eye_of_insight", "blessing_of_the_angel", "law_of_time"]:
        Game.inventory_data.items[skill_id] = 1
    Game.player_skill.full_recharge_all_skill()

    Game.player_stats.max_health = 3
    Game.player_stats.health = 3
    Game.inventory_data.money = maxi(Game.inventory_data.money, 600)

    # Awal permainan: pemain tidak memiliki maupun memakai Core Module sama sekali
    var all_core_ids := ["red_chain", "law_of_time_order", "golem_core", "tempest_arc", "abyssal_sovereign", "vital_ward", "gilded_surge", "bone_reaper", "warchief_totem", "soul_lantern", "silver_waltz", "crimson_eclipse", "frost_monolith", "seraphic_rail"]
    if Game.inventory_data != null and "items" in Game.inventory_data:
        for cid in all_core_ids:
            Game.inventory_data.items[cid] = 0
    if "unlocked_core_modules" in Game:
        Game.unlocked_core_modules.clear()
    Game.set_meta("equipped_core_modules", [])
    Game.equip_core_module("")
    if is_instance_valid(player) and "core_module_slot" in player:
        player.core_module_slot = ""
func _collect_valid_spawn_points() -> void:
    spawn_points.clear()
    var ground := get_node_or_null("TileMap/Ground") as TileMapLayer
    var wall := get_node_or_null("TileMap/Wall") as TileMapLayer
    if ground != null:
        var wall_set := {}
        if wall != null:
            for wc in wall.get_used_cells():
                wall_set[wc] = true

        for cell in ground.get_used_cells():
            if wall_set.has(cell):
                continue
            var blocked_neighbor := false
            for dx in range(-1, 2):
                for dy in range(-1, 2):
                    if wall_set.has(cell + Vector2i(dx, dy)):
                        blocked_neighbor = true
                        break
                if blocked_neighbor:
                    break
            if blocked_neighbor:
                continue
            var world_pos := ground.to_global(ground.map_to_local(cell))
            if world_pos.x >= ARENA_MIN.x and world_pos.x <= ARENA_MAX.x and world_pos.y >= ARENA_MIN.y and world_pos.y <= ARENA_MAX.y:
                spawn_points.append(world_pos)

    if spawn_points.is_empty():
        spawn_points = [
            Vector2(-340, -140), Vector2(340, -140),
            Vector2(-340, 220), Vector2(340, 220),
            Vector2(0, -160), Vector2(0, 240)
        ]

func _build_endless_hud() -> void:
    hud_layer = CanvasLayer.new()
    hud_layer.layer = 20
    add_child(hud_layer)

    var top_box := VBoxContainer.new()
    top_box.anchor_left = 0.5
    top_box.anchor_right = 0.5
    top_box.offset_left = -280
    top_box.offset_right = 280
    top_box.offset_top = 14
    top_box.offset_bottom = 90
    top_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud_layer.add_child(top_box)

    wave_label = Label.new()
    wave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    wave_label.add_theme_font_size_override("font_size", 24)
    wave_label.add_theme_color_override("font_outline_color", Color.BLACK)
    wave_label.add_theme_constant_override("outline_size", 5)
    wave_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    top_box.add_child(wave_label)

    detail_label = Label.new()
    detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    detail_label.add_theme_font_size_override("font_size", 16)
    detail_label.add_theme_color_override("font_color", Color(0.95, 0.9, 0.65))
    detail_label.add_theme_color_override("font_outline_color", Color.BLACK)
    detail_label.add_theme_constant_override("outline_size", 4)
    detail_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    top_box.add_child(detail_label)

    banner_label = Label.new()
    banner_label.anchor_left = 0.5
    banner_label.anchor_right = 0.5
    banner_label.anchor_top = 0.28
    banner_label.anchor_bottom = 0.28
    banner_label.offset_left = -360
    banner_label.offset_right = 360
    banner_label.offset_top = -34
    banner_label.offset_bottom = 34
    banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    banner_label.add_theme_font_size_override("font_size", 30)
    banner_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
    banner_label.add_theme_color_override("font_outline_color", Color.BLACK)
    banner_label.add_theme_constant_override("outline_size", 6)
    banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    banner_label.visible = false
    hud_layer.add_child(banner_label)

func _show_banner(msg: String, duration: float = 2.0) -> void:
    if not is_instance_valid(banner_label):
        return
    banner_label.text = msg
    banner_label.modulate.a = 1.0
    banner_label.visible = true
    var tw := create_tween()
    tw.tween_interval(maxf(0.4, duration - 0.5))
    tw.tween_property(banner_label, "modulate:a", 0.0, 0.5)
    tw.tween_callback(banner_label.hide)

func _process(_delta: float) -> void:
    if is_game_over:
        return
    var alive_now: Array[Node] = []
    for e in active_enemies:
        if is_instance_valid(e) and e.is_in_group("enemies"):
            var st = e.get("stats")
            if st == null or st.health > 0:
                alive_now.append(e)
    if current_wave >= 5 and not red_chain_dropped and red_valkyrie_ref != null:
        if not is_instance_valid(red_valkyrie_ref):
            _drop_red_chain()
        elif red_valkyrie_ref.get_meta("rv_ready", false):
            var rvst = red_valkyrie_ref.get("stats")
            if rvst != null and rvst.health <= 0:
                _drop_red_chain()
    if is_instance_valid(valette_boss_ref):
        var vst = valette_boss_ref.get("stats")
        if not valette_boss_ref.is_in_group("enemies") or (vst != null and vst.health <= 0):
            _drop_valette_katana()
    if is_instance_valid(stone_golem_boss_ref):
        var gst = stone_golem_boss_ref.get("stats")
        if not stone_golem_boss_ref.is_in_group("enemies") or (gst != null and gst.health <= 0):
            _drop_golem_core()
    if is_instance_valid(elemental_boss_ref):
        var ebst = elemental_boss_ref.get("stats")
        if not elemental_boss_ref.is_in_group("enemies") or (ebst != null and ebst.health <= 0):
            _drop_tempest_arc()
    if is_instance_valid(first_boss_ref):
        var fbst = first_boss_ref.get("stats")
        if not first_boss_ref.is_in_group("enemies") or (fbst != null and fbst.health <= 0):
            _drop_abyssal_sovereign()
    if is_instance_valid(sword_skeleton_boss_ref):
        var ssst = sword_skeleton_boss_ref.get("stats")
        if not sword_skeleton_boss_ref.is_in_group("enemies") or (ssst != null and ssst.health <= 0):
            _drop_bone_reaper()
    if is_instance_valid(orc_mage_boss_ref):
        var omst = orc_mage_boss_ref.get("stats")
        if not orc_mage_boss_ref.is_in_group("enemies") or (omst != null and omst.health <= 0):
            _drop_warchief_totem()
    if is_instance_valid(mage_skeleton_boss_ref):
        var msst = mage_skeleton_boss_ref.get("stats")
        if not mage_skeleton_boss_ref.is_in_group("enemies") or (msst != null and msst.health <= 0):
            _drop_soul_lantern()
    for ck in core_boss_refs.keys():
        var cref = core_boss_refs[ck]
        var cst = cref.get("stats") if is_instance_valid(cref) else null
        if not is_instance_valid(cref) or not cref.is_in_group("enemies") or (cst != null and cst.health <= 0):
            _drop_core_boss(str(ck))
    _update_red_chain_auto_attack(_delta)
    if alive_now.size() < active_enemies.size():
        var defeated_cnt: int = active_enemies.size() - alive_now.size()
        for prev_e in active_enemies:
            if prev_e == valette_boss_ref and not alive_now.has(prev_e):
                _drop_valette_katana()
        total_kills += defeated_cnt
        _roll_monster_drops(defeated_cnt)
        Game.endless_kills = total_kills
    active_enemies = alive_now

    _update_hud()

    if wave_in_progress and active_enemies.is_empty():
        wave_in_progress = false
        _on_wave_cleared()

func _update_hud() -> void:
    if is_instance_valid(wave_label):
        wave_label.text = (_em_tr("MODE TANPA BATAS  GELOMBANG %d", "ENDLESS MODE  WAVE %d") % current_wave)
    if is_instance_valid(detail_label):
        detail_label.text = (_em_tr("Musuh Tersisa: %d   |   Eliminasi: %d   |   Rekor: Gelombang %d", "Enemies Left: %d   |   Kills: %d   |   Best: Wave %d") % [active_enemies.size(), total_kills, best_wave])


func _em_is_en() -> bool:
    return str(TranslationServer.get_locale()).to_lower().begins_with("en")

func _em_tr(id_txt: String, en_txt: String) -> String:
    return en_txt if _em_is_en() else id_txt

func _start_next_wave() -> void:
    if is_game_over:
        return
    current_wave += 1
    Game.endless_wave = current_wave
    Game.is_in_battle = true
    if Game.UI and is_instance_valid(Game.UI.boss_hp_bar):
        Game.UI.boss_hp_bar.hide_boss_hp()

    var is_boss_wave := (current_wave % 5 == 0)
    if is_boss_wave:
        _spawn_boss_wave()
    else:
        _show_banner(_em_tr("GELOMBANG %d DIMULAI!", "WAVE %d STARTED!") % current_wave, 1.8)

    var pool: Array = WAVE_TIER_1.duplicate()
    if current_wave >= 7:
        pool.append_array(WAVE_TIER_2)
    if current_wave >= 14:
        pool.append_array(WAVE_TIER_3)

    # Jumlah mob landai di awal wave agar seimbang dengan starter weapon
    var mob_count: int = 1 if current_wave == 1 else (2 if current_wave <= 3 else clampi(1 + int(floor(float(current_wave) * 0.45)), 2, 7))
    if is_boss_wave:
        mob_count = 0
    for i in range(mob_count):
        var scene_path: String = pool.pick_random()
        _spawn_unit(scene_path, false)
    wave_in_progress = true

func _spawn_evelyn_rare_boss() -> void :
    var ev_scene_path := "res://enemies/1_st.tscn"
    if not ResourceLoader.exists(ev_scene_path):
        return
    var packed: PackedScene = load(ev_scene_path) as PackedScene
    if packed == null:
        return
    var boss_unit: Node = packed.instantiate()
    boss_unit.name = "EvelynRareBoss"
    var arena_center: Vector2 = _arena_center_pos()


    var facing_node: CanvasItem = boss_unit.get_node_or_null("Facing") as CanvasItem
    if facing_node != null:
        facing_node.modulate = Color(0.95, 0.45, 1.0, 1.0)
    else:
        boss_unit.modulate = Color(0.95, 0.45, 1.0, 1.0)

    var portrait_tex: Texture2D = null
    var candidate_paths: Array[String] = ["res://characters/sister/sister.png", "res://resources/illustration/Evelyn/Evelyn_01.png", "res://characters/7th/valkyrie7rd_face.png"]
    for p: String in candidate_paths:
        if ResourceLoader.exists(p):
            var loaded_tex: Texture2D = load(p) as Texture2D
            if loaded_tex != null:
                portrait_tex = loaded_tex
                break

    if portrait_tex != null and boss_unit.get_node_or_null("EvelynBadge") == null:
        var badge_holder := Node2D.new()
        badge_holder.name = "EvelynBadge"
        badge_holder.position = Vector2(0, -142)
        badge_holder.z_index = 25
        var frame_bg := Polygon2D.new()
        frame_bg.polygon = PackedVector2Array([Vector2(-24, -24), Vector2(24, -24), Vector2(24, 24), Vector2(-24, 24)])
        frame_bg.color = Color(0.22, 0.05, 0.34, 0.88)
        badge_holder.add_child(frame_bg)
        var portrait_sp := Sprite2D.new()
        portrait_sp.texture = portrait_tex
        var tex_w: float = maxf(1.0, float(portrait_tex.get_width()))
        var tex_h: float = maxf(1.0, float(portrait_tex.get_height()))
        var sc: float = minf(42.0 / tex_w, 42.0 / tex_h)
        portrait_sp.scale = Vector2(sc, sc)
        badge_holder.add_child(portrait_sp)
        var tag_lbl := Label.new()
        tag_lbl.text = "RARE EVELYN"
        tag_lbl.position = Vector2(-42, -46)
        tag_lbl.custom_minimum_size = Vector2(84, 16)
        tag_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        tag_lbl.add_theme_font_size_override("font_size", 11)
        tag_lbl.add_theme_color_override("font_color", Color(1.0, 0.8, 1.0, 1.0))
        tag_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
        tag_lbl.add_theme_constant_override("outline_size", 3)
        badge_holder.add_child(tag_lbl)
        boss_unit.add_child(badge_holder)

    var container: Node = get_node_or_null("Enemies")
    var parent_target: Node = container if container != null else self
    parent_target.add_child(boss_unit)
    boss_unit.global_position = arena_center

    var tier: int = maxi(1, int(current_wave / 10))
    var st: Object = boss_unit.get("stats")
    if st != null:
        var mult: float = 1.65 + float(maxi(0, tier - 1)) * 0.45
        if "max_health" in st:
            st.max_health = int(round(float(st.max_health) * mult))
        if "health" in st:
            st.health = st.max_health
        if "damage" in st:
            st.damage = int(round(float(st.damage) * (1.35 + float(maxi(0, tier - 1)) * 0.25)))

    if boss_unit.has_signal("died"):
        boss_unit.died.connect(_drop_evelyn_rare_loot, CONNECT_ONE_SHOT)
    boss_unit.died.connect(_try_drop_boss_heart_container.bind(boss_unit.global_position), CONNECT_ONE_SHOT)

    _apply_boss_wave_stat_scaling(boss_unit, "evelyn", 2500.0)
    _apply_boss_wave_ai_scaling(boss_unit, "evelyn")
    evelyn_boss_ref = boss_unit
    evelyn_loot_dropped = false
    active_enemies.append(boss_unit)
    _show_banner(_em_tr("RARE BOSS EVELYN (LV.%d) MUNCUL DI LANTAI %d!" % [tier, current_wave], "RARE BOSS EVELYN (LV.%d) APPEARED ON FLOOR %d!" % [tier, current_wave]), 3.0)

const CORE_DROP_CHANCE := {
    "red_chain": 0.25,
    "golem_core": 0.25,
    "tempest_arc": 0.25,
    "abyssal_sovereign": 0.25,
    "bone_reaper": 0.25,
    "warchief_totem": 0.25,
    "soul_lantern": 0.25,
    "silver_waltz": 0.25,
    "vital_ward": 0.25,
    "gilded_surge": 0.25,
    "crimson_eclipse": 0.25,
    "frost_monolith": 0.25,
    "seraphic_rail": 0.25,
    "evelyn": 1.0,
}

func _roll_core_module_drop(core_id: String) -> bool:
    var current_lv: int = 0
    if Game != null and Game.inventory_data != null and "items" in Game.inventory_data:
        current_lv = int(Game.inventory_data.items.get(core_id, 0))
    if current_lv <= 0:
        return true
    return randf() < float(CORE_DROP_CHANCE.get(core_id, 0.25))
# Law of Time Order: core eksklusif Evelyn. Dilempar sendiri tiap Evelyn menjatuhkan core.
const EVELYN_EXCLUSIVE_CORE := "law_of_time_order"
const EVELYN_EXCLUSIVE_CHANCE := 0.10


func _drop_evelyn_rare_loot() -> void :
    var _lot_first_drop: bool = true
    if Game != null:
        if (Game.inventory_data != null and int(Game.inventory_data.items.get("law_of_time_order", 0)) > 0) or Game.unlocked_core_modules.has("law_of_time_order"):
            _lot_first_drop = false
    if evelyn_loot_dropped:
        return
    evelyn_loot_dropped = true

    # Pool 14 Core Module (bobot dihitung otomatis)
    var pool := [
        {"id": "seraphic_rail", "weight": 6, "name_id": "SERAPHIC RAIL", "name_en": "SERAPHIC RAIL"},
        {"id": "abyssal_sovereign", "weight": 8, "name_id": "ABYSSAL SOVEREIGN", "name_en": "ABYSSAL SOVEREIGN"},
        {"id": "crimson_eclipse", "weight": 9, "name_id": "CRIMSON ECLIPSE", "name_en": "CRIMSON ECLIPSE"},
        {"id": "golem_core", "weight": 10, "name_id": "GOLEM CORE", "name_en": "GOLEM CORE"},
        {"id": "frost_monolith", "weight": 10, "name_id": "FROST MONOLITH", "name_en": "FROST MONOLITH"},
        {"id": "tempest_arc", "weight": 11, "name_id": "TEMPEST ARC", "name_en": "TEMPEST ARC"},
        {"id": "vital_ward", "weight": 11, "name_id": "VITAL WARD", "name_en": "VITAL WARD"},
        {"id": "gilded_surge", "weight": 12, "name_id": "GILDED SURGE", "name_en": "GILDED SURGE"},
        {"id": "red_chain", "weight": 18, "name_id": "RANTAI MERAH", "name_en": "RED CHAIN"},
        {"id": "bone_reaper", "weight": 10, "name_id": "BONE REAPER", "name_en": "BONE REAPER"},
        {"id": "warchief_totem", "weight": 10, "name_id": "WARCHIEF TOTEM", "name_en": "WARCHIEF TOTEM"},
        {"id": "soul_lantern", "weight": 10, "name_id": "SOUL LANTERN", "name_en": "SOUL LANTERN"},
        {"id": "silver_waltz", "weight": 10, "name_id": "SILVER WALTZ", "name_en": "SILVER WALTZ"},
    ]
    var total_weight: int = 0
    for entry in pool:
        total_weight += int(entry["weight"])

    var roll: int = randi_range(1, total_weight)
    var acc: int = 0
    var chosen: Dictionary = pool[pool.size() - 1]
    for entry in pool:
        acc += int(entry["weight"])
        if roll <= acc:
            chosen = entry
            break

    var evelyn_cores: Array = [_grant_evelyn_core(chosen, false)]
    # Core kedua: Law of Time Order, eksklusif Evelyn, undian terpisah
    if _lot_first_drop or (randf() < EVELYN_EXCLUSIVE_CHANCE):
        evelyn_cores.append(_grant_evelyn_core({"id": EVELYN_EXCLUSIVE_CORE, "weight": 0, "name_id": "LAW OF TIME ORDER", "name_en": "LAW OF TIME ORDER"}, true))
    _show_evelyn_popups(evelyn_cores)

func _grant_evelyn_core(chosen: Dictionary, is_bonus: bool) -> Dictionary:
    var mod_id: String = str(chosen["id"])
    var prev_lv: int = int(Game.inventory_data.items.get(mod_id, 0))
    var new_lv: int = prev_lv + 1
    Game.inventory_data.items[mod_id] = new_lv
    Game.unlock_core_module(mod_id, true)

    if mod_id == "red_chain":
        red_chain_cooldown = 0.25

    var mod_name_id: String = str(chosen["name_id"])
    var mod_name_en: String = str(chosen["name_en"])
    var ban_id: String
    var ban_en: String
    if is_bonus:
        if new_lv == 1:
            ban_id = "BONUS EKSKLUSIF EVELYN: %s (LV.1)!" % mod_name_id
            ban_en = "EVELYN EXCLUSIVE BONUS: %s (LV.1)!" % mod_name_en
        else:
            ban_id = "BONUS EKSKLUSIF EVELYN: DUPLIKAT %s! Naik ke LV.%d!" % [mod_name_id, new_lv]
            ban_en = "EVELYN EXCLUSIVE BONUS: DUPLICATE %s! Upgraded to LV.%d!" % [mod_name_en, new_lv]
    elif new_lv == 1:
        ban_id = "RARE EVELYN MENJATUHKAN CORE MODULE: %s (LV.1)!" % mod_name_id
        ban_en = "RARE EVELYN DROPPED CORE MODULE: %s (LV.1)!" % mod_name_en
    else:
        ban_id = "RARE EVELYN MENJATUHKAN DUPLIKAT %s! Naik ke LV.%d!" % [mod_name_id, new_lv]
        ban_en = "RARE EVELYN DROPPED DUPLICATE %s! Upgraded to LV.%d!" % [mod_name_en, new_lv]
    return {"id": mod_id, "ban_id": ban_id, "ban_en": ban_en}


func _show_evelyn_popups(entries: Array) -> void:
    # Tunggu satu frame supaya popup heart container (dibuat di sinyal yang sama) sudah ada,
    # lalu tampilkan popup core satu per satu lewat antrean yang sudah ada.
    await get_tree().process_frame
    for entry in entries:
        await _show_core_popup_queued(str(entry["id"]))
        _show_banner(_em_tr(str(entry["ban_id"]), str(entry["ban_en"])), 3.4)


func _spawn_valette_boss() -> void :
    var val_scene_path := "res://enemies/3_rd.tscn"
    if not ResourceLoader.exists(val_scene_path):
        return
    var packed := load(val_scene_path) as PackedScene
    if packed == null:
        return
    var boss_unit := packed.instantiate()
    boss_unit.name = "ValetteBoss"
    boss_unit.global_position = _arena_center_pos()

    var container := get_node_or_null("Enemies")
    if container != null:
        container.add_child(boss_unit)
    else:
        add_child(boss_unit)

    var tier: int = maxi(1, int(current_wave / 10))
    _apply_boss_wave_stat_scaling(boss_unit, "valette", 2200.0)

    if boss_unit.has_signal("died"):
        boss_unit.died.connect(_drop_valette_katana, CONNECT_ONE_SHOT)
    boss_unit.died.connect(_try_drop_boss_heart_container.bind(boss_unit.global_position), CONNECT_ONE_SHOT)

    _apply_boss_wave_ai_scaling(boss_unit, "valette")
    valette_boss_ref = boss_unit
    valette_katana_dropped = false
    silver_waltz_dropped = false
    active_enemies.append(boss_unit)
    _show_banner(_em_tr("BOS VALETTE (LV.%d) MUNCUL DI GELOMBANG %d!", "VALETTE BOSS (LV.%d) APPEARS IN WAVE %d!") % [tier, current_wave], 2.8)

func _drop_valette_katana() -> void :
    if valette_katana_dropped:
        return
    valette_katana_dropped = true
    var prev_lv: int = int(Game.inventory_data.items.get("katana_level", 0))
    if prev_lv <= 0 and Game.weapon_current_stats.weapon_data.has("Katana") and int(Game.weapon_current_stats.weapon_data["Katana"].get("is_obtained", 0)) > 0:
        prev_lv = 1
    var new_lv: int = prev_lv + 1
    Game.inventory_data.items["katana_level"] = new_lv
    var total_dmg: int = 40 + (new_lv - 1) * 12
    if Game.weapon_current_stats.weapon_data.has("Katana"):
        Game.weapon_current_stats.weapon_data["Katana"]["is_obtained"] = 1
        if Game.weapon_current_stats.weapon_data["Katana"].has("ammo"):
            Game.weapon_current_stats.weapon_data["Katana"]["ammo"] = 1
    Game.weapon_current_stats.quick_slot_5 = "Katana"
    Game.weapon_current_stats.update_stats()
    if new_lv == 1:
        _show_banner(_em_tr("VALETTE MENJATUHKAN KATANA (LV.1 | DMG %d)!", "VALETTE DROPPED KATANA (LV.1 | DMG %d)!") % total_dmg, 3.0)
    else:
        _show_banner(_em_tr("DUPLIKAT KATANA! Naik ke LV.%d (DMG %d, +12 DMG)!", "DUPLICATE KATANA! Upgraded to LV.%d (DMG %d, +12 DMG)!") % [new_lv, total_dmg], 3.2)
    if ResourceLoader.exists("res://scenes/item_get_info.tscn"):
        if _cached_item_get_info_scene == null and ResourceLoader.exists("res://scenes/item_get_info.tscn"):
            _cached_item_get_info_scene = load("res://scenes/item_get_info.tscn") as PackedScene
        var info_packed := _cached_item_get_info_scene
        if info_packed != null:
            var info_inst := info_packed.instantiate()
            if "item" in info_inst:
                info_inst.item = "katana"
            add_child(info_inst)
    _drop_silver_waltz()


func _spawn_red_valkyrie_boss() -> void :
    var rv_scene_path := "res://enemies/7_th.tscn"
    if not ResourceLoader.exists(rv_scene_path):
        return
    var packed := load(rv_scene_path) as PackedScene
    if packed == null:
        return
    var boss_unit := packed.instantiate()
    boss_unit.name = "RedValkyrieBoss"
    boss_unit.global_position = _arena_center_pos()

    var facing_node := boss_unit.get_node_or_null("Facing") as CanvasItem
    if facing_node != null:
        facing_node.modulate = Color(1.0, 0.25, 0.25, 1.0)
    else:
        boss_unit.modulate = Color(1.0, 0.25, 0.25, 1.0)

    var container := get_node_or_null("Enemies")
    if container != null:
        container.add_child(boss_unit)
    else:
        add_child(boss_unit)

    var tier: int = maxi(1, int((current_wave + 5) / 10))
    _apply_boss_wave_stat_scaling(boss_unit, "red_valkyrie", 1600.0)

    if boss_unit.has_signal("died"):
        boss_unit.died.connect(_drop_red_chain, CONNECT_ONE_SHOT)
    boss_unit.died.connect(_try_drop_boss_heart_container.bind(boss_unit.global_position), CONNECT_ONE_SHOT)

    _apply_boss_wave_ai_scaling(boss_unit, "red_valkyrie")
    red_valkyrie_ref = boss_unit
    red_chain_dropped = false
    active_enemies.append(boss_unit)
    _show_banner(_em_tr("RED VALKYRIE (LV.%d) MUNCUL DI GELOMBANG %d!", "RED VALKYRIE (LV.%d) APPEARS IN WAVE %d!") % [tier, current_wave], 2.8)

func _drop_red_chain() -> void :
    if red_chain_dropped:
        return
    red_chain_dropped = true
    var new_lv: int = 1
    if Game != null:
        Game.is_in_story = false
        if not _roll_core_module_drop("red_chain"):
            return
        var prev_lv: int = int(Game.inventory_data.items.get("red_chain", 0))
        new_lv = prev_lv + 1
        Game.inventory_data.items["red_chain"] = new_lv
        Game.unlock_core_module("red_chain", true)
    red_chain_cooldown = 0.25
    var total_dmg: int = 100 + (new_lv - 1) * 20
    if new_lv == 1:
        _show_banner(_em_tr("RED VALKYRIE MENJATUHKAN RANTAI MERAH (LV.1 | DMG %d)!", "RED VALKYRIE DROPPED RED CHAIN (LV.1 | DMG %d)!") % total_dmg, 3.0)
    else:
        _show_banner(_em_tr("DUPLIKAT RANTAI MERAH! Naik ke LV.%d (DMG %d, +20 DMG)!", "DUPLICATE RED CHAIN! Upgraded to LV.%d (DMG %d, +20 DMG)!") % [new_lv, total_dmg], 3.2)
    if ResourceLoader.exists("res://scenes/item_get_info.tscn"):
        if _cached_item_get_info_scene == null and ResourceLoader.exists("res://scenes/item_get_info.tscn"):
            _cached_item_get_info_scene = load("res://scenes/item_get_info.tscn") as PackedScene
        var info_packed := _cached_item_get_info_scene
        if info_packed != null:
            var info_inst := info_packed.instantiate()
            if "item" in info_inst:
                info_inst.item = "red_chain"
            add_child(info_inst)

func _update_red_chain_auto_attack(delta: float) -> void :
    return  # serangan lama dimatikan: Red Chain kini ditangani player.gd
    var rc_lv: int = int(Game.inventory_data.items.get("red_chain", 0))
    if not red_chain_dropped and rc_lv <= 0:
        return
    if not wave_in_progress or not is_instance_valid(player):
        return
    red_chain_cooldown -= delta
    if red_chain_cooldown > 0.0:
        return
    red_chain_cooldown = 1.15

    var nearest_enemy: Node2D = null
    var best_dist: float = 420.0
    for e in active_enemies:
        if is_instance_valid(e) and e is Node2D and e.is_in_group("enemies"):
            var st = e.get("stats")
            if st == null or st.health > 0:
                var d: float = player.global_position.distance_to((e as Node2D).global_position)
                if d < best_dist:
                    best_dist = d
                    nearest_enemy = e as Node2D

    if nearest_enemy == null:
        return

    var chain_line := Line2D.new()
    chain_line.width = 5.0
    chain_line.default_color = Color(1.0, 0.12, 0.18, 0.95)
    chain_line.points = PackedVector2Array([player.global_position, nearest_enemy.global_position])
    add_child(chain_line)

    var dup_bonus: int = maxi(0, rc_lv - 1) * 14
    var dmg := Damage.new()
    dmg.amount = 38 + dup_bonus + current_wave * 4
    dmg.damage_type = Damage.DamageType.PROJECTILE
    dmg.source = player
    dmg.direction = (nearest_enemy.global_position - player.global_position).normalized()
    dmg.damage_position = nearest_enemy.global_position

    var hurtbox := nearest_enemy.get_node_or_null("Hurtbox")
    if hurtbox != null and hurtbox.has_signal("hurt"):
        hurtbox.hurt.emit(dmg)
    else:
        var est = nearest_enemy.get("stats")
        if est != null and est.has_method("take_damage"):
            est.take_damage(dmg)

    var tw := create_tween()
    tw.tween_property(chain_line, "modulate:a", 0.0, 0.22)
    tw.tween_callback(chain_line.queue_free)


func _try_drop_boss_heart_container(drop_pos: Vector2) -> void :
    var roll_key := "%d_%s" % [current_wave, str(drop_pos)]
    if boss_heart_rolled_ids.has(roll_key):
        return
    boss_heart_rolled_ids[roll_key] = true
    if randf() >= 0.10:
        return
    if Game != null and Game.player_stats != null and Game.player_stats.max_health >= 10:
        return
    if ResourceLoader.exists("res://scenes/item_get_info.tscn"):
        if _cached_item_get_info_scene == null and ResourceLoader.exists("res://scenes/item_get_info.tscn"):
            _cached_item_get_info_scene = load("res://scenes/item_get_info.tscn") as PackedScene
        var info_packed := _cached_item_get_info_scene
        if info_packed != null:
            var info_inst := info_packed.instantiate()
            if "item" in info_inst:
                info_inst.item = "heart_container"
            if info_inst is Node2D:
                (info_inst as Node2D).global_position = drop_pos
            add_child(info_inst)
            _show_banner(_em_tr("BOS MENJATUHKAN HEART CONTAINER! (Peluang 10%)", "BOSS DROPPED HEART CONTAINER! (10% Chance)"), 2.4)

func _arena_center_pos() -> Vector2:
    return Vector2((ARENA_MIN.x + ARENA_MAX.x) * 0.5, (ARENA_MIN.y + ARENA_MAX.y) * 0.5)

func _pick_spawn_pos() -> Vector2:
    var p_pos: Vector2 = player.global_position if is_instance_valid(player) else Vector2(0, 60)
    var far_points: Array[Vector2] = []
    for pt in spawn_points:
        if pt.distance_to(p_pos) >= 180.0:
            far_points.append(pt)
    if not far_points.is_empty():
        return far_points.pick_random()
    return spawn_points.pick_random()

func _apply_boss_wave_stat_scaling(boss_unit: Node, boss_kind: String, base_hp: float = 1600.0) -> void:
    if boss_unit == null or not is_instance_valid(boss_unit):
        return
    var w: int = maxi(1, current_wave)
    var wave_steps: float = float(maxi(0, w - 10))
    # Skala HP bos: ramah di Wave 10 (0.80x), menanjak bertahap di wave berikutnya
    var hp_mult: float = 0.80 + wave_steps * 0.09 + float(maxi(0, w - 20)) * 0.06
    if boss_kind == "evelyn":
        hp_mult *= 1.12
    elif boss_kind == "valette":
        hp_mult *= 1.05
    hp_mult = clampf(hp_mult, 0.75, 7.5)

    # Skala stat serang & gerak bos mengikuti gelombang
    var stat_mult: float = clampf(0.80 + wave_steps * 0.045 + float(maxi(0, w - 20)) * 0.025, 0.75, 3.00)
    var st: Object = boss_unit.get("stats")
    if st != null:
        if "max_health" in st:
            var cur_base: float = base_hp if base_hp > 0.0 else float(st.max_health)
            st.max_health = maxi(200, int(round(cur_base * hp_mult)))
        if "health" in st and "max_health" in st:
            st.health = st.max_health
        for prop in ["attack", "atk", "power", "base_damage", "contact_damage"]:
            if prop in st:
                var v = st.get(prop)
                if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT:
                    st.set(prop, maxi(1, int(round(float(v) * stat_mult))))
        if "defense" in st:
            var d = st.get("defense")
            if typeof(d) == TYPE_FLOAT or typeof(d) == TYPE_INT:
                st.set("defense", float(d) * clampf(0.85 + wave_steps * 0.03, 0.80, 2.40))

func _apply_boss_wave_ai_scaling(boss_unit: Node, boss_kind: String) -> void:
    if boss_unit == null or not is_instance_valid(boss_unit):
        return
    var w: int = maxi(1, current_wave)
    # Faktor kesulitan AI: ringan di wave awal, menanjak bertahap di wave tinggi (maks 2.2x)
    var ai_factor: float = clampf(0.85 + float(maxi(0, w - 5)) * 0.045, 0.85, 2.20)
    if boss_kind == "evelyn":
        ai_factor = clampf(ai_factor * 1.05, 0.90, 2.35)
    elif boss_kind == "valette":
        ai_factor = clampf(ai_factor * 1.00, 0.85, 2.20)
    elif boss_kind == "red_valkyrie":
        ai_factor = clampf(ai_factor * 1.02, 0.85, 2.25)

    var st: Object = boss_unit.get("stats")
    if st != null:
        if "speed" in st:
            st.speed = float(st.speed) * clampf(0.88 + (ai_factor - 0.85) * 0.45, 0.85, 1.55)
        if "attack_speed" in st:
            st.attack_speed = float(st.attack_speed) * clampf(0.85 + (ai_factor - 0.85) * 0.55, 0.80, 1.75)
        if "damage" in st:
            st.damage = int(round(float(st.damage) * clampf(0.90 + (ai_factor - 0.85) * 0.50, 0.85, 1.80)))
        if "attack_damage" in st:
            st.attack_damage = int(round(float(st.attack_damage) * clampf(0.90 + (ai_factor - 0.85) * 0.50, 0.85, 1.80)))

    # Skala timer / cooldown pada node anak (state machine / chase / attack) jika tersedia
    for child in boss_unit.get_children():
        _scale_boss_node_ai(child, ai_factor)

func _scale_boss_node_ai(node: Node, ai_factor: float) -> void:
    if node == null:
        return
    # Wave rendah -> cooldown lebih lama (lebih mudah); wave tinggi -> cooldown lebih cepat (lebih sulit)
    var cd_mult: float = clampf(1.25 - (ai_factor - 0.85) * 0.45, 0.55, 1.30)
    for prop in ["cooldown", "attack_cooldown", "shoot_cooldown", "dash_cooldown", "wait_time"]:
        if prop in node:
            var v = node.get(prop)
            if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT:
                node.set(prop, maxf(0.15, float(v) * cd_mult))
    for prop in ["move_speed", "chase_speed", "dash_speed", "projectile_speed"]:
        if prop in node:
            var v = node.get(prop)
            if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT:
                node.set(prop, float(v) * clampf(0.88 + (ai_factor - 0.85) * 0.45, 0.85, 1.55))
    for sub in node.get_children():
        _scale_boss_node_ai(sub, ai_factor)

func _spawn_unit(scene_path: String, is_boss: bool) -> void:
    if not ResourceLoader.exists(scene_path):
        return
    var packed := load(scene_path) as PackedScene
    if packed == null:
        return
    var unit := packed.instantiate()
    var spawn_pos: Vector2 = _arena_center_pos() if is_boss else _pick_spawn_pos()
    var container := get_node_or_null("Enemies")
    if container != null:
        container.add_child(unit)
    else:
        add_child(unit)
    unit.global_position = spawn_pos

    var st = unit.get("stats")
    if st != null:
        var scale_mult: float = 1.0
        if is_boss:
            if current_wave <= 5:
                scale_mult = 0.32
            else:
                var _b_step: float = maxf(0.0, float(current_wave - 5))
                scale_mult = minf(6.0, 0.75 + _b_step * 0.10)
        else:
            if current_wave <= 4:
                scale_mult = 0.62 + float(current_wave - 1) * 0.07
            elif current_wave <= 9:
                scale_mult = 0.85 + float(current_wave - 5) * 0.05
            else:
                var _m_step: float = float(current_wave - 9)
                scale_mult = minf(5.5, 1.05 + _m_step * 0.09)
        if is_boss and current_wave <= 5:
            st.max_health = clampi(int(round(float(st.max_health) * scale_mult)), 180, 380)
        else:
            st.max_health = maxi(12, int(round(float(st.max_health) * scale_mult)))
        st.health = st.max_health
        if current_wave <= 6:
            var dmg_mult: float = 0.72 if not is_boss else (0.62 if current_wave <= 5 else 0.75)
            for prop in ["damage", "attack_damage", "attack", "atk", "base_damage", "contact_damage"]:
                if prop in st:
                    var dv = st.get(prop)
                    if typeof(dv) == TYPE_FLOAT or typeof(dv) == TYPE_INT:
                        st.set(prop, maxi(1, int(round(float(dv) * dmg_mult))))

    if is_boss and unit.has_signal("died"):
        unit.died.connect(_try_drop_boss_heart_container.bind(unit.global_position), CONNECT_ONE_SHOT)
        if scene_path.find("stone_golem") != -1:
            stone_golem_boss_ref = unit
            golem_core_dropped = false
            unit.died.connect(_drop_golem_core, CONNECT_ONE_SHOT)
        elif scene_path.find("elemental_boss") != -1:
            elemental_boss_ref = unit
            tempest_arc_dropped = false
            unit.died.connect(_drop_tempest_arc, CONNECT_ONE_SHOT)
        elif scene_path.find("1_st") != -1:
            first_boss_ref = unit
            abyssal_sovereign_dropped = false
            unit.died.connect(_drop_abyssal_sovereign, CONNECT_ONE_SHOT)
        elif scene_path.find("sword_skeleton") != -1:
            sword_skeleton_boss_ref = unit
            bone_reaper_dropped = false
            unit.died.connect(_drop_bone_reaper, CONNECT_ONE_SHOT)
        elif scene_path.find("orc_mage") != -1:
            orc_mage_boss_ref = unit
            warchief_totem_dropped = false
            unit.died.connect(_drop_warchief_totem, CONNECT_ONE_SHOT)
        elif scene_path.find("mage_skeleton") != -1:
            mage_skeleton_boss_ref = unit
            soul_lantern_dropped = false
            unit.died.connect(_drop_soul_lantern, CONNECT_ONE_SHOT)
    active_enemies.append(unit)

func _drop_tempest_arc() -> void :
    if tempest_arc_dropped:
        return
    tempest_arc_dropped = true
    elemental_boss_ref = null
    var new_lv: int = 1
    if Game != null:
        Game.is_in_story = false
        if not _roll_core_module_drop("tempest_arc"):
            return
        var prev_lv: int = int(Game.inventory_data.items.get("tempest_arc", 0))
        new_lv = prev_lv + 1
        Game.inventory_data.items["tempest_arc"] = new_lv
        Game.unlock_core_module("tempest_arc", true)
    var ta_dmg: int = 68 + (new_lv - 1) * 14
    if new_lv == 1:
        _show_banner(_em_tr("ELEMENTAL BOSS MENJATUHKAN TEMPEST ARC (LV.1 | PETIR %d)!" % ta_dmg, "ELEMENTAL BOSS DROPPED TEMPEST ARC (LV.1 | BOLT %d)!" % ta_dmg), 3.2)
    else:
        _show_banner(_em_tr("DUPLIKAT TEMPEST ARC! Naik ke LV.%d (PETIR %d, +22 DMG)!" % [new_lv, ta_dmg], "DUPLICATE TEMPEST ARC! Upgraded to LV.%d (BOLT %d, +22 DMG)!" % [new_lv, ta_dmg]), 3.2)
    if ResourceLoader.exists("res://scenes/item_get_info.tscn"):
        if _cached_item_get_info_scene == null:
            _cached_item_get_info_scene = load("res://scenes/item_get_info.tscn") as PackedScene
        if _cached_item_get_info_scene != null:
            var info_inst := _cached_item_get_info_scene.instantiate()
            if "item" in info_inst:
                info_inst.item = "tempest_arc"
            add_child(info_inst)


func _drop_abyssal_sovereign() -> void :
    if abyssal_sovereign_dropped:
        return
    abyssal_sovereign_dropped = true
    first_boss_ref = null
    var new_lv: int = 1
    if Game != null:
        Game.is_in_story = false
        if not _roll_core_module_drop("abyssal_sovereign"):
            return
        var prev_lv: int = int(Game.inventory_data.items.get("abyssal_sovereign", 0))
        new_lv = prev_lv + 1
        Game.inventory_data.items["abyssal_sovereign"] = new_lv
        Game.unlock_core_module("abyssal_sovereign", true)
    var ab_dmg: int = 105 + (new_lv - 1) * 22
    if new_lv == 1:
        _show_banner(_em_tr("1ST BOSS MENJATUHKAN ABYSSAL SOVEREIGN (LV.1 | VOID %d)!" % ab_dmg, "1ST BOSS DROPPED ABYSSAL SOVEREIGN (LV.1 | VOID %d)!" % ab_dmg), 3.2)
    else:
        _show_banner(_em_tr("DUPLIKAT ABYSSAL SOVEREIGN! Naik ke LV.%d (VOID %d, +22 DMG)!" % [new_lv, ab_dmg], "DUPLICATE ABYSSAL SOVEREIGN! Upgraded to LV.%d (VOID %d, +22 DMG)!" % [new_lv, ab_dmg]), 3.2)
    if ResourceLoader.exists("res://scenes/item_get_info.tscn"):
        if _cached_item_get_info_scene == null:
            _cached_item_get_info_scene = load("res://scenes/item_get_info.tscn") as PackedScene
        if _cached_item_get_info_scene != null:
            var info_inst := _cached_item_get_info_scene.instantiate()
            if "item" in info_inst:
                info_inst.item = "abyssal_sovereign"
            add_child(info_inst)


func _drop_golem_core() -> void :
    if golem_core_dropped:
        return
    golem_core_dropped = true
    stone_golem_boss_ref = null
    var new_lv: int = 1
    if Game != null:
        Game.is_in_story = false
        if not _roll_core_module_drop("golem_core"):
            return
        var prev_lv: int = int(Game.inventory_data.items.get("golem_core", 0))
        new_lv = prev_lv + 1
        Game.inventory_data.items["golem_core"] = new_lv
        Game.unlock_core_module("golem_core", true)
    var gc_dmg: int = 84 + (new_lv - 1) * 18
    if new_lv == 1:
        _show_banner(_em_tr("STONE GOLEM MENJATUHKAN GOLEM CORE (LV.1 | GEMPA %d)!" % gc_dmg, "STONE GOLEM DROPPED GOLEM CORE (LV.1 | QUAKE %d)!" % gc_dmg), 3.2)
    else:
        _show_banner(_em_tr("DUPLIKAT GOLEM CORE! Naik ke LV.%d (GEMPA %d, +20 DMG)!" % [new_lv, gc_dmg], "DUPLICATE GOLEM CORE! Upgraded to LV.%d (QUAKE %d, +20 DMG)!" % [new_lv, gc_dmg]), 3.2)
    if ResourceLoader.exists("res://scenes/item_get_info.tscn"):
        if _cached_item_get_info_scene == null:
            _cached_item_get_info_scene = load("res://scenes/item_get_info.tscn") as PackedScene
        if _cached_item_get_info_scene != null:
            var info_inst := _cached_item_get_info_scene.instantiate()
            if "item" in info_inst:
                info_inst.item = "golem_core"
            add_child(info_inst)

func _save_endless_checkpoint(wave_num: int, is_rest_save: bool = false) -> void:
    if wave_num < 5:
        return
    checkpoint_wave = wave_num
    if Game == null or not Game.save_endless_checkpoint_snapshot(wave_num, total_kills):
        push_error("[ENDLESS_SAVE] Gagal menyimpan snapshot checkpoint.")
        return
    var _saved_info: Dictionary = Config.load_save_info()
    best_wave = int(_saved_info.get("EndlessBestWave", best_wave))
    if is_rest_save:
        _show_banner(_em_tr("CHECKPOINT & SAVE TERSIMPAN (GELOMBANG %d). Istirahat aman!", "CHECKPOINT & SAVE STORED (WAVE %d). Safe to rest!") % wave_num, 2.8)
    else:
        _show_banner(_em_tr("CHECKPOINT KELIPATAN 5 TERSIMPAN (GELOMBANG %d)!", "WAVE %d MULTI-5 CHECKPOINT SAVED!") % wave_num, 2.8)
func save_and_rest_endless() -> void:
    var target_cp: int = current_wave if (current_wave % 5 == 0 and current_wave >= 5) else int(current_wave / 5) * 5
    if target_cp < 5:
        _show_banner(_em_tr("Checkpoint aktif mulai Gelombang 5. Teruskan pertarungan!", "Checkpoints unlock starting at Wave 5. Keep fighting!"), 2.5)
        return
    _save_endless_checkpoint(target_cp, true)

func _restore_endless_checkpoint_snapshot(save_info: Dictionary) -> bool:
    var _raw_json: String = str(save_info.get("EndlessCheckpointSnapshotJSON", ""))
    if _raw_json.is_empty():
        print("[ENDLESS_SAVE] Snapshot belum ada. Menggunakan checkpoint lama.")
        return false

    var _parsed: Variant = JSON.parse_string(_raw_json)
    if not (_parsed is Dictionary):
        push_warning("[ENDLESS_SAVE] Snapshot JSON tidak valid.")
        return false

    var _snapshot: Dictionary = _parsed

    var _saved_items: Variant = _snapshot.get("items", null)
    if _saved_items is Dictionary:
        Game.inventory_data.items = _saved_items.duplicate(true)

    Game.inventory_data.money = int(_snapshot.get("money", Game.inventory_data.money))
    Game.endless_weapon_damage_bonus = maxf(0.0, float(_snapshot.get("endless_weapon_damage_bonus", 0.0)))
    Game.endless_weapon_fire_rate_bonus = maxf(0.0, float(_snapshot.get("endless_weapon_fire_rate_bonus", 0.0)))

    Game.player_stats.max_health = int(_snapshot.get("max_health", Game.player_stats.max_health))
    Game.player_stats.noa_bonus_max_health = int(
        _snapshot.get("noa_bonus_max_health", Game.player_stats.noa_bonus_max_health)
    )
    Game.player_stats.health = int(_snapshot.get("health", Game.player_stats.health))

    var _saved_slots: Variant = _snapshot.get("quick_slots", [])
    if _saved_slots is Array and _saved_slots.size() >= 5:
        Game.weapon_current_stats.quick_slot_1 = str(_saved_slots[0])
        Game.weapon_current_stats.quick_slot_2 = str(_saved_slots[1])
        Game.weapon_current_stats.quick_slot_3 = str(_saved_slots[2])
        Game.weapon_current_stats.quick_slot_4 = str(_saved_slots[3])
        Game.weapon_current_stats.quick_slot_5 = str(_saved_slots[4])

    var _saved_attachments: Variant = _snapshot.get("attachment_data", null)
    if _saved_attachments is Dictionary:
        Game.weapon_current_stats.attachment_data = _saved_attachments.duplicate(true)

    var _saved_weapons: Variant = _snapshot.get("weapon_data", null)
    if _saved_weapons is Dictionary:
        Game.weapon_current_stats.weapon_data = _saved_weapons.duplicate(true)

    var _saved_weapon_stats: Variant = _snapshot.get("weapon_stats", null)
    if _saved_weapon_stats is Dictionary:
        Game.weapon_current_stats.weapon_stats = _saved_weapon_stats.duplicate(true)

    var _saved_unlocked: Variant = _snapshot.get("unlocked_core_modules", [])
    Game.unlocked_core_modules.clear()
    if _saved_unlocked is Array:
        for _core_id in _saved_unlocked:
            var _core_name := str(_core_id)
            if _core_name != "":
                Game.unlock_core_module(_core_name, false)

    var _saved_equipped: Variant = _snapshot.get("equipped_core_modules", null)
    if _saved_equipped is Array:
        var _restored_equipped: Array[String] = []
        for _equipped_variant in _saved_equipped:
            var _equipped_id := str(_equipped_variant).strip_edges()
            if _equipped_id != "" and Game.unlocked_core_modules.has(_equipped_id) and not _restored_equipped.has(_equipped_id):
                _restored_equipped.append(_equipped_id)
        if _restored_equipped.size() > 2:
            _restored_equipped = _restored_equipped.slice(_restored_equipped.size() - 2)
        Game.equipped_core_module = ""
        Game.set_meta("equipped_core_modules", _restored_equipped)
        for _equipped_id in _restored_equipped:
            Game.equip_core_module(_equipped_id)
        if is_instance_valid(player) and "core_module_slot" in player:
            player.core_module_slot = _restored_equipped[_restored_equipped.size() - 1] if not _restored_equipped.is_empty() else ""
    if _snapshot.has("equipped_core_module"):
        Game.equipped_core_module = str(_snapshot.get("equipped_core_module", ""))
        if is_instance_valid(player) and "core_module_slot" in player:
            player.core_module_slot = Game.equipped_core_module

    var _known_core_ids: Array[String] = [
        "red_chain", "law_of_time_order", "golem_core", "tempest_arc",
        "abyssal_sovereign", "vital_ward", "gilded_surge", "crimson_eclipse",
        "frost_monolith", "seraphic_rail", "bone_reaper", "warchief_totem",
        "soul_lantern", "silver_waltz"
    ]
    for _known_core_id in _known_core_ids:
        if int(Game.inventory_data.items.get(_known_core_id, 0)) > 0:
            Game.unlock_core_module(_known_core_id, false)
    var _saved_katana_core: String = str(_snapshot.get("katana_core_module", ""))
    Game.set_katana_core_module(_saved_katana_core)


    var _saved_energy: Variant = _snapshot.get("skill_energy", [])
    if _saved_energy is Array and _saved_energy.size() >= 4:
        Game.player_skill.blessing_of_the_angel_current_energy = int(_saved_energy[0])
        Game.player_skill.matter_creation_current_energy = int(_saved_energy[1])
        Game.player_skill.law_of_time_current_energy = int(_saved_energy[2])
        Game.player_skill.power_of_maou_current_energy = int(_saved_energy[3])

    total_kills = int(_snapshot.get("total_kills", total_kills))
    Game.endless_kills = total_kills

    Game.weapon_current_stats.update_stats()

    print("[ENDLESS_SAVE] Snapshot restored. Wave=",
        int(_snapshot.get("wave", current_wave)),
        " Money=", Game.inventory_data.money,
        " HP=", Game.player_stats.health,
        "/", Game.player_stats.max_health)
    return true

func _tick_noa_blessings_wave() -> void:
    # Durasi Noa Blessing bertahan penuh hingga pemain kembali ke Safe Zone
    return




func _is_endless_player_alive_for_wave_clear() -> bool:
    if Game.player_stats == null or not Game.player_stats.is_alive():
        return false
    if not is_instance_valid(player) or player.limbo_hsm == null:
        return false
    return player.is_alive()


func _wait_for_endless_player_recovery(timeout_seconds: float = 3.0) -> bool:
    var deadline_msec: int = Time.get_ticks_msec() + int(maxf(0.0, timeout_seconds) * 1000.0)

    while is_inside_tree() and not is_game_over:
        if _is_endless_player_alive_for_wave_clear():
            return true

        if Time.get_ticks_msec() >= deadline_msec:
            return false

        await get_tree().process_frame

    return false


func _on_wave_cleared() -> void:
    _tick_noa_blessings_wave()
    if is_game_over:
        return
    if Game.UI and is_instance_valid(Game.UI.boss_hp_bar):
        Game.UI.boss_hp_bar.hide_boss_hp()

    if current_wave > best_wave:
        best_wave = current_wave
        Config.ini_set_save_info("EndlessBestWave", best_wave)

    Game.endless_wave = current_wave
    Game.endless_kills = total_kills
    Game.inventory_data.money += 75 * current_wave

    var is_boss_wave := (current_wave % 5 == 0)
    if is_boss_wave:
        var boss_tier := int(current_wave / 5)
        Game.inventory_data.money += 200 * boss_tier
        if _is_endless_player_alive_for_wave_clear():
            Game.player_stats.full_heal()
        Game.player_skill.full_recharge_all_skill()
        Game.weapon_current_stats.full_reload_all_weapons()
        Game.weapon_current_stats.update_stats()

        var boss_clear_message: String = _em_tr("BOS KALAH! Menuju Toko Sui untuk Upgrade & Pasang Add-on...", "BOSS DEFEATED! Heading to Sui's Shop for Upgrades & Add-ons...")
        if current_wave >= 10 and current_wave % 10 == 0:
            var bonus_gold: int = current_wave * 5
            if Game.inventory_data != null and "money" in Game.inventory_data:
                Game.inventory_data.money += bonus_gold
            boss_clear_message += "\n" + (_em_tr("MILESTONE GELOMBANG %d! Bonus +%d Money!", "WAVE %d MILESTONE! +%d Bonus Money!") % [current_wave, bonus_gold])
        _show_banner(boss_clear_message, 2.8)
        await get_tree().create_timer(2.8, false).timeout
        var can_enter_shop: bool = await _wait_for_endless_player_recovery(3.0)
        if not can_enter_shop or is_game_over or not is_inside_tree():
            return

        await _show_endless_milestone_reward()
        if is_game_over or not is_inside_tree():
            return

        _save_endless_checkpoint(current_wave, false)
        _show_banner(_em_tr("CHECKPOINT GELOMBANG %d TERSIMPAN!", "WAVE %d CHECKPOINT SAVED!") % current_wave, 1.8)
        await get_tree().create_timer(1.8, false).timeout
        if not is_game_over and is_inside_tree():
            Game.is_in_battle = false
            Game.endless_in_shop = true
            Game.change_scene("res://scenes/saferoom.tscn", 0.6)
        return

    if _is_endless_player_alive_for_wave_clear():
        Game.player_stats.heal(1)
    if Game.weapon_current_stats != null and Game.weapon_current_stats.has_method("full_reload_all_weapons"):
        Game.weapon_current_stats.full_reload_all_weapons()
    for w_name in Game.weapon_current_stats.maximum_ammo.keys():
        Game.weapon_current_stats.weapon_data[w_name]["remain_ammo"] = Game.weapon_current_stats.maximum_ammo[w_name]
        if Game.weapon_current_stats.weapon_stats.has(w_name) and Game.weapon_current_stats.weapon_stats[w_name].has("magazine_size"):
            Game.weapon_current_stats.weapon_data[w_name]["ammo"] = int(Game.weapon_current_stats.weapon_stats[w_name]["magazine_size"])
    Game.weapon_current_stats.update_stats()

    _show_banner(_em_tr("GELOMBANG %d SELESAI! (+1 HP & Amunisi Penuh)", "WAVE %d CLEARED! (+1 HP & Full Ammo)") % current_wave, 2.5)
    await get_tree().create_timer(3.2, false).timeout
    var can_start_next_wave: bool = await _wait_for_endless_player_recovery(3.0)
    if can_start_next_wave and not is_game_over and is_inside_tree():
        _start_next_wave()

func _show_endless_milestone_reward() -> void:
    var options: Array[Dictionary] = [
        {
            "id": "weapon_damage",
            "title_id": "Daya Senjata",
            "title_en": "Weapon Power",
            "description_id": "+8% damage semua senjata selama Endless ini.",
            "description_en": "+8% damage for all weapons this Endless run."
        },
        {
            "id": "weapon_fire_rate",
            "title_id": "Pemicu Cepat",
            "title_en": "Quick Trigger",
            "description_id": "+6% kecepatan tembak semua senjata selama Endless ini.",
            "description_en": "+6% fire rate for all weapons this Endless run."
        },
        {
            "id": "max_health",
            "title_id": "Vitalitas",
            "title_en": "Vitality",
            "description_id": "+1 HP maksimum dan langsung memulihkan 1 HP.",
            "description_en": "+1 maximum HP and immediately restore 1 HP."
        },
        {
            "id": "money",
            "title_id": "Dana Arsenal",
            "title_en": "Arsenal Fund",
            "description_id": "+350 koin untuk dibelanjakan di toko Sui.",
            "description_en": "+350 coins to spend at Sui's shop."
        }
    ]
    if Game.player_stats.max_health >= 10:
        options = options.filter(func(option: Dictionary) -> bool: return str(option.get("id", "")) != "max_health")
    options.shuffle()
    var offered: Array = options.slice(0, mini(3, options.size()))

    Game.is_in_battle = false
    Game.pause = true

    var reward_layer := CanvasLayer.new()
    reward_layer.name = "EndlessMilestoneReward"
    reward_layer.layer = 40
    reward_layer.process_mode = Node.PROCESS_MODE_ALWAYS
    hud_layer.add_child(reward_layer)

    var overlay := Control.new()
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    overlay.process_mode = Node.PROCESS_MODE_ALWAYS
    reward_layer.add_child(overlay)

    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.0, 0.0, 0.0, 0.78)
    shade.mouse_filter = Control.MOUSE_FILTER_STOP
    overlay.add_child(shade)

    var panel := PanelContainer.new()
    panel.set_anchors_preset(Control.PRESET_CENTER)
    panel.offset_left = -340
    panel.offset_top = -245
    panel.offset_right = 340
    panel.offset_bottom = 245
    panel.process_mode = Node.PROCESS_MODE_ALWAYS
    overlay.add_child(panel)

    var content := VBoxContainer.new()
    content.alignment = BoxContainer.ALIGNMENT_CENTER
    content.add_theme_constant_override("separation", 14)
    panel.add_child(content)

    var title := Label.new()
    title.text = _em_tr("HADIAH GELOMBANG %d" % current_wave, "WAVE %d REWARD" % current_wave)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 30)
    title.add_theme_color_override("font_color", Color(1.0, 0.84, 0.28))
    content.add_child(title)

    var instruction := Label.new()
    instruction.text = _em_tr("Pilih satu penguatan sebelum menuju toko Sui.", "Choose one upgrade before visiting Sui's shop.")
    instruction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    instruction.add_theme_font_size_override("font_size", 18)
    content.add_child(instruction)

    var first_button: Button = null
    for option in offered:
        var reward_id: String = str(option["id"])
        var option_title: String = str(option["title_en"] if _em_is_en() else option["title_id"])
        var option_description: String = str(option["description_en"] if _em_is_en() else option["description_id"])
        var button := Button.new()
        button.custom_minimum_size = Vector2(610, 82)
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.text = "%s\n%s" % [option_title, option_description]
        button.add_theme_font_size_override("font_size", 19)
        button.process_mode = Node.PROCESS_MODE_ALWAYS
        button.pressed.connect(_on_endless_milestone_reward_pressed.bind(reward_id))
        content.add_child(button)
        if first_button == null:
            first_button = button

    if first_button != null:
        first_button.grab_focus()

    var selected_reward: String = await endless_milestone_reward_selected
    if is_instance_valid(reward_layer):
        reward_layer.queue_free()
    Game.pause = false
    Game.is_in_battle = true
    _apply_endless_milestone_reward(selected_reward)

func _on_endless_milestone_reward_pressed(reward_id: String) -> void:
    endless_milestone_reward_selected.emit(reward_id)

func _apply_endless_milestone_reward(reward_id: String) -> void:
    match reward_id:
        "weapon_damage":
            Game.endless_weapon_damage_bonus += 0.08
            Game.weapon_current_stats.update_stats()
            _show_banner(_em_tr("Semua senjata mendapat +8% damage!", "All weapons gain +8% damage!"), 2.0)
        "weapon_fire_rate":
            Game.endless_weapon_fire_rate_bonus += 0.06
            Game.weapon_current_stats.update_stats()
            _show_banner(_em_tr("Semua senjata menembak 6% lebih cepat!", "All weapons fire 6% faster!"), 2.0)
        "max_health":
            Game.player_stats.max_health_increase(1)
            _show_banner(_em_tr("HP maksimum bertambah 1!", "Maximum HP increased by 1!"), 2.0)
        "money":
            Game.inventory_data.money += 350
            _show_banner(_em_tr("Dana Arsenal bertambah 350 koin!", "Arsenal Fund gained 350 coins!"), 2.0)


func on_endless_player_died() -> void:
    if is_game_over:
        return
    is_game_over = true
    wave_in_progress = false
    Game.is_in_battle = false
    Game.pause = true

    if current_wave > best_wave:
        best_wave = current_wave
        Config.ini_set_save_info("EndlessBestWave", best_wave)

    var prev_kills := int(Config.load_save_info().get("EndlessBestKills", 0))
    if total_kills > prev_kills:
        Config.ini_set_save_info("EndlessBestKills", total_kills)

    _show_game_over_summary()

func _show_game_over_summary() -> void:
    game_over_panel = PanelContainer.new()
    game_over_panel.process_mode = Node.PROCESS_MODE_ALWAYS
    game_over_panel.anchor_left = 0.5
    game_over_panel.anchor_right = 0.5
    game_over_panel.anchor_top = 0.5
    game_over_panel.anchor_bottom = 0.5
    game_over_panel.offset_left = -230
    game_over_panel.offset_right = 230
    game_over_panel.offset_top = -150
    game_over_panel.offset_bottom = 150
    hud_layer.add_child(game_over_panel)

    var vbox := VBoxContainer.new()
    vbox.alignment = BoxContainer.ALIGNMENT_CENTER
    vbox.add_theme_constant_override("separation", 14)
    game_over_panel.add_child(vbox)

    var title := Label.new()
    title.text = _em_tr("MODE TANPA BATAS SELESAI", "ENDLESS MODE COMPLETE")
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 26)
    title.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
    vbox.add_child(title)

    var stats_lbl := Label.new()
    stats_lbl.text = "Gelombang Tercapai: %d\nTotal Musuh Dikalahkan: %d\nRekor Terbaik: Gelombang %d" % [current_wave, total_kills, best_wave]
    stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    stats_lbl.add_theme_font_size_override("font_size", 18)
    vbox.add_child(stats_lbl)

    var retry_btn := Button.new()
    retry_btn.text = "Main Lagi"
    retry_btn.custom_minimum_size = Vector2(220, 48)
    retry_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    retry_btn.pressed.connect(_on_retry_pressed)
    vbox.add_child(retry_btn)

    var menu_btn := Button.new()
    menu_btn.text = "Kembali ke Menu Utama"
    menu_btn.custom_minimum_size = Vector2(220, 48)
    menu_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    menu_btn.pressed.connect(_on_back_title_pressed)
    vbox.add_child(menu_btn)

func _on_retry_pressed() -> void:
    Game.start_endless_mode()

func _on_back_title_pressed() -> void:
    Game.is_endless_mode = false
    Game.pause = false
    Game.back_to_title()


func _roll_monster_drops(cnt: int) -> void:
    if cnt <= 0 or Game == null or Game.inventory_data == null:
        return
    var soul_add := 0
    var core_add := 0
    for _i in range(cnt):
        if randf() < 0.35:
            soul_add += 1
        if randf() < 0.12:
            core_add += 1
    if soul_add > 0:
        Game.inventory_data.items["monster_soul_fragment"] = int(Game.inventory_data.items.get("monster_soul_fragment", 0)) + soul_add
    if core_add > 0:
        Game.inventory_data.items["dark_crystal_core"] = int(Game.inventory_data.items.get("dark_crystal_core", 0)) + core_add

func reset_endless_checkpoint() -> void:
    checkpoint_wave = 0
    current_wave = 1
    Game.endless_wave = 1
    if Config != null and Config.has_method("ini_set_save_info"):
        Config.ini_set_save_info("EndlessCheckpointWave", 0)
        Config.ini_set_save_info("EndlessCheckpointKills", 0)
    _show_banner(_em_tr("Checkpoint direset ke Gelombang 1!", "Checkpoint reset to Wave 1!"), 2.5)


const MINI_BOSS_HP := {
    "stone_golem": 2800.0,
    "elemental_boss": 2600.0,
    "1_st": 2400.0,
    "sword_skeleton": 1500.0,
    "orc_mage": 1300.0,
    "mage_skeleton": 1200.0,
    "moose": 1700.0,
    "demon": 1600.0,
    "demon_lava": 1600.0,
    "pot": 1500.0,
    "viper": 1300.0,
}


func _spawn_boss_wave() -> void:
    var candidates: Array = []
    for entry in BOSS_POOL:
        # Wave 5 hanya boleh boss ringan (lewat _spawn_unit, HP dibatasi)
        if current_wave <= 5 and not str(entry).begins_with("res://"):
            continue
        candidates.append(str(entry))
    var chosen: String = str(candidates.pick_random())
    if chosen == "valette":
        _spawn_valette_boss()
    elif chosen == "red_valkyrie":
        _spawn_red_valkyrie_boss()
    elif chosen == "evelyn":
        _spawn_evelyn_rare_boss()
    else:
        var before: int = active_enemies.size()
        _spawn_unit(chosen, true)
        if active_enemies.size() <= before:
            return
        var boss_unit: Node = active_enemies[active_enemies.size() - 1]
        var kind: String = chosen.get_file().get_basename()
        if current_wave > 5 and MINI_BOSS_HP.has(kind):
            _apply_boss_wave_stat_scaling(boss_unit, kind, float(MINI_BOSS_HP[kind]))
            _apply_boss_wave_ai_scaling(boss_unit, kind)
        _setup_core_boss(boss_unit, kind)
        if Game.UI and is_instance_valid(Game.UI.boss_hp_bar):
            if Game.UI.boss_hp_bar.has_method("track_mob"):
                Game.UI.boss_hp_bar.track_mob(boss_unit)
            elif Game.UI.boss_hp_bar.has_method("show_boss_hp"):
                Game.UI.boss_hp_bar.show_boss_hp(boss_unit)
        _show_banner(_em_tr("BOS GELOMBANG %d MUNCUL!", "WAVE %d BOSS APPEARS!") % current_wave, 2.4)


func _another_item_popup_open() -> bool:
    for c in get_children():
        if is_instance_valid(c) and not c.is_queued_for_deletion() and c.scene_file_path == "res://scenes/item_get_info.tscn":
            return true
    return false


func _show_core_popup_queued(core_id: String) -> void:
    if not ResourceLoader.exists("res://scenes/item_get_info.tscn"):
        return
    var guard: int = 0
    while _another_item_popup_open() and guard < 240:
        guard += 1
        await get_tree().create_timer(0.25, true).timeout
        if not is_inside_tree():
            return
    if _cached_item_get_info_scene == null:
        _cached_item_get_info_scene = load("res://scenes/item_get_info.tscn") as PackedScene
    if _cached_item_get_info_scene == null:
        return
    var info_inst := _cached_item_get_info_scene.instantiate()
    if "item" in info_inst:
        info_inst.item = core_id
    add_child(info_inst)


func _award_boss_core(core_id: String, boss_id: String, boss_en: String, core_name: String, base_dmg: int, per_lv: int, tag_id: String, tag_en: String) -> void:
    if Game == null:
        return
    Game.is_in_story = false
    if not _roll_core_module_drop(core_id):
        return
    var prev_lv: int = int(Game.inventory_data.items.get(core_id, 0))
    var new_lv: int = prev_lv + 1
    Game.inventory_data.items[core_id] = new_lv
    Game.unlock_core_module(core_id, true)
    var dmg: int = base_dmg + (new_lv - 1) * per_lv
    if new_lv == 1:
        _show_banner(_em_tr("%s MENJATUHKAN %s (LV.1 | %s %d)!" % [boss_id, core_name, tag_id, dmg], "%s DROPPED %s (LV.1 | %s %d)!" % [boss_en, core_name, tag_en, dmg]), 3.2)
    else:
        _show_banner(_em_tr("DUPLIKAT %s! Naik ke LV.%d (%s %d, +%d DMG)!" % [core_name, new_lv, tag_id, dmg, per_lv], "DUPLICATE %s! Upgraded to LV.%d (%s %d, +%d DMG)!" % [core_name, new_lv, tag_en, dmg, per_lv]), 3.2)
    _show_core_popup_queued(core_id)


func _drop_bone_reaper() -> void:
    if bone_reaper_dropped:
        return
    bone_reaper_dropped = true
    sword_skeleton_boss_ref = null
    _award_boss_core("bone_reaper", "SWORD SKELETON", "SWORD SKELETON", "BONE REAPER", 65, 13, "TEBASAN", "SLASH")


func _drop_warchief_totem() -> void:
    if warchief_totem_dropped:
        return
    warchief_totem_dropped = true
    orc_mage_boss_ref = null
    _award_boss_core("warchief_totem", "ORC MAGE", "ORC MAGE", "WARCHIEF TOTEM", 90, 18, "BAKAR", "BURN")


func _drop_soul_lantern() -> void:
    if soul_lantern_dropped:
        return
    soul_lantern_dropped = true
    mage_skeleton_boss_ref = null
    _award_boss_core("soul_lantern", "MAGE SKELETON", "MAGE SKELETON", "SOUL LANTERN", 80, 16, "JIWA", "SOUL")


func _drop_silver_waltz() -> void:
    if silver_waltz_dropped:
        return
    silver_waltz_dropped = true
    _award_boss_core("silver_waltz", "VALETTE", "VALETTE", "SILVER WALTZ", 130, 22, "KILAT", "FLASH")


const CORE_BOSS_INFO := {
    "moose": {"core": "frost_monolith", "name": "FROST MONOLITH", "boss": "MOOSE", "base": 64, "per": 15, "tag_id": "BEKU", "tag_en": "FROST", "tint": Color(0.55, 0.85, 1.0, 1.0)},
    "demon_lava": {"core": "crimson_eclipse", "name": "CRIMSON ECLIPSE", "boss": "DEMON LAVA", "base": 78, "per": 16, "tag_id": "TEBASAN", "tag_en": "SLASH", "tint": Color(1.0, 0.35, 0.40, 1.0)},
    "demon": {"core": "seraphic_rail", "name": "SERAPHIC RAIL", "boss": "DEMON", "base": 135, "per": 26, "tag_id": "LASER", "tag_en": "LASER", "tint": Color(1.0, 0.95, 0.60, 1.0)},
    "pot": {"core": "gilded_surge", "name": "GILDED SURGE", "boss": "POT", "base": 30, "per": 8, "tag_id": "EMAS", "tag_en": "GOLD", "tint": Color(1.0, 0.85, 0.30, 1.0)},
    "viper": {"core": "vital_ward", "name": "VITAL WARD", "boss": "VIPER", "base": 52, "per": 12, "tag_id": "PULSE", "tag_en": "PULSE", "tint": Color(0.45, 1.0, 0.65, 1.0)},
}


func _setup_core_boss(boss_unit: Node, kind: String) -> void:
    if not CORE_BOSS_INFO.has(kind):
        return
    var info: Dictionary = CORE_BOSS_INFO[kind]
    core_boss_refs[kind] = boss_unit
    core_boss_dropped[kind] = false
    if boss_unit.has_signal("died"):
        boss_unit.died.connect(_drop_core_boss.bind(kind), CONNECT_ONE_SHOT)
    var tint: Color = info["tint"]
    var facing_node := boss_unit.get_node_or_null("Facing") as CanvasItem
    if facing_node != null:
        facing_node.modulate = tint
    elif boss_unit is CanvasItem:
        (boss_unit as CanvasItem).modulate = tint


func _drop_core_boss(kind: String) -> void:
    if bool(core_boss_dropped.get(kind, true)):
        return
    core_boss_dropped[kind] = true
    core_boss_refs.erase(kind)
    if not CORE_BOSS_INFO.has(kind):
        return
    var info: Dictionary = CORE_BOSS_INFO[kind]
    _award_boss_core(str(info["core"]), str(info["boss"]), str(info["boss"]), str(info["name"]), int(info["base"]), int(info["per"]), str(info["tag_id"]), str(info["tag_en"]))
