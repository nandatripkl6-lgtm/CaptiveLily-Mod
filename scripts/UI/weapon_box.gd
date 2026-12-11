extends Control

@onready var weapon_slot_container: VBoxContainer = %WeaponSlotContainer
@onready var attachments_slot_container: HBoxContainer = $MarginContainer / PanelContainer / HBoxContainer / WeaponInfo / MarginContainer / BoxDespanel / AttachmentsSlotContainer

@onready var item_type: Label = $MarginContainer / PanelContainer / HBoxContainer / WeaponInfo / MarginContainer / BoxDespanel / WeaponType
@onready var item_name: Label = $MarginContainer / PanelContainer / HBoxContainer / WeaponInfo / MarginContainer / BoxDespanel / WeaponName
@onready var spec: RichTextLabel = $MarginContainer / PanelContainer / HBoxContainer / WeaponInfo / MarginContainer / BoxDespanel / InfoLabel

var _core_rows_box: VBoxContainer = null



func _ready() -> void :
    Game.event_bus.open_box_prop.connect(_on_box)
    _ensure_monster_drop_box()

    var slots = weapon_slot_container.get_children()
    for slot in slots:
        if slot is WeaponSlotBox:
            slot.b_pressed.connect(_on_b_pressed)
            slot.show_box_description.connect(_on_show_info)
    _ensure_core_module_box_row()

    var attachmentslots: Array = attachments_slot_container.get_children()
    for slot: AttachmentSlot in attachmentslots:
        slot.change_info.connect(_on_show_info)

func refresh():
    var weaponslots: Array = weapon_slot_container.get_children()
    for slot in weaponslots:
        if slot is WeaponSlotBox:
            slot.refresh()
    _refresh_core_module_box_row()


func _on_box(v: bool):
    print("BOXDBG on_box ", v)
    if not v:
        return
    show()
    var first_slot: WeaponSlotBox = $MarginContainer / PanelContainer / HBoxContainer / ScrollContainer / WeaponSlotContainer / WeaponSlotInBox2
    first_slot.button.grab_focus()
    refresh()



func _on_b_pressed():
    refresh()





