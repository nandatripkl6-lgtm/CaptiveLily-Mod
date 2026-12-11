extends Control

@onready var weaponpage: VBoxContainer = $MarginContainer / PanelContainer / HBoxContainer / TabContainer / WEAPON
@onready var des_panel: VBoxContainer = %DesPanel
@onready var attachmentpage: GridContainer = $MarginContainer / PanelContainer / HBoxContainer / TabContainer / ATTACHMENT

const TAB_PANEL_SIZE := Vector2(517, 464)
const GRID_CARD_SIZE := Vector2(163, 62)

var _core_panel: PanelContainer = null
var _core_tab_page: GridContainer = null
var _core_tab_status_label: Label = null
var _core_tab_action_btn: Button = null
var _core_tab_list_box: VBoxContainer = null
var _core_status_label: Label = null
var _core_btn: Button = null

func _ready() -> void :
    var shop_master = get_tree().get_first_node_in_group("shop_master")
    if shop_master:
        shop_master.shop.connect(_on_shop)

    for slot in weaponpage.get_children():
        slot.b_pressed.connect(_on_b_pressed)
        slot.show_description.connect(_on_show_description)
    for aslot in attachmentpage.get_children():
        aslot.b_pressed.connect(_on_b_pressed)
        aslot.show_description.connect(_on_show_description)


func _get_card_style() -> StyleBox :
    if ResourceLoader.exists("res://shaders/weapon_slot.tres"):
        return load("res://shaders/weapon_slot.tres") as StyleBox
    return null

func _ensure_core_module_ui() -> void :
    if _core_panel != null and is_instance_valid(_core_panel):
        _core_panel.visible = false

    var tab_cont := get_node_or_null("MarginContainer/PanelContainer/HBoxContainer/TabContainer") as TabContainer
    if tab_cont == null:
        tab_cont = find_child("TabContainer", true, false) as TabContainer
    if tab_cont == null:
        return

    if _core_tab_page == null or not is_instance_valid(_core_tab_page):
        var existing_node := tab_cont.get_node_or_null("CORE MODULE")
        if existing_node != null and not (existing_node is GridContainer):
            tab_cont.remove_child(existing_node)
            existing_node.queue_free()
            existing_node = null

        if existing_node is GridContainer:
            _core_tab_page = existing_node as GridContainer
        else:
            _core_tab_page = GridContainer.new()
            _core_tab_page.name = "CORE MODULE"
            tab_cont.add_child(_core_tab_page)

        _core_tab_page.columns = 3
        _core_tab_page.custom_minimum_size = TAB_PANEL_SIZE
        _core_tab_page.size_flags_horizontal = Control.SIZE_FILL
        _core_tab_page.size_flags_vertical = Control.SIZE_FILL
        _core_tab_page.add_theme_constant_override("h_separation", 14)
        _core_tab_page.add_theme_constant_override("v_separation", 18)


func _resolve_shop_core_icon(mod_id: String) -> Texture2D :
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

func _sync_unlocked_core_modules() -> void :
    if Game == null:
        return
    if Game.inventory_data != null and "items" in Game.inventory_data:
        for cid: String in ["red_chain", "law_of_time_order", "golem_core", "tempest_arc", "abyssal_sovereign", "vital_ward", "gilded_surge", "crimson_eclipse", "frost_monolith", "seraphic_rail", "bone_reaper", "warchief_totem", "soul_lantern", "silver_waltz"]:
            if int(Game.inventory_data.items.get(cid, 0)) > 0:
                if not Game.unlocked_core_modules.has(cid):
                    Game.unlocked_core_modules.append(cid)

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

