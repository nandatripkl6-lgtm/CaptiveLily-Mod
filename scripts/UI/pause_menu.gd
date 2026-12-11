extends Control


@onready var sfx: HSlider = $SettingMenu / GridContainer / SFX
@onready var bgm: HSlider = $SettingMenu / GridContainer / BGM
@onready var voice: HSlider = $SettingMenu / GridContainer / Voice
@onready var language: OptionButton = $SettingMenu / GridContainer / Language


func _ready() -> void :
    refresh_setting()
    hide()
    if Game != null and Game.is_endless_mode and $Menu.get_node_or_null("EndlessRestBtn") == null:
        var rest_btn := Button.new()
        rest_btn.name = "EndlessRestBtn"
        rest_btn.text = "Simpan & Istirahat (Endless)"
        rest_btn.pressed.connect(_on_endless_save_and_rest_pressed)
        $Menu.add_child(rest_btn)
    if Game != null and Game.is_endless_mode:
        if $Menu.get_node_or_null("EndlessStatusLabel") == null:
            var st_lbl := Label.new()
            st_lbl.name = "EndlessStatusLabel"
            st_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            $Menu.add_child(st_lbl)
        _refresh_endless_status_info()
        if $Menu.get_node_or_null("EndlessResetCpBtn") == null:
            var rst_btn := Button.new()
            rst_btn.name = "EndlessResetCpBtn"
            rst_btn.text = "Reset Checkpoint (Wave 1)"
            rst_btn.pressed.connect(_on_endless_reset_checkpoint_pressed)
            $Menu.add_child(rst_btn)
    for button in $Menu.get_children():
        if button is Button:
            button.mouse_entered.connect(button.grab_focus)


func _on_resume_pressed() -> void :
    hide()


func _on_setting_pressed() -> void :
    $Menu.hide()
    $SettingMenu.show()


func refresh_setting():
    sfx.value = SoundManager.get_volume(1)
    bgm.value = SoundManager.get_volume(2)
    voice.value = SoundManager.get_volume(3)
    match TranslationServer.get_locale():
        "en":
            language.select(0)
        "ja":
            language.select(1)
        "zh_CN":
            language.select(2)
        "zh_TW":
            language.select(3)
        "ko":
            language.select(4)
        "id":
            language.select(5)

func _unhandled_input(event: InputEvent) -> void :
    if $SettingMenu.visible and event.is_action_pressed("escape"):
        get_viewport().set_input_as_handled()
        $SettingMenu.hide()
        $Menu.show()
        $Menu / Resume.grab_focus()


func show_panel():
    var panel = load("res://UI/back_to_title_panel.tscn").instantiate()
    add_child(panel)

func _on_back_to_title_pressed() -> void :
    if Game.in_gallary_mode:
        Game.back_to_title()
    else:
        show_panel()


func _on_visibility_changed() -> void :
    get_tree().paused = visible
    if visible:
        Game.cursor.change_cursor(-1)
        $Menu / Resume.grab_focus()
        $Item.refresh()
        $"../LevelLabel".show_level()
    else:
        Game.cursor.check_weapon_cursor()
        $"../LevelLabel".hide()


func _on_sfx_value_changed(value: float) -> void :
    SoundManager.set_volume(1, value)


func _on_bgm_value_changed(value: float) -> void :
    SoundManager.set_volume(2, value)


func _on_voice_value_changed(value: float) -> void :
    SoundManager.set_volume(3, value)



func _on_sfx_drag_ended(value_changed: bool) -> void :
    Config.ini_set_preference("SFX", sfx.value)


func _on_bgm_drag_ended(value_changed: bool) -> void :
    Config.ini_set_preference("BGM", bgm.value)


func _on_voice_drag_ended(value_changed: bool) -> void :
    Config.ini_set_preference("Voice", voice.value)


func _on_language_item_selected(index: int) -> void :
    match index:
        0:
            TranslationServer.set_locale("en")
            Config.ini_set_preference("Language", 0)

        1:
            TranslationServer.set_locale("ja")
            Config.ini_set_preference("Language", 1)
        2:
            TranslationServer.set_locale("zh_CN")
            Config.ini_set_preference("Language", 2)
        3:
            TranslationServer.set_locale("zh_TW")
            Config.ini_set_preference("Language", 3)
        4:
            TranslationServer.set_locale("ko")
            Config.ini_set_preference("Language", 4)
        5:
            TranslationServer.set_locale("id")
            Config.ini_set_preference("Language", 5)


func _on_button_pressed() -> void :
    $SettingMenu.hide()
    $Menu.show()

func _on_endless_save_and_rest_pressed() -> void:
    var lvl := get_tree().current_scene
    var saved: bool = false
    if lvl != null and lvl.has_method("save_and_rest_endless"):
        lvl.call("save_and_rest_endless")
        saved = true
    elif Game != null and Game.is_endless_mode and Game.has_method("save_endless_checkpoint_snapshot"):
        var active_wave: int = int(Game.endless_wave)
        var target_cp: int = active_wave if (active_wave >= 5 and active_wave % 5 == 0) else int(active_wave / 5) * 5
        if target_cp >= 5:
            saved = Game.save_endless_checkpoint_snapshot(target_cp, int(Game.endless_kills))
        if saved and has_method("_refresh_endless_status_info"):
            _refresh_endless_status_info()
    if not saved:
        push_warning("[ENDLESS_SAVE] Save & Rest tidak menemukan checkpoint aktif atau gagal menyimpan.")
    visible = false
    get_tree().paused = false
    if Game != null:
        Game.pause = false
func _refresh_endless_status_info() -> void:
    var st_lbl := $Menu.get_node_or_null("EndlessStatusLabel") as Label
    if st_lbl == null or Game == null or Game.inventory_data == null:
        return
    var b_arr = Game.inventory_data.items.get("noa_active_blessings", [])
    var b_txt := "Blessing Noa: -"
    if b_arr is Array and b_arr.size() > 0:
        var parts: Array[String] = []
        for e in b_arr:
            if e is Dictionary:
                parts.append("%s (%dw)" % [str(e.get("type", "")).to_upper(), int(e.get("remaining_waves", 0))])
        if parts.size() > 0:
            b_txt = "Blessing Noa (Maks 2): " + ", ".join(parts)
    var w_parts: Array[String] = []
    for k in Game.inventory_data.items.keys():
        var ks := str(k)
        if ks.begins_with("lilith_wep_lv_"):
            var lv := int(Game.inventory_data.items[k])
            if lv > 0:
                w_parts.append("%s Lv.%d" % [ks.trim_prefix("lilith_wep_lv_"), lv])
    var l_txt := "Lilith Upgrade: " + (", ".join(w_parts) if w_parts.size() > 0 else "Lv.0")
    st_lbl.text = b_txt + "\n" + l_txt

func _on_endless_reset_checkpoint_pressed() -> void:
    var lvl := get_tree().current_scene
    if lvl != null and lvl.has_method("reset_endless_checkpoint"):
        lvl.call("reset_endless_checkpoint")
    _refresh_endless_status_info()