func _on_show_info(str):
    var w_data: Dictionary = Game.weapon_current_stats.weapon_stats
    var raw_key: String = str(str)
    if raw_key.begins_with("CoreModule"):
        var target_mod: String = raw_key.substr("CoreModule:".length()) if raw_key.begins_with("CoreModule:") else _get_selectable_core_module_id()
        var info: Dictionary = _build_core_module_info(target_mod)
        item_type.text = "CORE MODULE"
        item_name.text = str(info["title"])
        spec.text = str(info["spec"])
        var core_att_slots: Array = attachments_slot_container.get_children()
        for slot: AttachmentSlot in core_att_slots:
            slot.refresh("CoreModule")
        return

    match str:
        "Revolver":
            item_type.text = "REVOLVER"
            item_name.text = "M500"
            var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
            var line2: String = tr("FIRE_RATE") + ": " + str(w_data[str]["fire_rate"])
            var line3: String = tr("MAGAZINE_SIZE") + ": " + str(w_data[str]["magazine_size"])
            var line4: String = tr("RELOAD_TIME") + ": " + str(w_data[str]["reload_time"])
            var line5: String = tr("RECOIL_STRENGTH") + ": " + str(w_data[str]["recoil_strength"])
            var line6: String = tr("KNOCKBACK") + ": " + str(w_data[str]["knockback"])
            var line7: String = tr("PENETRATION") + ": " + str(w_data[str]["penetration"])
            var line8: String = tr("MUZZLE_VELOCITY") + ": " + str(w_data[str]["muzzle_velocity"])
            var line9: String = tr("CRITICAL_RATE") + ": " + str(w_data[str]["critical_rate"])
            spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n" + line4 + "\n" + line5 + "\n" + line6 + "\n" + line7 + "\n" + line8 + "\n" + line9
        "SMG":
            item_type.text = "SMG"
            item_name.text = "MP7"
            var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
            var line2: String = tr("FIRE_RATE") + ": " + str(w_data[str]["fire_rate"])
            var line3: String = tr("MAGAZINE_SIZE") + ": " + str(w_data[str]["magazine_size"])
            var line4: String = tr("RELOAD_TIME") + ": " + str(w_data[str]["reload_time"])
            var line5: String = tr("RECOIL_STRENGTH") + ": " + str(w_data[str]["recoil_strength"])
            var line6: String = tr("KNOCKBACK") + ": " + str(w_data[str]["knockback"])
            var line7: String = tr("PENETRATION") + ": " + str(w_data[str]["penetration"])
            var line8: String = tr("MUZZLE_VELOCITY") + ": " + str(w_data[str]["muzzle_velocity"])
            var line9: String = tr("CRITICAL_RATE") + ": " + str(w_data[str]["critical_rate"])
            spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n" + line4 + "\n" + line5 + "\n" + line6 + "\n" + line7 + "\n" + line8 + "\n" + line9
        "Rifle":
            item_type.text = "RIFLE"
            item_name.text = "AK-74"
            var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
            var line2: String = tr("FIRE_RATE") + ": " + str(w_data[str]["fire_rate"])
            var line3: String = tr("MAGAZINE_SIZE") + ": " + str(w_data[str]["magazine_size"])
            var line4: String = tr("RELOAD_TIME") + ": " + str(w_data[str]["reload_time"])
            var line5: String = tr("RECOIL_STRENGTH") + ": " + str(w_data[str]["recoil_strength"])
            var line6: String = tr("KNOCKBACK") + ": " + str(w_data[str]["knockback"])
            var line7: String = tr("PENETRATION") + ": " + str(w_data[str]["penetration"])
            var line8: String = tr("MUZZLE_VELOCITY") + ": " + str(w_data[str]["muzzle_velocity"])
            var line9: String = tr("CRITICAL_RATE") + ": " + str(w_data[str]["critical_rate"])
            spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n" + line4 + "\n" + line5 + "\n" + line6 + "\n" + line7 + "\n" + line8 + "\n" + line9
        "Shotgun":
            item_type.text = "SHOTGUN"
            item_name.text = "M870"
            var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
            var line2: String = tr("FIRE_RATE") + ": " + str(w_data[str]["fire_rate"])
            var line3: String = tr("MAGAZINE_SIZE") + ": " + str(w_data[str]["magazine_size"])
            var line4: String = tr("RELOAD_TIME") + ": " + str(w_data[str]["reload_time"])
            var line5: String = tr("RECOIL_STRENGTH") + ": " + str(w_data[str]["recoil_strength"])
            var line6: String = tr("KNOCKBACK") + ": " + str(w_data[str]["knockback"])
            var line7: String = tr("PENETRATION") + ": " + str(w_data[str]["penetration"])
            var line8: String = tr("MUZZLE_VELOCITY") + ": " + str(w_data[str]["muzzle_velocity"])
            var line9: String = tr("CRITICAL_RATE") + ": " + str(w_data[str]["critical_rate"])
            spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n" + line4 + "\n" + line5 + "\n" + line6 + "\n" + line7 + "\n" + line8 + "\n" + line9
        "Sniper":
            item_type.text = "SNIPER"
            item_name.text = "TAC-50"
            var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
            var line2: String = tr("FIRE_RATE") + ": " + str(w_data[str]["fire_rate"])
            var line3: String = tr("MAGAZINE_SIZE") + ": " + str(w_data[str]["magazine_size"])
            var line4: String = tr("RELOAD_TIME") + ": " + str(w_data[str]["reload_time"])
            var line5: String = tr("RECOIL_STRENGTH") + ": " + str(w_data[str]["recoil_strength"])
            var line6: String = tr("KNOCKBACK") + ": " + str(w_data[str]["knockback"])
            var line7: String = tr("PENETRATION") + ": " + str(w_data[str]["penetration"])
            var line8: String = tr("MUZZLE_VELOCITY") + ": " + str(w_data[str]["muzzle_velocity"])
            var line9: String = tr("CRITICAL_RATE") + ": " + str(w_data[str]["critical_rate"])
            spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n" + line4 + "\n" + line5 + "\n" + line6 + "\n" + line7 + "\n" + line8 + "\n" + line9
        "Grenade":
            item_type.text = "GRENADE"
            item_name.text = "M67"
            var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
            var line2: String = tr("KNOCKBACK") + ": " + str(w_data[str]["knockback"])
            var line3: String = tr("CRITICAL_RATE") + ": " + str(w_data[str]["critical_rate"])
            var line4: String = tr("RANGE") + ": " + str(w_data[str]["range"])
            var line5: String = tr("TIMES") + ": " + str(w_data[str]["times"])
            spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n" + line4 + "\n" + line5
        "GrenadeLauncher":
            item_type.text = "GRENADELAUNCHER"
            item_name.text = "M32"
            var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
            var line2: String = tr("FIRE_RATE") + ": " + str(w_data[str]["fire_rate"])
            var line3: String = tr("MAGAZINE_SIZE") + ": " + str(w_data[str]["magazine_size"])
            var line4: String = tr("RELOAD_TIME") + ": " + str(w_data[str]["reload_time"])
            var line5: String = tr("RECOIL_STRENGTH") + ": " + str(w_data[str]["recoil_strength"])
            var line6: String = tr("KNOCKBACK") + ": " + str(w_data[str]["knockback"])
            var line7: String = tr("CRITICAL_RATE") + ": " + str(w_data[str]["critical_rate"])
            var line8: String = tr("RANGE") + ": " + str(w_data[str]["range"])
            var line9: String = tr("TIMES") + ": " + str(w_data[str]["times"])
            spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n" + line4 + "\n" + line5 + "\n" + line6 + "\n" + line7 + "\n" + line8 + "\n" + line9
        "RocketLauncher":
            item_type.text = "ROCKETLAUNCHER"
            item_name.text = "RPG-7"
            var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
            var line2: String = tr("FIRE_RATE") + ": " + str(w_data[str]["fire_rate"])
            var line3: String = tr("MAGAZINE_SIZE") + ": " + str(w_data[str]["magazine_size"])
            var line4: String = tr("RELOAD_TIME") + ": " + str(w_data[str]["reload_time"])
            var line5: String = tr("RECOIL_STRENGTH") + ": " + str(w_data[str]["recoil_strength"])
            var line6: String = tr("KNOCKBACK") + ": " + str(w_data[str]["knockback"])
            var line7: String = tr("CRITICAL_RATE") + ": " + str(w_data[str]["critical_rate"])
            var line8: String = tr("RANGE") + ": " + str(w_data[str]["range"])
            var line9: String = tr("TIMES") + ": " + str(w_data[str]["times"])
            spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n" + line4 + "\n" + line5 + "\n" + line6 + "\n" + line7 + "\n" + line8 + "\n" + line9
        "Melee":
            item_type.text = "MELEE_WEAPON"
            if Game.weapon_current_stats.quick_slot_5 == "Katana":
                var k_lv: int = maxi(1, int(Game.inventory_data.items.get("katana_level", 1)))
                var k_dmg: int = 40 + (k_lv - 1) * 12
                item_name.text = "%s (LV.%d)" % [tr("VALETTE_KATANA"), k_lv]
                var line1: String = tr("DAMAGE") + ": " + str(k_dmg)
                var line2: String = tr("KNOCKBACK") + ": " + "300"
                var line3: String = tr("CRITICAL_RATE") + ": " + "0.1"
                var infoline: String = tr("CHARGE_ATTACK_HINT")
                spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n\n" + infoline
            else:
                item_name.text = "LONGSWORD"
                var line1: String = tr("DAMAGE") + ": " + "20"
                var line2: String = tr("KNOCKBACK") + ": " + "200"
                var line3: String = tr("CRITICAL_RATE") + ": " + "0.1"
                spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n\n"

        "CoreModule":
            var active_id := _get_selectable_core_module_id()
            var info: Dictionary = _build_core_module_info(active_id)
            item_type.text = "CORE MODULE"
            item_name.text = str(info["title"])
            spec.text = str(info["spec"])

    var attachmentslots: Array = attachments_slot_container.get_children()
    for slot: AttachmentSlot in attachmentslots:
        slot.refresh(str)