func _refresh_core_module_ui() -> void :
    _sync_unlocked_core_modules()
    if _core_panel != null and is_instance_valid(_core_panel):
        _core_panel.visible = false
    if _core_tab_page == null or not is_instance_valid(_core_tab_page):
        return

    for ch in _core_tab_page.get_children():
        ch.queue_free()

    var mods_list: Array[String] = []
    for raw_m in Game.unlocked_core_modules:
        var sm := str(raw_m)
        if sm != "" and not mods_list.has(sm):
            mods_list.append(sm)

    var eq_list := _get_equipped_core_list()
    var equipped: String = eq_list[eq_list.size() - 1] if not eq_list.is_empty() else str(Game.equipped_core_module)
    for eq_m in eq_list:
        if eq_m != "" and not mods_list.has(eq_m):
            mods_list.append(eq_m)

    var card_style := _get_card_style()

    for mid: String in mods_list:
        var is_eq := eq_list.has(mid)

        var card := PanelContainer.new()
        var is_ktn: bool = (Game != null and "katana_core_module" in Game and Game.katana_core_module == mid)
        card.custom_minimum_size = GRID_CARD_SIZE
        card.self_modulate = Color(1.0, 1.0, 1.0, 1.0) if is_eq else (Color(0.55, 0.42, 0.18, 1.0) if is_ktn else Color(0.252028, 0.252028, 0.252028, 1.0))
        if card_style != null:
            card.add_theme_stylebox_override("panel", card_style)

        card.mouse_filter = Control.MOUSE_FILTER_STOP
        var hb := HBoxContainer.new()
        hb.mouse_filter = Control.MOUSE_FILTER_PASS
        hb.add_theme_constant_override("separation", 4)
        card.add_child(hb)

        var logo_rect := TextureRect.new()
        logo_rect.custom_minimum_size = Vector2(76, 54)
        logo_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
        logo_rect.texture = _resolve_shop_core_icon(mid)
        logo_rect.modulate = Color(0.92, 0.72, 1.0, 1.0) if mid == "law_of_time_order" else (Color(0.45, 1.0, 0.65, 1.0) if mid == "vital_ward" else (Color(1.0, 0.88, 0.32, 1.0) if mid == "gilded_surge" else (Color(1.0, 0.28, 0.48, 1.0) if mid == "crimson_eclipse" else (Color(0.55, 0.90, 1.0, 1.0) if mid == "frost_monolith" else (Color(1.0, 0.96, 0.72, 1.0) if mid == "seraphic_rail" else (Color(1.0, 0.25, 0.25, 1.0) if mid == "red_chain" else Color(1.0, 1.0, 1.0, 1.0)))))))
        hb.add_child(logo_rect)

        var btn := Button.new()
        btn.custom_minimum_size = Vector2(62, 30)
        btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        btn.clip_text = true
        btn.text = "LEPAS" if is_eq else ("KTN->PLY" if is_ktn else "PASANG")
        btn.pressed.connect(_on_specific_core_module_pressed.bind(mid))
        hb.add_child(btn)

        var _last_tap: Array[int] = [0]
        card.gui_input.connect(func(event: InputEvent) -> void:
            var is_click: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
            var is_touch: bool = (event is InputEventScreenTouch and event.pressed)
            if is_click or is_touch:
                var now_ms: int = Time.get_ticks_msec()
                if now_ms - _last_tap[0] < 180:
                    return
                _last_tap[0] = now_ms
                _on_specific_core_module_pressed(mid)
        )
        card.mouse_entered.connect(func() -> void:
            if not btn.has_focus() and str(Game.equipped_core_module) != mid:
                card.self_modulate = Color(0.55, 0.55, 0.55, 1.0)
        )
        card.mouse_exited.connect(func() -> void:
            if not btn.has_focus():
                card.self_modulate = Color(1.0, 1.0, 1.0, 1.0) if str(Game.equipped_core_module) == mid else Color(0.252028, 0.252028, 0.252028, 1.0)
        )
        btn.focus_entered.connect(func() -> void:
            card.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
            SoundManager.play_sfx("CursorMoveA")
            if des_panel != null and des_panel.has_method("show_des"):
                des_panel.show_des("CoreModule:" + mid)
        )
        btn.focus_exited.connect(func() -> void:
            card.self_modulate = Color(1.0, 1.0, 1.0, 1.0) if str(Game.equipped_core_module) == mid else Color(0.252028, 0.252028, 0.252028, 1.0)
        )

        _core_tab_page.add_child(card)


func _on_specific_core_module_pressed(mod_id: String) -> void :
    if Game == null or mod_id == "":
        return
    _sync_unlocked_core_modules()
    var now_equipped := _toggle_equipped_core_max2(mod_id)
    if now_equipped:
        SoundManager.play_sfx("EquipWeapon")
    else:
        SoundManager.play_sfx("UnequipWeapon")
    if des_panel != null and des_panel.has_method("show_des"):
        des_panel.show_des("CoreModule:" + mod_id)