func _on_visibility_changed() -> void :
    print("BOXDBG visible=", visible, " tampil=", is_visible_in_tree())
    if visible:
        Game.cursor.change_cursor(1)
    else:
        Game.cursor.check_weapon_cursor()
        Game.event_bus.open_box_prop.emit(false)


func _on_close_box_pressed() -> void :
    hide()

func _get_owned_core_modules() -> Array[String] :
    var owned: Array[String] = []
    if Game == null:
        return owned
    if Game.inventory_data != null and "items" in Game.inventory_data:
        for c_id: String in ["red_chain", "law_of_time_order", "golem_core", "tempest_arc", "abyssal_sovereign", "vital_ward", "gilded_surge", "crimson_eclipse", "frost_monolith", "seraphic_rail", "bone_reaper", "warchief_totem", "soul_lantern", "silver_waltz"]:
            if int(Game.inventory_data.items.get(c_id, 0)) > 0 and not Game.unlocked_core_modules.has(c_id):
                Game.unlocked_core_modules.append(c_id)
    for candidate_id: String in ["red_chain", "law_of_time_order", "golem_core", "tempest_arc", "abyssal_sovereign", "vital_ward", "gilded_surge", "crimson_eclipse", "frost_monolith", "seraphic_rail", "bone_reaper", "warchief_totem", "soul_lantern", "silver_waltz"]:
        var has_inv: bool = (Game.inventory_data != null and "items" in Game.inventory_data and int(Game.inventory_data.items.get(candidate_id, 0)) > 0)
        if has_inv or Game.unlocked_core_modules.has(candidate_id) or str(Game.equipped_core_module) == candidate_id:
            if not owned.has(candidate_id):
                owned.append(candidate_id)
    for raw_u in Game.unlocked_core_modules:
        var su: String = str(raw_u)
        if su != "" and not owned.has(su):
            owned.append(su)
    var eq_id: String = str(Game.equipped_core_module)
    if eq_id != "" and not owned.has(eq_id):
        owned.append(eq_id)
    if Game.has_meta("equipped_core_modules"):
        var equipped_modules: Variant = Game.get_meta("equipped_core_modules", [])
        if equipped_modules is Array:
            for raw_equipped in equipped_modules:
                var equipped_id: String = str(raw_equipped).strip_edges()
                if equipped_id != "" and not owned.has(equipped_id):
                    owned.append(equipped_id)
    var katana_id: String = str(Game.katana_core_module).strip_edges()
    if katana_id != "" and not owned.has(katana_id):
        owned.append(katana_id)
    return owned


func _has_red_chain_unlocked() -> bool :
    return not _get_owned_core_modules().is_empty()


func _resolve_core_module_icon(mod_id: String) -> Texture2D :
    var p := "res://characters/maou1sprite/chain.png"
    match mod_id:
        "law_of_time_order":
            p = "res://weapons_system/weapon_sprites/law_of_time.png"
        "golem_core":
            p = "res://weapons_system/weapon_sprites/golem_core.png"
        "tempest_arc":
            p = "res://weapons_system/weapon_sprites/tempest_arc.png"
        "abyssal_sovereign":
            p = "res://weapons_system/weapon_sprites/abyssal_sovereign.png"
        "vital_ward":
            p = "res://weapons_system/weapon_sprites/medical.png"
        "gilded_surge":
            p = "res://weapons_system/weapon_sprites/body_of_plunder.png"
        "crimson_eclipse":
            p = "res://weapons_system/weapon_sprites/Katana.png"
        "frost_monolith":
            p = "res://resources/UI/ice.png"
        "seraphic_rail":
            p = "res://weapons_system/weapon_sprites/matter_creation.png"
        "bone_reaper":
            p = "res://weapons_system/weapon_sprites/bone_reaper.png"
        "warchief_totem":
            p = "res://weapons_system/weapon_sprites/warchief_totem.png"
        "soul_lantern":
            p = "res://weapons_system/weapon_sprites/soul_lantern.png"
        "silver_waltz":
            p = "res://weapons_system/weapon_sprites/silver_waltz.png"
    if ResourceLoader.exists(p):
        return load(p) as Texture2D
    return null


func _get_selectable_core_module_id() -> String :
    if Game == null:
        return ""
    var eq := str(Game.equipped_core_module)
    if eq != "":
        return eq
    var owned := _get_owned_core_modules()
    if not owned.is_empty():
        return owned[0]
    return ""


func _ensure_core_module_box_row() -> void :
    if weapon_slot_container == null:
        return
    if _core_rows_box != null and is_instance_valid(_core_rows_box):
        return

    _core_rows_box = VBoxContainer.new()
    _core_rows_box.name = "CoreModuleSlotsContainer"
    _core_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _core_rows_box.add_theme_constant_override("separation", 4)
    weapon_slot_container.add_child(_core_rows_box)


func _get_equipped_core_list() -> Array[String] :
    var res: Array[String] = []
    if Game == null:
        return res
    if Game.has_meta("equipped_core_modules"):
        var raw_arr = Game.get_meta("equipped_core_modules")
        if raw_arr is Array:
            for item in raw_arr:
                var sid := str(item)
                if sid != "" and not res.has(sid):
                    res.append(sid)
                    if res.size() >= 2:
                        break
    if res.is_empty() and str(Game.equipped_core_module) != "":
        res.append(str(Game.equipped_core_module))
    return res

func _set_equipped_core_list(arr: Array[String]) -> void :
    if Game == null:
        return
    var trimmed: Array[String] = []
    for item in arr:
        var sid := str(item)
        if sid != "" and not trimmed.has(sid):
            trimmed.append(sid)
            if trimmed.size() >= 2:
                break
    Game.set_meta("equipped_core_modules", trimmed)
    var primary := trimmed[trimmed.size() - 1] if not trimmed.is_empty() else ""
    if Game != null and Game.katana_core_module != "" and trimmed.has(Game.katana_core_module):
        Game.set_katana_core_module("")
    Game.equip_core_module(primary)
    if Game.player != null and is_instance_valid(Game.player) and "core_module_slot" in Game.player:
        Game.player.core_module_slot = primary

func _toggle_equipped_core_max2(mod_id: String) -> bool :
    if Game == null or mod_id == "":
        return false
    var curr := _get_equipped_core_list()
    if curr.has(mod_id):
        var next_arr: Array[String] = []
        for item in curr:
            if item != mod_id:
                next_arr.append(item)
        _set_equipped_core_list(next_arr)
        return false
    else:
        if curr.size() >= 2:
            curr.pop_front()
        curr.append(mod_id)
        _set_equipped_core_list(curr)
        return true

func _refresh_core_module_box_row() -> void :
    _ensure_core_module_box_row()
    if _core_rows_box == null or not is_instance_valid(_core_rows_box):
        return

    for ch in _core_rows_box.get_children():
        _core_rows_box.remove_child(ch)
        ch.queue_free()

    var owned := _get_owned_core_modules()
    _core_rows_box.visible = not owned.is_empty()
    if owned.is_empty():
        return

    var eq_list := _get_equipped_core_list()
    var katana_id: String = Game.katana_core_module if (Game != null and "katana_core_module" in Game) else ""
    var has_katana: bool = false
    if Game != null and Game.weapon_current_stats != null:
        has_katana = (Game.weapon_current_stats.quick_slot_5 == "Katana") or (Game.weapon_current_stats.weapon_data.has("Katana") and int(Game.weapon_current_stats.weapon_data["Katana"].get("is_obtained", 0)) > 0)
    if not has_katana and Game != null and Game.inventory_data != null and int(Game.inventory_data.items.get("katana_level", 0)) > 0:
        has_katana = true
    var slot_style: StyleBox = load("res://shaders/weapon_slot.tres") as StyleBox if ResourceLoader.exists("res://shaders/weapon_slot.tres") else null
    var eq_icon_tex: Texture2D = load("res://resources/UI/icon/mouse_right_outline.png") as Texture2D if ResourceLoader.exists("res://resources/UI/icon/mouse_right_outline.png") else null

    for mod_id: String in owned:
        var is_eq: bool = eq_list.has(mod_id)
        var is_ktn: bool = (katana_id == mod_id)

        var row_panel := PanelContainer.new()
        row_panel.name = "CoreModuleSlot_%s" % mod_id
        row_panel.mouse_filter = Control.MOUSE_FILTER_STOP
        row_panel.self_modulate = Color(0.45, 0.36, 0.18, 1.0) if is_ktn else Color(0.252028, 0.252028, 0.252028, 1)
        if slot_style != null:
            row_panel.add_theme_stylebox_override("panel", slot_style)
        _core_rows_box.add_child(row_panel)

        var hb := HBoxContainer.new()
        hb.name = "HBoxContainer"
        hb.mouse_filter = Control.MOUSE_FILTER_PASS
        hb.custom_minimum_size = Vector2(360, 0)
        hb.add_theme_constant_override("separation", 4)
        row_panel.add_child(hb)

        var equip_rect := TextureRect.new()
        equip_rect.name = "Equip"
        equip_rect.custom_minimum_size = Vector2(40, 0)
        equip_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        equip_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
        equip_rect.texture = eq_icon_tex if (is_eq or is_ktn) else null
        equip_rect.modulate = Color(1.0, 0.78, 0.25, 1.0) if is_ktn else Color(1.0, 1.0, 1.0, 1.0)
        hb.add_child(equip_rect)

        var sprite_rect := TextureRect.new()
        sprite_rect.name = "WeaponSprite"
        sprite_rect.custom_minimum_size = Vector2(158 if has_katana else 234, 54)
        sprite_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        sprite_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        sprite_rect.mouse_filter = Control.MOUSE_FILTER_STOP
        sprite_rect.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
        sprite_rect.texture = _resolve_core_module_icon(mod_id)
        var btn := Button.new()
        sprite_rect.gui_input.connect(func(event: InputEvent) -> void:
            var is_click: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
            var is_touch: bool = (event is InputEventScreenTouch and event.pressed)
            if is_click or is_touch:
                _on_core_card_preview_pressed(mod_id, row_panel, btn)
                get_viewport().set_input_as_handled()
        )
        if mod_id in ["golem_core", "tempest_arc", "abyssal_sovereign"]:
            sprite_rect.modulate = Color(1.0, 1.0, 1.0, 1.0)
        elif mod_id == "law_of_time_order":
            sprite_rect.modulate = Color(0.92, 0.72, 1.0, 1.0)
        elif mod_id == "vital_ward":
            sprite_rect.modulate = Color(0.65, 1.0, 0.85, 1.0)
        elif mod_id == "gilded_surge":
            sprite_rect.modulate = Color(1.0, 0.88, 0.45, 1.0)
        else:
            sprite_rect.modulate = Color(1.0, 0.25, 0.25, 1.0)
        hb.add_child(sprite_rect)

        btn.name = "Button"
        btn.custom_minimum_size = Vector2(72, 32)
        btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        btn.mouse_filter = Control.MOUSE_FILTER_PASS
        btn.text = "REMOVE" if is_eq else "EQUIP"
        hb.add_child(btn)

        if has_katana:
            var ktn_btn := Button.new()
            ktn_btn.name = "KatanaBtn"
            ktn_btn.custom_minimum_size = Vector2(76, 32)
            ktn_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
            ktn_btn.mouse_filter = Control.MOUSE_FILTER_PASS
            ktn_btn.text = "LEPAS KTN" if is_ktn else "KATANA"
            ktn_btn.pressed.connect(_on_katana_core_btn_pressed.bind(mod_id))
            hb.add_child(ktn_btn)

        for sp_child in sprite_rect.get_children():
            if sp_child is Control:
                sp_child.mouse_filter = Control.MOUSE_FILTER_IGNORE
        var _last_wb_tap: Array[int] = [0]
        var hit_btn := Button.new()
        hit_btn.self_modulate = Color(1, 1, 1, 0)
        row_panel.add_child(hit_btn)
        row_panel.move_child(hit_btn, 0)
        hit_btn.pressed.connect(func() -> void: _on_core_card_preview_pressed(mod_id, row_panel, btn))
        row_panel.gui_input.connect(func(event: InputEvent) -> void:
            var is_click: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
            var is_touch: bool = (event is InputEventScreenTouch and event.pressed)
            if is_click or is_touch:
                var now_ms: int = Time.get_ticks_msec()
                if now_ms - _last_wb_tap[0] < 180:
                    return
                _last_wb_tap[0] = now_ms
                _on_core_card_preview_pressed(mod_id, row_panel, btn)
                get_viewport().set_input_as_handled()
        )
        row_panel.mouse_entered.connect(func() -> void:
            if not btn.has_focus():
                row_panel.self_modulate = Color(0.5, 0.5, 0.5, 1)
        )
        row_panel.mouse_exited.connect(func() -> void:
            if not btn.has_focus():
                row_panel.self_modulate = Color(0.25, 0.25, 0.25, 1)
        )
        btn.focus_entered.connect(func() -> void:
            row_panel.self_modulate = Color(1, 1, 1, 1)
            SoundManager.play_sfx("CursorMoveA")
            _on_show_info("CoreModule:" + mod_id)
        )
        btn.focus_exited.connect(func() -> void:
            row_panel.self_modulate = Color(0.25, 0.25, 0.25, 1)
        )
        btn.pressed.connect(_on_specific_core_box_btn_pressed.bind(mod_id))