func _on_core_module_btn_pressed() -> void :
    if Game == null:
        return
    _sync_unlocked_core_modules()
    if Game.equipped_core_module != "":
        _on_specific_core_module_pressed(str(Game.equipped_core_module))
    elif not Game.unlocked_core_modules.is_empty():
        _on_specific_core_module_pressed(str(Game.unlocked_core_modules[0]))


func _on_shop():
    show()
    refresh_all_slot()
    $MarginContainer / PanelContainer / HBoxContainer / TabContainer.current_tab = 0
    var weapons = $MarginContainer / PanelContainer / HBoxContainer / TabContainer / WEAPON.get_children()
    for weapon in weapons:
        if weapon.visible:
            weapon.button.grab_focus()
            break


func _on_b_pressed():
    refresh_all_slot()

func _on_show_description(str2):
    des_panel.show_des(str2)

func refresh_all_slot():
    for slot in weaponpage.get_children():
        slot.refresh()
    for aslot in attachmentpage.get_children():
        aslot.refresh()


func _on_visibility_changed() -> void :
    if visible:
        Game.cursor.change_cursor(1)
        SoundManager.play_sfx("OpenShop")
    else:
        Game.cursor.check_weapon_cursor()


func _on_close_shop_pressed() -> void :
    hide()

func _ensure_monster_drop_tab() -> void:
    var tab_cont := find_child("TabContainer", true, false) as TabContainer
    if tab_cont == null or Game == null or Game.inventory_data == null:
        return

    var existing_drop := tab_cont.get_node_or_null("MONSTER DROP")
    if existing_drop != null and not (existing_drop is GridContainer):
        tab_cont.remove_child(existing_drop)
        existing_drop.queue_free()
        existing_drop = null

    var drop_tab: GridContainer
    if existing_drop is GridContainer:
        drop_tab = existing_drop as GridContainer
    else:
        drop_tab = GridContainer.new()
        drop_tab.name = "MONSTER DROP"
        tab_cont.add_child(drop_tab)

    drop_tab.columns = 3
    drop_tab.custom_minimum_size = TAB_PANEL_SIZE
    drop_tab.size_flags_horizontal = Control.SIZE_FILL
    drop_tab.size_flags_vertical = Control.SIZE_FILL
    drop_tab.add_theme_constant_override("h_separation", 14)
    drop_tab.add_theme_constant_override("v_separation", 18)

    for ch in drop_tab.get_children():
        ch.queue_free()

    var card_style := _get_card_style()
    var drop_items := [
        {
            "id": "monster_soul_fragment",
            "icon": "res://weapons_system/weapon_sprites/blessing_of_the_angel.png",
        },
        {
            "id": "dark_crystal_core",
            "icon": "res://weapons_system/weapon_sprites/law_of_time.png",
        },
    ]

    for item_info in drop_items:
        var drop_id: String = item_info["id"]
        var cnt: int = int(Game.inventory_data.items.get(drop_id, 0))

        var card := PanelContainer.new()
        card.custom_minimum_size = GRID_CARD_SIZE
        card.self_modulate = Color(0.252028, 0.252028, 0.252028, 1.0)
        if card_style != null:
            card.add_theme_stylebox_override("panel", card_style)

        var logo_rect := TextureRect.new()
        logo_rect.custom_minimum_size = Vector2(140, 54)
        logo_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        logo_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
        logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
        var tex := load(item_info["icon"]) as Texture2D
        if tex != null:
            logo_rect.texture = tex
        if cnt <= 0:
            logo_rect.modulate = Color(0.45, 0.45, 0.45, 0.85)
        card.add_child(logo_rect)

        card.gui_input.connect(func(event: InputEvent) -> void:
            if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
                SoundManager.play_sfx("CursorMoveA")
                if des_panel != null and des_panel.has_method("show_des"):
                    des_panel.show_des("MonsterDrop:" + drop_id)
        )
        card.mouse_entered.connect(func() -> void:
            card.self_modulate = Color(0.65, 0.65, 0.65, 1.0)
        )
        card.mouse_exited.connect(func() -> void:
            card.self_modulate = Color(0.252028, 0.252028, 0.252028, 1.0)
        )

        drop_tab.add_child(card)