func _on_katana_core_btn_pressed(mod_id: String) -> void :
    if Game == null or mod_id == "":
        return
    if Game.katana_core_module == mod_id:
        Game.set_katana_core_module("")
        SoundManager.play_sfx("UnequipWeapon")
    else:
        Game.set_katana_core_module(mod_id)
        SoundManager.play_sfx("EquipWeapon")
    _refresh_core_module_box_row()
    _on_show_info("CoreModule:" + mod_id)

func _on_core_card_preview_pressed(mod_id: String, row_panel: PanelContainer = null, focus_btn: Button = null) -> void :
    if mod_id == "":
        return
    if _core_rows_box != null and is_instance_valid(_core_rows_box):
        for ch in _core_rows_box.get_children():
            if ch is PanelContainer:
                var is_ktn_ch: bool = (Game != null and "katana_core_module" in Game and ch.name == "CoreModuleSlot_%s" % str(Game.katana_core_module))
                ch.self_modulate = Color(0.45, 0.36, 0.18, 1.0) if is_ktn_ch else Color(0.252028, 0.252028, 0.252028, 1)
    if row_panel != null and is_instance_valid(row_panel):
        row_panel.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
    if focus_btn != null and is_instance_valid(focus_btn):
        focus_btn.grab_focus()
    if SoundManager != null and SoundManager.has_method("play_sfx"):
        SoundManager.play_sfx("CursorMoveA")
    _on_show_info("CoreModule:" + mod_id)

func _on_specific_core_box_btn_pressed(mod_id: String) -> void :
    if Game == null or mod_id == "":
        return
    var now_equipped := _toggle_equipped_core_max2(mod_id)
    if now_equipped:
        SoundManager.play_sfx("EquipWeapon")
    else:
        SoundManager.play_sfx("UnequipWeapon")
    _refresh_core_module_box_row()
    if _core_rows_box != null and is_instance_valid(_core_rows_box):
        var target_row := _core_rows_box.get_node_or_null("CoreModuleSlot_%s" % mod_id)
        if target_row != null:
            var target_btn := target_row.get_node_or_null("HBoxContainer/Button") as Button
            if target_btn != null:
                target_btn.grab_focus()
    _on_show_info("CoreModule:" + mod_id)


var _md_panel: PanelContainer = null
var _md_soul_lbl: Label = null
var _md_core_lbl: Label = null

func _ensure_monster_drop_box() -> void:
    if Game == null or Game.inventory_data == null:
        return
    if _md_panel == null or not is_instance_valid(_md_panel):
        var btn := Button.new()
        btn.name = "MonsterDropTabBtn"
        btn.text = "MONSTER DROP"
        btn.position = Vector2(12, 12)
        btn.pressed.connect(_toggle_monster_drop_panel)
        add_child(btn)
        _md_panel = PanelContainer.new()
        _md_panel.name = "MonsterDropBoxPanel"
        _md_panel.position = Vector2(12, 46)
        _md_panel.custom_minimum_size = Vector2(310, 120)
        _md_panel.visible = false
        add_child(_md_panel)
        var vb := VBoxContainer.new()
        vb.add_theme_constant_override("separation", 8)
        _md_panel.add_child(vb)
        var h1 := HBoxContainer.new()
        h1.add_theme_constant_override("separation", 8)
        vb.add_child(h1)
        var icon1 := TextureRect.new()
        icon1.custom_minimum_size = Vector2(28, 28)
        icon1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        icon1.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        var tex1 := load("res://weapons_system/weapon_sprites/blessing_of_the_angel.png") as Texture2D
        if tex1 != null:
            icon1.texture = tex1
        h1.add_child(icon1)
        _md_soul_lbl = Label.new()
        h1.add_child(_md_soul_lbl)
        var h2 := HBoxContainer.new()
        h2.add_theme_constant_override("separation", 8)
        vb.add_child(h2)
        var icon2 := TextureRect.new()
        icon2.custom_minimum_size = Vector2(28, 28)
        icon2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        icon2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        var tex2 := load("res://weapons_system/weapon_sprites/law_of_time.png") as Texture2D
        if tex2 != null:
            icon2.texture = tex2
        h2.add_child(icon2)
        _md_core_lbl = Label.new()
        h2.add_child(_md_core_lbl)
    _refresh_monster_drop_box()

func _toggle_monster_drop_panel() -> void:
    if _md_panel != null and is_instance_valid(_md_panel):
        _md_panel.visible = not _md_panel.visible
        if _md_panel.visible:
            _refresh_monster_drop_box()

func _refresh_monster_drop_box() -> void:
    if Game == null or Game.inventory_data == null:
        return
    var soul_cnt := int(Game.inventory_data.items.get("monster_soul_fragment", 0))
    var core_cnt := int(Game.inventory_data.items.get("dark_crystal_core", 0))
    if _md_soul_lbl != null:
        _md_soul_lbl.text = "Fragmen Jiwa Monster: %d" % soul_cnt
    if _md_core_lbl != null:
        _md_core_lbl.text = "Inti Kristal Gelap: %d" % core_cnt

func _build_core_module_info(mod_id: String) -> Dictionary:
    var lv: int = maxi(1, int(Game.inventory_data.items.get(mod_id, 1))) if (Game != null and Game.inventory_data != null) else 1
    var eq_list: Array[String] = []
    if Game != null and Game.has_meta("equipped_core_modules"):
        var raw_ec = Game.get_meta("equipped_core_modules")
        if raw_ec is Array:
            for e in raw_ec:
                eq_list.append(str(e))
    if eq_list.is_empty() and Game != null and str(Game.equipped_core_module) != "":
        eq_list.append(str(Game.equipped_core_module))

    var ktn_core: String = Game.katana_core_module if (Game != null and "katana_core_module" in Game) else ""
    var is_on_katana: bool = (ktn_core == mod_id)

    var active_blessings: Array[String] = []
    if Game != null and Game.inventory_data != null:
        var b_arr = Game.inventory_data.items.get("noa_active_blessings", [])
        if b_arr is Array:
            for b in b_arr:
                if b is Dictionary:
                    active_blessings.append(str(b.get("type", "")).to_lower())

    var title := mod_id.to_upper()
    var stats_txt := ""
    var synergies: Array[Array] = []
    var noa_syn := ""
    var katana_fc_txt := ""

    match mod_id:
        "red_chain":
            title = "RANTAI MERAH (LV.%d)" % lv
            stats_txt = "Damage: %d (+20/lv), 3 target | Serangan ke-4: hujan rantai | CD: 1.05s" % (100 + (lv - 1) * 20)
            synergies = [["tempest_arc", "Crimson Thunderbolt (+2 pantulan petir)"], ["seraphic_rail", "Judgment Piercer (+30% dmg laser)"], ["crimson_eclipse", "Bloodbound Reaver (tebasan sabit bleed)"]]
            noa_syn = "Might: +1 Lv | Chrono: -0.20s CD | Vitality: +1 HP/4 hit | Avarice: +15 koin/kill"
            katana_fc_txt = "Crimson Lash Pull: Rantai merah 340px menarik musuh ke titik tebasan."
        "law_of_time_order":
            title = "LAW OF TIME ORDER (LV.%d)" % lv
            stats_txt = "Segel: %d | Orb: %d | Laser serangan ke-3: %d | CD: 1.15s\nEfek: Segel stasis (slow 75%% 1.2s) + 12 bola arah jam. Tembakan ke-3: Menara Waktu menyapu laser 180 derajat." % [110 + (lv - 1) * 20, 35 + (lv - 1) * 7, 85 + (lv - 1) * 16]
            synergies = [["abyssal_sovereign", "Event Horizon Paradox (+25% dmg & radius)"], ["frost_monolith", "Absolute Zero Stasis (beku +25% dmg)"], ["seraphic_rail", "Chrono Prism Beam (laser pecah 3 arah)"]]
            noa_syn = "Might: +20% radius & bola besar | Chrono: +1 Lv | Vitality: Time Stop penuh 1.0s | Avarice: -12% CD semua Core & koin"
            katana_fc_txt = "Temporal Severance: Time Stop singkat (%.2fs) pada musuh tertebas + ledakan waktu." % (1.6 + float(lv - 1) * 0.15)
        "golem_core":
            var q_dmg: int = 84 + (lv - 1) * 18
            title = "GOLEM CORE (LV.%d)" % lv
            stats_txt = "Pilar: %d | Gempa: %d (+18/lv) | KB: 220 | CD: 1.40s\nEfek: Menjatuhkan pilar granit & gelombang gempa." % [int(round(float(q_dmg) * 1.25)), q_dmg]
            synergies = [["frost_monolith", "Glacial Tectonic (+45 dmg target beku)"], ["vital_ward", "Bastion Sanctuary (pulse hijau & KB 320)"], ["crimson_eclipse", "Shatter Cleave (sabit merah area)"]]
            noa_syn = "Might: +1 Lv & KB 300 | Chrono: -0.20s CD | Vitality: +1 HP (>=3 hit) | Avarice: 35% +20 koin"
            katana_fc_txt = "Tectonic Cleave: 3 pilar granit beruntun + gempa stun 0.8s & KB 320."
        "tempest_arc":
            title = "TEMPEST ARC (LV.%d)" % lv
            stats_txt = "Petir: %d (+14/lv) | Pantul: %d (+10/lv) | CD: 1.15s\nEfek: Sambaran petir sian memantul hingga 4 musuh." % [68 + (lv - 1) * 14, 48 + (lv - 1) * 10]
            synergies = [["red_chain", "Crimson Thunderbolt (+2 pantulan petir)"], ["frost_monolith", "Superconduct Storm (+30% dmg & slow)"], ["gilded_surge", "Arcane Mint (+6 koin per pantulan)"]]
            noa_syn = "Might: +1 Lv | Chrono: +1 pantulan | Vitality: +15% gerak singkat | Avarice: +5 koin/hit"
            katana_fc_txt = "Thunderclap Flash: Sambaran petir memantul hingga 5 musuh dari target tertebas."
        "abyssal_sovereign":
            title = "ABYSSAL SOVEREIGN (LV.%d)" % lv
            stats_txt = "Ledakan Void: %d (+22/lv) | Radius: 95-120 | CD: 1.55s\nEfek: Lubang hitam gerhana menyedot musuh lalu meledak." % (105 + (lv - 1) * 22)
            synergies = [["law_of_time_order", "Event Horizon Paradox (+25% dmg & radius)"], ["crimson_eclipse", "Void Harvest (+30% dmg & tebasan)"], ["gilded_surge", "Midas Singularity (6 keping emas & +18 koin)"]]
            noa_syn = "Might: +30% tarik | Chrono: +1 Lv & -15% CD | Vitality: +1 HP (>=4 hit) | Avarice: +25% koin"
            katana_fc_txt = "Eclipse Singularity: Lubang hitam gerhana menyedot musuh lalu meledak."
        "vital_ward":
            title = "VITAL WARD (LV.%d)" % lv
            stats_txt = "Damage Pulse: %d (+16/lv) | Radius: 130 | CD: 1.80s\nEfek: Cincin energi hijau pendorong musuh & heal +1 HP/6 siklus." % (80 + (lv - 1) * 16)
            synergies = [["golem_core", "Bastion Sanctuary (pulse instan & KB 320)"], ["seraphic_rail", "Aegis Halo (3 sinar cahaya & heal 2x cepat)"], ["gilded_surge", "Blessed Treasury (-0.35s CD per 100 koin)"]]
            noa_syn = "Might: Radius 165px | Chrono: +10 energi | Vitality: CD 1.35s & heal/4 siklus | Avarice: +12 koin"
            katana_fc_txt = "Emerald Siphon Slash: Gelombang hijau & heal +1 HP (kena >=2 musuh / Boss)."
        "gilded_surge":
            title = "GILDED SURGE (LV.%d)" % lv
            stats_txt = "Damage: %d x3 (+14/lv) | +8 Koin/tembak | CD: 1.05s\nEfek: Kipas 3 proyektil emas (+1%% dmg tiap 100 koin)." % (58 + (lv - 1) * 14)
            synergies = [["tempest_arc", "Arcane Mint (+6 koin per pantulan)"], ["abyssal_sovereign", "Midas Singularity (semburan 6 keping emas)"], ["vital_ward", "Blessed Treasury (+20% dmg & -CD Ward)"]]
            noa_syn = "Might: Tembus +1 musuh | Chrono: -0.15s CD | Vitality: +1 HP/150 koin | Avarice: 5 proyektil & 2x koin"
            katana_fc_txt = "Golden Harvest Arc: Kipas 5 bilah emas & +%d koin per musuh tertebas." % (25 + (lv - 1) * 5)
        "crimson_eclipse":
            title = "CRIMSON ECLIPSE (LV.%d)" % lv
            stats_txt = "Tebasan: %d (+16/lv) + %d Bleed | Radius: 125 | CD: 1.20s\nEfek: Sabit bulan merah melingkar & pendarahan tertunda." % [78 + (lv - 1) * 16, 15 + lv * 3]
            synergies = [["red_chain", "Bloodbound Reaver (sabit di target rantai)"], ["golem_core", "Shatter Cleave (sabit di titik pilar)"], ["abyssal_sovereign", "Void Harvest (+30% dmg & tebasan vortex)"]]
            noa_syn = "Might: +1 Lv | Chrono: Radius 150px | Vitality: +1 HP/8 hit | Avarice: +10 koin/tebasan"
            katana_fc_txt = "Blood Moon Dance: 3 gelombang sabit merah 360 derajat + bleed tertunda."
        "frost_monolith":
            title = "FROST MONOLITH (LV.%d)" % lv
            stats_txt = "Impact: %d (+22/lv) + %d Serpihan | Radius: 110 | CD: 1.35s\nEfek: Obelisk es pembeku musuh & ledakan serpihan." % [64 + (lv - 1) * 15, 42 + (lv - 1) * 10]
            synergies = [["law_of_time_order", "Absolute Zero Stasis (beku +25% dmg)"], ["golem_core", "Glacial Tectonic (+45 dmg hancurkan es)"], ["tempest_arc", "Superconduct Storm (+30% dmg petir)"]]
            noa_syn = "Might: 6 serpihan es | Chrono: Beku lebih pekat | Vitality: +1 HP (>=3 beku) | Avarice: +18 koin/pecah"
            katana_fc_txt = "Glacial Horizon: Membekukan musuh tertebas 2.0s & menyebar serpihan es."
        "seraphic_rail":
            title = "SERAPHIC RAIL (LV.%d)" % lv
            stats_txt = "Damage Laser: %d (+26/lv) | Jarak: 560 | CD: 1.65s\nEfek: Berkas laser suci menembus seluruh musuh segaris." % (135 + (lv - 1) * 26)
            synergies = [["red_chain", "Judgment Piercer (+30% dmg laser)"], ["law_of_time_order", "Chrono Prism Beam (pecah 3 sinar)"], ["vital_ward", "Aegis Halo (3 sinar mini & heal cepat)"]]
            noa_syn = "Might: Lebar 40px | Chrono: -0.25s CD | Vitality: +1 HP (>=3 tembus) | Avarice: +8 koin/tembus"
            katana_fc_txt = "Judgment Horizon Beam: Laser suci 620px menembus seluruh musuh segaris."

        "bone_reaper":
            title = "BONE REAPER (LV.%d)" % lv
            stats_txt = "Damage: %d (+16/lv) x4 tebasan | Radius: 95 | CD: 4.0s\nEfek: Dua pedang tulang berputar mengelilingi pemain selama 2 detik." % (55 + (lv - 1) * 12)
            synergies = [["crimson_eclipse", "Reaper's Harvest (+30% dmg)"]]
            noa_syn = "Might: +1 Lv | Chrono: CD 3.2s | Vitality: heal kecil (>=3 kena) | Avarice: +3 koin/tebasan"
            katana_fc_txt = "Bone Whirl: Putaran pedang tulang 360 derajat (radius 150) menebas semua musuh sekitar."
        "warchief_totem":
            title = "WARCHIEF TOTEM (LV.%d)" % lv
            stats_txt = "Damage: %d/dtk (+10/lv) | Radius: 130 | Durasi: 5s | CD: 10.0s\nEfek: Totem api ditancapkan di posisi pemain dan membakar musuh sekitar tiap detik." % (42 + (lv - 1) * 10)
            synergies = [["golem_core", "Earthen Bonfire (+30% dmg)"]]
            noa_syn = "Might: +1 Lv | Chrono: CD 8.0s | Vitality: heal kecil (>=3 kena) | Avarice: +2 koin/kena"
            katana_fc_txt = "Warchief Bonfire: Api unggun di depan tebasan membakar 3 kali (radius 110)."
        "soul_lantern":
            title = "SOUL LANTERN (LV.%d)" % lv
            stats_txt = "Damage: %d/bola (+14/lv) x3 bola | CD: 5.0s\nEfek: Tiga bola jiwa mengejar musuh terdekat." % (58 + (lv - 1) * 14)
            synergies = [["law_of_time_order", "Spirit Hourglass (+2 bola jiwa)"]]
            noa_syn = "Might: +1 Lv | Chrono: CD 4.0s | Vitality: 20% heal/bola | Avarice: +4 koin/bola"
            katana_fc_txt = "Soul Barrage: 5 bola jiwa menghantam 5 musuh terdekat."
        "silver_waltz":
            title = "SILVER WALTZ (LV.%d)" % lv
            stats_txt = "Tebasan: %d | Jurus ke-3: 9x%d + petir %d | CD: 2.20s\nEfek: Dimensional Waltz menebas hingga 4 target terdekat (jangkauan 440). Aktivasi ke-3 memicu 9 tebasan area dan sambaran petir Valette (radius 175) dengan PARALYZE selama 0,8 detik." % [130 + (lv - 1) * 22, 25 + (lv - 1) * 5, 200 + (lv - 1) * 30]

            synergies = [["tempest_arc", "Storm Waltz (6 target, +25% dmg & 3 pantulan petir)"]]
            noa_syn = "Might: +1 Lv & +25% area | Chrono: CD 1.75s | Vitality: +1 HP (>=6 hit kombo) | Avarice: +6 koin/tebasan & +25 koin petir"
            katana_fc_txt = "Ninefold Lightning Iaido: Mengunci titik depan lalu memicu 9 tebasan kilat + sambaran petir raksasa (PARALYZE 0,8 detik)."

    # rarity_tag
    if mod_id == "law_of_time_order":
        title = "[LEGENDARY] " + title
        stats_txt = "[color=gold]LEGENDARY[/color]\n" + stats_txt
    elif mod_id in ["red_chain", "silver_waltz"]:
        title = "[EPIC] " + title
        stats_txt = "[color=violet]EPIC[/color]\n" + stats_txt
    if is_on_katana:
        title += " [KATANA]"

    var syn_lines: Array[String] = []
    for pair in synergies:
        var partner_id: String = str(pair[0])
        var desc_s: String = str(pair[1])
        if eq_list.has(partner_id):
            syn_lines.append("[color=green] [AKTIF] %s[/color]" % desc_s)
        else:
            syn_lines.append(" %s" % desc_s)

    var noa_prefix := "[color=yellow]Sinergi Noa (AKTIF):[/color]" if not active_blessings.is_empty() else "Sinergi Noa:"
    var ktn_prefix := "[color=orange]Full Charge Katana [TERPASANG]:[/color]" if is_on_katana else "[color=orange]Full Charge Katana:[/color]"
    var full_spec := "%s\n\n%s %s\n\n[color=cyan]Sinergi Core (Pasang 2 Core):[/color]\n%s\n\n%s %s" % [
        stats_txt, ktn_prefix, katana_fc_txt, "\n".join(syn_lines), noa_prefix, noa_syn
    ]
    return {"title": title, "spec": full_spec}
