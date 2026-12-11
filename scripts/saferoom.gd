extends Node2D

@onready var ui: UIControler = $UI
@onready var h_scene_controller: Node2D = $HSceneController

@export var player: Player

@onready var upstairs_area: Area2D = $LivingRoom / Upstairs
@onready var downstairs_area: Area2D = $Upstairs / Downstairs
@onready var cg: TextureRect = $CG / CG


var gallary_chat: = {}

func _ready() -> void :
    _sync_noa_on_barrel()
    SoundManager.play_bgm(load("res://sound/bgm/bgm_saferoom.ogg"))
    Dialogic.signal_event.connect(_on_dialogic_signal)
    Dialogic.timeline_ended.connect(_on_timeline_ended)
    Game.cinema_mode.cinema_start.connect(_on_cinima_start)
    Game.cinema_mode.cinema_finish.connect(_on_cinima_finish)
    Game.cursor.change_cursor(0)
    $DirectionalLight2D.show()

    if Game.is_endless_mode:
        if Game.player_stats != null:
            Game.player_stats.clear_noa_vitality_bonus()
        if Game.inventory_data != null:
            Game.inventory_data.items["noa_active_blessings"] = []
        Game.is_in_story = false
        Game.is_in_battle = false
        Game.pause = false
        Game.endless_in_shop = true
        player.global_position = Vector2(-115, 100)
        player.sprite_2d.flip_h = false
        $Shop/ShopMaster.show()
        Game.dialogue_manager.set_dialogue.emit()
        Game.weapon_current_stats.full_reload_all_weapons()
        _setup_endless_shop_hud()
        if has_node("Shop/Noa"):
            $Shop/Noa.position = Vector2(136, 52)
            $Shop/Noa.show()
        await $PhantomCamera2D.tween_completed
        $PhantomCamera2D.tween_on_load = true
        $PhantomCamera2D.follow_damping = true
        return

    if Game.in_gallary_mode:
        player.global_position = Vector2(10, -995)

        gallary_chat = Config.load_save_info()
        if gallary_chat["ValetteChat"] == false:
            Config.ini_set_save_info("ValetteChat", true)
            Game.is_in_story = true
            Dialogic.start("gallary", "Valette")
        else:
            Game.dialogue_manager.set_dialogue.emit()
        await $PhantomCamera2D.tween_completed
        $PhantomCamera2D.tween_on_load = true
        $PhantomCamera2D.follow_damping = true
        return

    if Game.current_chapter == 3:
        var items = get_tree().get_nodes_in_group("HideObject")
        for item in items:
            item.queue_free()
    if Game.is_loaded:
        Game.is_loaded = false

        player.global_position = Vector2(3501, -912)
        player.sprite_2d.flip_h = true
    elif Game.is_dead_back:

        player.global_position = Vector2(3501, -912)
        player.sprite_2d.flip_h = true
        if not Game.dialogue_manager.has_seen("1-death-Lili") and Game.current_chapter == 1:
            player.sprite_2d.hide()
            player.char_shadow.hide()
            %RestPoint.player_sprite.show()
            %RestPoint.lili1_sprite.show()
            Game.is_in_story = true
            await Game.animation_player.animation_finished
            Dialogic.start("chapter1", "1-death-Lili")
            Game.dialogue_manager.mark_seen("1-death-Lili")
            $PhantomCamera2D.tween_on_load = true
            $PhantomCamera2D.follow_damping = true
        if not Game.dialogue_manager.has_seen("2-death-Lili") and Game.current_chapter == 2:
            player.sprite_2d.hide()
            player.char_shadow.hide()
            %RestPoint.player_sprite.show()
            %RestPoint.lili2_sprite.show()
            Game.is_in_story = true
            await Game.animation_player.animation_finished
            Dialogic.start("chapter2", "2-death-Lili")
            Game.dialogue_manager.mark_seen("2-death-Lili")
            $PhantomCamera2D.tween_on_load = true
            $PhantomCamera2D.follow_damping = true
        if Game.current_chapter == 3 and Game.current_level == 1 and Game.dialogue_manager.has_seen("3-boss2") and not Game.dialogue_manager.has_seen("3-0-Lili1"):

            Game.is_in_story = true
            $LivingRoom / Campfire / Evelyn.show()
            Dialogic.start("chapter3", "3-0-Lili1")
            Game.dialogue_manager.mark_seen("3-0-Lili1")
        if Game.current_chapter == 4 and Game.current_level == 1 and Game.dialogue_manager.has_seen("4-boss-2") and not Game.dialogue_manager.has_seen("4-0-Lili"):

            $LiliRoom / LiliBed.set_lili_sprite("lay")
            $LiliRoom / ShopMaster.show()
            player.global_position = Vector2(1698, -1868)
            player.sprite_2d.flip_h = true
            Game.is_in_story = true
            Dialogic.start("chapter4", "4-0-Lili")
            Game.dialogue_manager.mark_seen("4-0-Lili")

    else:

        player.global_position = Vector2(-224, 97)
        if Game.current_chapter in [1, 2] and Game.current_level == 7:
            $ShopTalkTrigger.body_entered.connect(_on_shop_talk_trigger_body_entered)
            var maou = load("res://characters/Maou.tscn")
            var maou_ins = maou.instantiate()
            maou_ins.global_position = Vector2(-250, 100)
            add_child(maou_ins)
        if Game.current_chapter == 3 and Game.current_level == 7:
            $ShopTalkTrigger.body_entered.connect(_on_shop_talk_trigger_body_entered)
        if Game.current_chapter == 4 and Game.current_level == 3:
            $ShopTalkTrigger.body_entered.connect(_on_shop_talk_trigger_body_entered)
            var maou = load("res://characters/Maou.tscn")
            var maou_ins = maou.instantiate()
            maou_ins.global_position = Vector2(-250, 100)
            add_child(maou_ins)


    Game.dialogue_manager.set_dialogue.emit()
    Game.weapon_current_stats.full_reload_all_weapons()
    await $PhantomCamera2D.tween_completed
    $PhantomCamera2D.tween_on_load = true
    $PhantomCamera2D.follow_damping = true




func _on_shop_talk_trigger_body_entered(body: Node2D) -> void :
    %ShopTalkTrigger.body_entered.disconnect(_on_shop_talk_trigger_body_entered)

    Game.is_in_story = true
    if Game.current_chapter == 1:
        Dialogic.start("chapter1", "1-7-Sui1")
        Game.dialogue_manager.mark_seen("1-7-Sui1")
    elif Game.current_chapter == 2:
        Dialogic.start("chapter2", "2-7-Sui1")
        Game.dialogue_manager.mark_seen("2-7-Sui1")
    elif Game.current_chapter == 3:
        Dialogic.start("chapter3", "3-7-Sui1")
        Game.dialogue_manager.mark_seen("3-7-Sui1")
    elif Game.current_chapter == 4:
        Dialogic.start("chapter4", "4-3-Sui")
        Game.dialogue_manager.mark_seen("4-3-Sui")

func _on_cinima_start():
    ui.visible = false

func _on_cinima_finish():
    ui.visible = true

func _on_dialogic_signal(argument: String):
    if argument.begins_with("show_cg"):
        var cg_name: = argument.trim_prefix("show_")
        var path: = "res://resources/CG/%s.png" % cg_name
        if ResourceLoader.exists(path):
            cg.texture = load(path)
            cg.show()
        return

    if argument.begins_with("h") and argument.ends_with("_enter"):
        var index_text: = argument.trim_prefix("h").trim_suffix("_enter")
        if index_text.is_valid_int():
            h_scene_controller.index = index_text.to_int()
            h_scene_controller.h_scene_enter()
        return


    match argument:
        "heroin_gone":
            var maou = get_tree().get_first_node_in_group("Maou")
            maou.queue_free()

        "start_campfire_talk":

            player.global_position = Vector2(1915, 109)
            player.sprite_2d.hide()
            $LivingRoom / Campfire / McSit.show()
        "end_campfire_talk":
            $LivingRoom / Campfire / McSit.hide()
            player.sprite_2d.show()
        "start_campfire_talk2":


            player.global_position = Vector2(1915, 109)
            player.sprite_2d.flip_h = false
        "end_campfire_talk2":
            $LivingRoom / Campfire / Evelyn.hide()
            player.sprite_2d.flip_h = true
            if not has_node("WareHouse/Evelyn"):
                var eve = load("res://characters/evelyn.tscn").instantiate()
                eve.position = Vector2(31, 34)
                $WareHouse.add_child(eve)
        "end_campfire_talk3":
            $LivingRoom / Campfire / Lili3.hide()
        "go_battle":
            Game.is_in_story = false
            Game.is_dead_back = false
            Game.change_scene("res://scenes/level_8.tscn", 1.0)
        "death-Lili_finish":
            player.sprite_2d.show()
            player.char_shadow.show()
            %RestPoint.hide_all()
        "heal":
            Game.effect_manager.spawn_heal_effect()
            Game.player_stats.full_heal()
        "2-5-Val":
            player.global_position = Vector2(78, -1000)
            player.sprite_2d.flip_h = true
        "get_potion":
            var item_get_info = load("res://scenes/item_get_info.tscn").instantiate()
            item_get_info.item = "holy_water"
            get_tree().current_scene.add_child(item_get_info)
        "get_potion_noa":
            var item_get_info = load("res://scenes/item_get_info.tscn").instantiate()
            item_get_info.item = "holy_water_noa"
            get_tree().current_scene.add_child(item_get_info)
        "h_start":
            h_scene_controller.h_scene_start()
        "h_exit":
            h_scene_controller.h_scene_exit()
        "hide_lili":
            $LiliRoom / LiliBed.hide()
        "hide_liliroom_evelyn":
            $LiliRoom / Evelyn.hide()
            $LilianeClimax.hide()
        "lilisit_and_show":
            $LiliRoom / LiliBed.set_lili_sprite("sit")
            $LiliRoom / LiliBed.show()
        "liliane_and_show":
            $LiliRoom / LiliBed.set_lili_sprite("liliane")
            $LiliRoom / LiliBed.show()
        "increase_life":

            Game.player_stats.max_health_increase()
        "hide_valette":
            $WareHouse / Valette.hide()

        "h5_exit":
            $WareHouse / Valette.queue_free()
            $WareHouse / Valkyrie3Rd.show()
        "2-3-Val_leave":
            $WareHouse / Valkyrie3Rd.hide()
            var item_get_info = load("res://scenes/item_get_info.tscn").instantiate()
            item_get_info.item = "eye_of_insight"
            get_tree().current_scene.add_child(item_get_info)
        "h6_enter_from_story":
            $LivingRoom / Campfire / Lili2.hide()
        "2-2-noa":
            player.global_position = Vector2(3546, -916)
            player.sprite_2d.flip_h = true
            $Bedroom / RestPoint / Noa.show()
        "h7_enter_from_story":
            $Bedroom / RestPoint / Noa.hide()
        "h7_exit":
            $Bedroom / RestPoint / Noa.show()
        "2-2-noa-2":
            $Bedroom / RestPoint / Noa.hide()
            Game.player_stats.max_health_increase()
            var item_get_info = load("res://scenes/item_get_info.tscn").instantiate()
            item_get_info.item = "blessing_of_the_angel"
            get_tree().current_scene.add_child(item_get_info)
        "choose_sui":
            Game.flag_manager.choose_sui = true
        "get_ring":
            var item_get_info = load("res://scenes/item_get_info.tscn").instantiate()
            item_get_info.item = "ring"
            get_tree().current_scene.add_child(item_get_info)
        "h9_exit":
            $LiliRoom / LiliBed.show()
            $LiliRoom / LiliBed.set_lili_sprite("liliane")
            var item_get_info = load("res://scenes/item_get_info.tscn").instantiate()
            item_get_info.item = "power_of_maou"
            get_tree().current_scene.add_child(item_get_info)
        "h_continue_10-1":
            h_scene_controller.index = 101
            h_scene_controller.h_scene_start()
        "h11_enter_from_story":
            $Bedroom / RestPoint / Maou.show()
        "h_continue_11-1":
            h_scene_controller.index = 111
            h_scene_controller.h_scene_start()
        "h11_exit":
            $Bedroom / RestPoint / Maou.hide()
        "h11_exit2":
            var item_get_info = load("res://scenes/item_get_info.tscn").instantiate()
            item_get_info.item = "law_of_time"
            get_tree().current_scene.add_child(item_get_info)
        "h12_exit":
            var item_get_info = load("res://scenes/item_get_info.tscn").instantiate()
            item_get_info.item = "matter_creation"
            get_tree().current_scene.add_child(item_get_info)
        "enter_h13_from_gallary":
            $LiliRoom / LiliBed.show()
            $LiliRoom / LiliBed.set_lili_sprite("liliane")
            player.global_position = Vector2(1698, -1868)
            player.sprite_2d.flip_h = true
        "3-3-Lili_time_stop":

            Game.effect_manager.time_stop_effect(true)
            await get_tree().create_timer(0.5).timeout
            $LiliRoom / Evelyn.show()
            $LiliRoom / Candle3 / Flame3.stop()
        "3-3-Lili_time_restart":
            Game.effect_manager.time_stop_effect(false)
            $LiliRoom / Candle3 / Flame3.play()
        "h_continue_13-1":
            h_scene_controller.index = 131
            h_scene_controller.h_scene_start()
        "h_continue_13-2":
            h_scene_controller.index = 132
            h_scene_controller.h_scene_start()
        "h_continue_13-3":
            h_scene_controller.show_exceed(true)
        "h_continue_13-4":
            h_scene_controller.show_exceed(false)
            $LiliRoom / LiliBed.set_lili_sprite("climax")
        "h14_exit":
            Game.player_stats.max_health_increase(2)
        "h15_enter_from_story":
            $Bedroom / Valkyrie1StIdle.show()
            player.global_position = Vector2(3508, -916)
            player.sprite_2d.flip_h = true
        "h15_enter_from_story2":
            $Bedroom / Valkyrie1StIdle.hide()
        "h15_exit":
            $Bedroom / Valkyrie1StIdle.show()
            $Bedroom / h15cum.show()
        "player_cum":
            $Bedroom / h15cum.play()
        "h15over":
            $Bedroom / Valkyrie1StIdle.hide()
            $Bedroom / h15cum.stop()
            $Bedroom / h15cum.hide()
            player.global_position = Vector2(1915, 109)
            player.sprite_2d.show()
            player.char_shadow.show()
        "gallary_back_to_campfire":
            player.global_position = Vector2(1915, 109)
        "gallary_back_to_noa":
            player.global_position = Vector2(86, 97)
            player.sprite_2d.flip_h = false
        "gallary_back_to_valette":
            $WareHouse / Valette.show()
            player.global_position = Vector2(78, -1000)
            player.sprite_2d.flip_h = true
        "gallary_back_to_7th":
            player.global_position = Vector2(2111, 104)
            player.sprite_2d.flip_h = false
        "player_room_time_stop":

            Game.effect_manager.time_stop_effect(true)
            await get_tree().create_timer(0.5).timeout
            $Bedroom / Candle2 / Flame3.stop()
            player.process_mode = Node.PROCESS_MODE_DISABLED
        "player_room_time_restart":
            Game.effect_manager.time_stop_effect(false)
            $Bedroom / Candle2 / Flame3.play()
            player.process_mode = Node.PROCESS_MODE_ALWAYS
        "player_get_transparent":
            var tween = get_tree().create_tween()
            tween.tween_property(player.sprite_2d, "self_modulate:a", 0.6, 3.0)
        "sui_leave":
            $LiliRoom / ShopMaster.hide()
            $LiliRoom / LiliBed.set_lili_sprite("sit")
        "sui_join":
            $LiliRoom / ShopMaster.show()
        "game_end":

            Config.ini_set_save_info("IsGameCleared", true)

            Game.back_to_title()
        "back_to_start_room":
            Game.change_scene("res://scenes/level_9.tscn", 3.0)
        "hide_cg":
            cg.texture = null
            cg.hide()
        "cat_disappear":
            $WareHouse / cat.hide()
        "cat_show":
            $WareHouse / cat.show()



func _on_timeline_ended():
    Game.is_in_story = false
    Game.dialogue_manager.set_dialogue.emit()


func _on_exit_body_entered(body: Node2D) -> void :

    player.global_position = Vector2(250, 85)




func _on_back_to_shop_body_entered(body: Node2D) -> void :

    player.global_position = Vector2(318, 100)



func _on_bed_to_upstair_body_entered(body: Node2D) -> void :

    player.global_position = Vector2(2100, -945)


func _on_lili_room_to_upstair_body_entered(body: Node2D) -> void :
    player.global_position = Vector2(1947, -944)
    if $LiliRoom / Evelyn.visible:
        $LiliRoom / Evelyn.hide()

func _setup_endless_shop_hud() -> void:
    var tr_map := {
    "ENDLESS_SHOP": "Upgrade Senjata & Add-on",
    "ENDLESS_EQUIP_ADDON": "Pasang Add-on Senjata",
    "ENDLESS_NEXT_WAVE": "Lanjut ke Gelombang Berikutnya",
    }
    for loc in ["id", "en"]:
        var tr_obj := Translation.new()
        tr_obj.locale = loc
        for k in tr_map.keys():
            tr_obj.add_message(k, tr_map[k])
        TranslationServer.add_translation(tr_obj)

    var layer := CanvasLayer.new()
    layer.layer = 18
    add_child(layer)

    var top_box := VBoxContainer.new()
    top_box.anchor_left = 0.5
    top_box.anchor_right = 0.5
    top_box.offset_left = -310
    top_box.offset_right = 310
    top_box.offset_top = 14
    top_box.offset_bottom = 110
    top_box.add_theme_constant_override("separation", 6)
    layer.add_child(top_box)

    var title_lbl := Label.new()
    title_lbl.text = "TOKO SUI - PERSIAPAN GELOMBANG %d" % (Game.endless_wave + 1)
    title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_lbl.add_theme_font_size_override("font_size", 22)
    title_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
    title_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
    title_lbl.add_theme_constant_override("outline_size", 5)
    top_box.add_child(title_lbl)

    var hint_lbl := Label.new()
    hint_lbl.text = "Dekati Sui di meja toko untuk Upgrade Senjata & Pasang Add-on"
    hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint_lbl.add_theme_font_size_override("font_size", 15)
    hint_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
    hint_lbl.add_theme_constant_override("outline_size", 4)
    top_box.add_child(hint_lbl)

    # Tombol lanjut wave dihapus agar tidak mengganggu tampilan



const NOA_MAX_ACTIVE_BLESSINGS := 2
const NOA_BLESSING_DURATION_WAVES := 5

func _get_active_noa_blessings() -> Array:
    if Game == null or Game.inventory_data == null:
        return []
    var raw = Game.inventory_data.items.get("noa_active_blessings", [])
    if raw is Array:
        return raw.duplicate(true)
    return []

func _set_active_noa_blessings(arr: Array) -> void:
    if Game == null or Game.inventory_data == null:
        return
    Game.inventory_data.items["noa_active_blessings"] = arr

const NOA_BLESSING_ORDER := ["chrono", "vitality", "might", "avarice", "frost", "blood", "thunder", "flame"]

const NOA_BLESSING_SYNERGIES := {
    "chrono+might": ["TEMPORAL OVERDRIVE", "-15% CD semua Core Module & tiap 5 hit Core memicu ledakan waktu area (35% dmg)."],
    "chrono+vitality": ["ETERNAL REJUVENATION", "CD heal Vitality 4.0s & tiap heal memulihkan +15 energi semua skill."],
    "avarice+chrono": ["GOLDEN HOURGLASS", "Bonus dmg pasif Chrono +15%; tiap dapat koin memberi +4 energi & -0.12s CD Core."],
    "chrono+frost": ["STASIS GLACIATION", "Durasi slow Frost 2.6s & musuh melambat menerima +25% damage."],
    "blood+chrono": ["CRIMSON ACCELERATION", "Tick Bleed lebih cepat (0.4s x 5) & tiap tick memulihkan +3 energi skill."],
    "chrono+thunder": ["CHAIN RESONANCE", "Petir Thunder melompat ke 2 target (220px) dengan 50% damage."],
    "chrono+flame": ["WILDFIRE SURGE", "Tick Flame lebih cepat (0.45s x 5) & meledak area saat musuh terbakar mati."],
    "might+vitality": ["JUGGERNAUT BLOODLUST", "+15% dmg Core saat HP >50%; ambang hit heal Vitality -2 hit saat HP <=50%."],
    "avarice+vitality": ["CRIMSON TREASURY", "Konversi 80 koin = +1 HP; jika HP penuh, heal Vitality memberi +25 Koin."],
    "frost+vitality": ["GLACIAL SANCTUARY", "Slow Frost 65% & menyerang musuh melambat mengurangi CD heal Vitality -0.6s."],
    "blood+vitality": ["SANGUINE VITAE", "Ambang hit heal Vitality -2 hit & membunuh musuh Bleed memulihkan +2 HP."],
    "thunder+vitality": ["STATIC VITALITY", "Sambaran petir memberi +20% gerak singkat & -0.5s CD heal Vitality."],
    "flame+vitality": ["CAUTERIZE", "Musuh yang mati dalam status Flame memulihkan +1 HP (CD 3.5s)."],
    "avarice+might": ["GILDED EXECUTION", "Cap bonus dmg koin Avarice naik ke +40% (+2%/100 koin) & +8 Koin per kill Core."],
    "frost+might": ["SHATTER IMPACT", "Serangan Core ke musuh Frost memicu ledakan es +28% dmg & knockback +80."],
    "blood+might": ["HEMORRHAGE RUPTURE", "Damage tick Bleed 20% & +15% damage langsung ke musuh yang sedang Bleed."],
    "might+thunder": ["THUNDERLORD WRATH", "Damage lompatan petir naik ke 65% & jarak lompat menjadi 220px."],
    "flame+might": ["HELLFIRE DETONATION", "Damage tick Flame 18% & +15% damage langsung ke musuh yang sedang terbakar."],
    "avarice+frost": ["GILDED PERMAFROST", "Membunuh musuh yang melambat menjatuhkan +15 Koin tambahan."],
    "avarice+blood": ["BLOOD MONEY", "Membunuh musuh saat/karena Bleed menjatuhkan +18 Koin tambahan."],
    "avarice+thunder": ["ARCANE MINT", "Setiap lompatan petir Thunder menghasilkan +6 Koin langsung."],
    "avarice+flame": ["SMELTING GOLD", "Membunuh musuh saat terbakar menjatuhkan +16 Koin tambahan."],
    "blood+frost": ["FROSTBITE HEMORRHAGE", "Musuh yang terkena Frost & Bleed sekaligus menerima +30% damage total."],
    "frost+thunder": ["SUPERCONDUCT", "Petir Thunder pada musuh melambat memicu ledakan area 95px (55% dmg)."],
    "flame+frost": ["THERMAL SHOCK", "Mengenai musuh Frost dengan Flame (atau sebaliknya) memicu ledakan uap 45% dmg."],
    "blood+thunder": ["GALVANIC SIPHON", "Petir Thunder menyebarkan Bleed & memulihkan +1 HP tiap 4 sambaran."],
    "blood+flame": ["CINDER PLAGUE", "Musuh mati saat terbakar/berdarah menyebarkan Bleed & Flame ke radius 120px."],
    "flame+thunder": ["PLASMA STORM", "Sambaran petir Thunder memicu api Flame pada target & +25% dmg elemen."]
}

func get_noa_synergy_info(b1: String, b2: String) -> Array:
    var a: String = b1.to_lower().strip_edges()
    var b: String = b2.to_lower().strip_edges()
    if a == "" or b == "" or a == b:
        return []
    var pair: Array[String] = [a, b]
    pair.sort()
    var key: String = pair[0] + "+" + pair[1]
    if NOA_BLESSING_SYNERGIES.has(key):
        return NOA_BLESSING_SYNERGIES[key]
    return []

func get_active_noa_synergy() -> Array:
    var active: Array = _get_active_noa_blessings()
    if active.size() < 2:
        return []
    var b1: String = str(active[0].get("type", "")) if active[0] is Dictionary else ""
    var b2: String = str(active[1].get("type", "")) if active[1] is Dictionary else ""
    return get_noa_synergy_info(b1, b2)

func _show_noa_synergy_active_popup() -> void:
    var active: Array = _get_active_noa_blessings()
    if active.size() < 2:
        return
    var b1: String = str(active[0].get("type", "")).to_lower().strip_edges() if active[0] is Dictionary else ""
    var b2: String = str(active[1].get("type", "")).to_lower().strip_edges() if active[1] is Dictionary else ""
    if b1 == "" or b2 == "" or b1 == b2:
        return
    var pair: Array[String] = [b1, b2]
    pair.sort()
    var pair_key: String = pair[0] + "+" + pair[1]
    if not NOA_BLESSING_SYNERGIES.has(pair_key):
        return
    if not ResourceLoader.exists("res://scenes/item_get_info.tscn"):
        return
    var info_packed: PackedScene = load("res://scenes/item_get_info.tscn") as PackedScene
    if info_packed == null:
        return
    var info_inst: Node = info_packed.instantiate()
    if "item" in info_inst:
        info_inst.set("item", "blessing_synergy:" + pair_key)
    if info_inst is CanvasLayer:
        (info_inst as CanvasLayer).layer = 300
    info_inst.process_mode = Node.PROCESS_MODE_ALWAYS
    var host: Node = get_tree().current_scene if get_tree().current_scene != null else self
    host.add_child(info_inst)

func grant_noa_blessing(blessing_type: String) -> bool:
    if Game == null or Game.inventory_data == null:
        return false
    var soul_cnt := int(Game.inventory_data.items.get("monster_soul_fragment", 0))
    var core_cnt := int(Game.inventory_data.items.get("dark_crystal_core", 0))
    var b_key := blessing_type.to_lower()
    var active_check := _get_active_noa_blessings()
    for entry in active_check:
        if entry is Dictionary and str(entry.get("type", "")) == b_key:
            return false
    if active_check.size() >= NOA_MAX_ACTIVE_BLESSINGS:
        return false
    match b_key:
        "chrono":
            if soul_cnt < 3:
                return false
            Game.inventory_data.items["monster_soul_fragment"] = soul_cnt - 3
        "vitality":
            if core_cnt < 2:
                return false
            Game.inventory_data.items["dark_crystal_core"] = core_cnt - 2
            if Game.player_stats != null:
                Game.player_stats.add_noa_vitality_bonus(1)
                # FIX AUDIT: vitality bonus already heals current HP
        "might":
            if soul_cnt < 2 or core_cnt < 1:
                return false
            Game.inventory_data.items["monster_soul_fragment"] = soul_cnt - 2
            Game.inventory_data.items["dark_crystal_core"] = core_cnt - 1
        "avarice":
            if soul_cnt < 2 or core_cnt < 1:
                return false
            Game.inventory_data.items["monster_soul_fragment"] = soul_cnt - 2
            Game.inventory_data.items["dark_crystal_core"] = core_cnt - 1
            if "money" in Game.inventory_data:
                Game.inventory_data.money += 250
        "frost", "blood", "thunder", "flame":
            if soul_cnt < 2 or core_cnt < 1:
                return false
            Game.inventory_data.items["monster_soul_fragment"] = soul_cnt - 2
            Game.inventory_data.items["dark_crystal_core"] = core_cnt - 1
        _:
            return false

    var active := _get_active_noa_blessings()
    var updated: Array = []
    for entry in active:
        if entry is Dictionary and str(entry.get("type", "")) != b_key:
            updated.append(entry)
    updated.append({"type": b_key, "remaining_waves": NOA_BLESSING_DURATION_WAVES})
    while updated.size() > NOA_MAX_ACTIVE_BLESSINGS:
        updated.pop_front()
    _set_active_noa_blessings(updated)
    return true

func tick_noa_blessings(_waves_elapsed: int = 1) -> void:
    # Durasi Noa Blessing bertahan penuh hingga pemain kembali ke Safe Zone
    return




const LILITH_MAX_WEAPON_LEVEL := 5
const LILITH_UPGRADE_COSTS := [
{"money": 250, "soul": 2, "core": 0},
{"money": 450, "soul": 3, "core": 1},
{"money": 700, "soul": 4, "core": 2},
{"money": 1000, "soul": 6, "core": 3},
{"money": 1400, "soul": 8, "core": 4},
]

func upgrade_weapon_with_lilith(weapon_id: String) -> bool:
    if Game == null or Game.inventory_data == null or Game.weapon_current_stats == null:
        return false
    var w_stats_all: Dictionary = Game.weapon_current_stats.weapon_stats
    if not w_stats_all.has(weapon_id):
        return false
    var w_stat: Dictionary = w_stats_all[weapon_id]
    if not w_stat.has("damage"):
        return false
    var lv_key := "lilith_wep_lv_%s" % weapon_id
    var cur_lv := int(Game.inventory_data.items.get(lv_key, 0))
    if cur_lv >= LILITH_MAX_WEAPON_LEVEL:
        return false
    var cost_cfg: Dictionary = LILITH_UPGRADE_COSTS[cur_lv]
    var money_cost := int(cost_cfg.get("money", 250))
    var soul_cost := int(cost_cfg.get("soul", 2))
    var core_cost := int(cost_cfg.get("core", 0))
    var cur_money := int(Game.inventory_data.money)
    var soul_cnt := int(Game.inventory_data.items.get("monster_soul_fragment", 0))
    var core_cnt := int(Game.inventory_data.items.get("dark_crystal_core", 0))
    if cur_money < money_cost or soul_cnt < soul_cost or core_cnt < core_cost:
        return false
    Game.inventory_data.money = cur_money - money_cost
    if soul_cost > 0:
        Game.inventory_data.items["monster_soul_fragment"] = soul_cnt - soul_cost
    if core_cost > 0:
        Game.inventory_data.items["dark_crystal_core"] = core_cnt - core_cost
    var next_lv := cur_lv + 1
    Game.inventory_data.items[lv_key] = next_lv
    var base_dmg := float(w_stat["damage"])
    w_stat["damage"] = base_dmg * 1.15
    if Config != null and Config.has_method("ini_set_save_info"):
        Config.ini_set_save_info("LilithWep_%s" % weapon_id, next_lv)
    return true


var _noa_blessing_cursor: int = 0

func cycle_noa_blessing_in_endless() -> bool:
    if _noa_blessing_cursor >= NOA_BLESSING_ORDER.size():
        _noa_blessing_cursor = 0
    var b_type: String = NOA_BLESSING_ORDER[_noa_blessing_cursor]
    _noa_blessing_cursor = (_noa_blessing_cursor + 1) % NOA_BLESSING_ORDER.size()
    return grant_noa_blessing(b_type)
func _set_noa_visible_recursive(node: Node, vis: bool) -> void:
    if node is CanvasItem:
        (node as CanvasItem).visible = vis
        if vis:
            (node as CanvasItem).modulate = Color(1, 1, 1, 1)
    for ch in node.get_children():
        _set_noa_visible_recursive(ch, vis)

func _sync_noa_on_barrel() -> void:
    if not (Game != null and Game.is_endless_mode):
        return
    if not has_node("Shop/Noa"):
        return
    var n_node = get_node("Shop/Noa")
    n_node.position = Vector2(136, 52)
    if "z_index" in n_node:
        n_node.z_index = 12
    _set_noa_visible_recursive(n_node, true)

func _close_noa_blessing_panel() -> void:
    var lyr := get_node_or_null("NoaBlessingLayer")
    if lyr != null:
        lyr.visible = false
        lyr.queue_free()
    if Game != null:
        Game.pause = false
        if "is_in_story" in Game:
            Game.is_in_story = false
        if Game.cursor != null and Game.cursor.has_method("check_weapon_cursor"):
            Game.cursor.check_weapon_cursor()
    if has_node("Shop/Noa") and $Shop/Noa.has_method("_set_options"):
        $Shop/Noa.call("_set_options")
    if SoundManager != null and SoundManager.has_method("play_sfx"):
        SoundManager.play_sfx("CursorMoveA")

func show_noa_blessing_panel() -> void:
    if get_node_or_null("NoaBlessingLayer") != null:
        return

    var layer := CanvasLayer.new()
    layer.name = "NoaBlessingLayer"
    layer.layer = 128
    layer.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(layer)

    var root_ctrl := Control.new()
    root_ctrl.name = "NoaBlessingShop"
    root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
    root_ctrl.mouse_filter = Control.MOUSE_FILTER_STOP
    layer.add_child(root_ctrl)

    var close_layer := CanvasLayer.new()
    close_layer.name = "NoaBlessingCloseLayer"
    close_layer.layer = 256
    close_layer.process_mode = Node.PROCESS_MODE_ALWAYS
    layer.add_child(close_layer)

    var close_top_btn := Button.new()
    close_top_btn.name = "CloseNoaBlessingBtn"
    close_top_btn.text = "TUTUP"
    close_top_btn.custom_minimum_size = Vector2(128, 44)
    close_top_btn.anchor_left = 1.0
    close_top_btn.anchor_right = 1.0
    close_top_btn.anchor_top = 0.0
    close_top_btn.anchor_bottom = 0.0
    close_top_btn.offset_left = -156
    close_top_btn.offset_right = -24
    close_top_btn.offset_top = 18
    close_top_btn.offset_bottom = 62
    close_top_btn.mouse_filter = Control.MOUSE_FILTER_STOP
    close_top_btn.pressed.connect(_close_noa_blessing_panel)
    close_top_btn.gui_input.connect(func(event: InputEvent) -> void:
        var is_click: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
        var is_touch: bool = (event is InputEventScreenTouch and event.pressed)
        if is_click or is_touch:
            _close_noa_blessing_panel()
            get_viewport().set_input_as_handled()
    )
    close_layer.add_child(close_top_btn)

    var outer_margin := MarginContainer.new()
    outer_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
    outer_margin.add_theme_constant_override("margin_left", 81)
    outer_margin.add_theme_constant_override("margin_top", 36)
    outer_margin.add_theme_constant_override("margin_right", 81)
    outer_margin.add_theme_constant_override("margin_bottom", 36)
    root_ctrl.add_child(outer_margin)

    var panel_style: StyleBox = load("res://shaders/inventory_panel.tres") as StyleBox
    var slot_style: StyleBox = load("res://shaders/weapon_slot.tres") as StyleBox
    var divider_tex: Texture2D = load("res://resources/UI/Inventory/Divider Fade/divider-fade-006.png") as Texture2D
    var close_norm: Texture2D = load("res://resources/UI/icon/ButtonCloseA_Unpressed.png") as Texture2D
    var close_press: Texture2D = load("res://resources/UI/icon/ButtonCloseA_Press - ??.png") as Texture2D
    var close_hover: Texture2D = load("res://resources/UI/icon/ButtonCloseA_Pressed.png") as Texture2D
    var blessing_tex: Texture2D = load("res://weapons_system/weapon_sprites/blessing_of_the_angel.png") as Texture2D
    var core_tex: Texture2D = load("res://weapons_system/weapon_sprites/law_of_time.png") as Texture2D

    var main_panel := PanelContainer.new()
    main_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    main_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    if panel_style != null:
        main_panel.add_theme_stylebox_override("panel", panel_style)
    outer_margin.add_child(main_panel)

    var hbox := HBoxContainer.new()
    hbox.alignment = BoxContainer.ALIGNMENT_CENTER
    main_panel.add_child(hbox)

    var left_tabs := TabContainer.new()
    left_tabs.current_tab = 0
    hbox.add_child(left_tabs)

    var blessing_page := VBoxContainer.new()
    blessing_page.name = "BLESSING"
    blessing_page.custom_minimum_size = Vector2(517, 0)
    blessing_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    blessing_page.add_theme_constant_override("separation", 5)
    var blessing_scroll := ScrollContainer.new()
    blessing_scroll.name = "BLESSING"
    blessing_scroll.custom_minimum_size = Vector2(517, 464)
    blessing_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    blessing_scroll.follow_focus = true
    blessing_scroll.scroll_deadzone = 12
    blessing_scroll.add_child(blessing_page)
    left_tabs.add_child(blessing_scroll)

    var material_page := GridContainer.new()
    material_page.name = "MATERIAL"
    material_page.columns = 3
    material_page.custom_minimum_size = Vector2(517, 464)
    material_page.size_flags_horizontal = Control.SIZE_FILL
    material_page.size_flags_vertical = Control.SIZE_FILL
    material_page.add_theme_constant_override("h_separation", 14)
    material_page.add_theme_constant_override("v_separation", 18)
    left_tabs.add_child(material_page)

    var right_tabs := TabContainer.new()
    right_tabs.custom_minimum_size = Vector2(280, 0)
    right_tabs.current_tab = 0
    hbox.add_child(right_tabs)

    var desc_margin := MarginContainer.new()
    desc_margin.name = "DESCRIPTION"
    desc_margin.add_theme_constant_override("margin_left", 16)
    desc_margin.add_theme_constant_override("margin_top", 16)
    desc_margin.add_theme_constant_override("margin_right", 16)
    desc_margin.add_theme_constant_override("margin_bottom", 16)
    right_tabs.add_child(desc_margin)

    var des_panel := VBoxContainer.new()
    des_panel.add_theme_constant_override("separation", 10)
    desc_margin.add_child(des_panel)

    var item_type_lbl := Label.new()
    item_type_lbl.text = "NOA BLESSING"
    des_panel.add_child(item_type_lbl)

    var item_name_lbl := Label.new()
    item_name_lbl.custom_minimum_size = Vector2(248, 0)
    item_name_lbl.add_theme_font_size_override("font_size", 20)
    item_name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    des_panel.add_child(item_name_lbl)

    var divider_rect := TextureRect.new()
    if divider_tex != null:
        divider_rect.texture = divider_tex
    des_panel.add_child(divider_rect)

    var spec_rtl := RichTextLabel.new()
    spec_rtl.add_theme_constant_override("line_separation", 8)
    spec_rtl.bbcode_enabled = true
    spec_rtl.fit_content = true
    des_panel.add_child(spec_rtl)

    var close_btn := TextureButton.new()
    close_btn.name = "CloseShop"
    close_btn.custom_minimum_size = Vector2(20, 20)
    close_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
    close_btn.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
    close_btn.focus_mode = Control.FOCUS_NONE
    if close_norm != null:
        close_btn.texture_normal = close_norm
    if close_press != null:
        close_btn.texture_pressed = close_press
    if close_hover != null:
        close_btn.texture_hover = close_hover
    close_btn.ignore_texture_size = true
    close_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
    main_panel.add_child(close_btn)

    var close_menu := func() -> void:
        if Game != null and Game.cursor != null and Game.cursor.has_method("check_weapon_cursor"):
            Game.cursor.check_weapon_cursor()
        if has_node("Shop/Noa") and $Shop/Noa.has_method("_set_options"):
            $Shop/Noa.call("_set_options")
        _close_noa_blessing_panel()

    close_btn.pressed.connect(_close_noa_blessing_panel)

    root_ctrl.gui_input.connect(func(event: InputEvent) -> void:
        if event.is_action_pressed("escape") or event.is_action_pressed("ui_cancel"):
            close_menu.call()
    )

    if Game != null and Game.cursor != null and Game.cursor.has_method("change_cursor"):
        Game.cursor.change_cursor(1)
    if SoundManager != null and SoundManager.has_method("play_sfx"):
        SoundManager.play_sfx("OpenShop")

    var entries: Array[Dictionary] = [
        {
            "id": "chrono",
            "title": "CHRONO",
            "full_name": "CHRONO BLESSING",
            "subtitle": "-15% CD & +6% Dmg Core",
            "soul_cost": 3,
            "core_cost": 0,
            "icon": "res://weapons_system/weapon_sprites/law_of_time.png",
            "effect": "Jeda semua Core -15% dan damage Core +6%. Tiap hit Core mengisi +18 energi Matter Creation, Law of Time, dan Power of Maou. Law of Time Order +1 Lv."
        },
        {
            "id": "vitality",
            "title": "VITALITY",
            "full_name": "VITALITY BLESSING",
            "subtitle": "+1 Max HP & Regen dari Core",
            "soul_cost": 0,
            "core_cost": 2,
            "icon": "res://weapons_system/weapon_sprites/blessing_of_the_angel.png",
            "effect": "+1 Max HP sementara dan langsung memulihkan HP. Tiap 14 hit Core memulihkan HP (jeda 6 detik). Koin dari Core juga bisa memicu pemulihan."
        },
        {
            "id": "might",
            "title": "MIGHT",
            "full_name": "MIGHT BLESSING",
            "subtitle": "+20% Core & +15% Peluru",
            "soul_cost": 2,
            "core_cost": 1,
            "icon": "res://weapons_system/weapon_sprites/Katana.png",
            "effect": "Damage Core +20% dan damage peluru +15%. Senjata jarak dekat ikut diperkuat, Katana +1 Lv, dan sebagian Core +1 Lv."
        },
        {
            "id": "avarice",
            "title": "AVARICE",
            "full_name": "AVARICE BLESSING",
            "subtitle": "+250 Koin & Dmg dari Kekayaan",
            "soul_cost": 2,
            "core_cost": 1,
            "icon": "res://resources/props/coin-d.png",
            "effect": "Langsung mendapat +250 Koin. Damage Core +1% tiap 100 koin dimiliki (maks +20%). Banyak Core menghasilkan koin tambahan saat menyerang."
        },
        {
            "id": "frost",
            "title": "FROST",
            "full_name": "FROST BLESSING",
            "subtitle": "Slow & +15% Dmg Target Melambat",
            "soul_cost": 2,
            "core_cost": 1,
            "icon": "res://weapons_system/weapon_sprites/ice.png",
            "effect": "Hit Core memperlambat musuh 50% selama 1,6 detik. Menyerang musuh yang sudah melambat memberi +15% damage."
        },
        {
            "id": "blood",
            "title": "BLOOD",
            "full_name": "BLOOD BLESSING",
            "subtitle": "Bleed & Heal Saat Bunuh",
            "soul_cost": 2,
            "core_cost": 1,
            "icon": "res://weapons_system/weapon_sprites/bone_reaper.png",
            "effect": "Hit Core membuat musuh berdarah: 4x12% damage tiap 0,6 detik (tidak menumpuk). Musuh yang mati karena bleed memulihkan HP (jeda 3 detik)."
        },
        {
            "id": "thunder",
            "title": "THUNDER",
            "full_name": "THUNDER BLESSING",
            "subtitle": "Petir 40% ke Musuh Terdekat",
            "soul_cost": 2,
            "core_cost": 1,
            "icon": "res://weapons_system/weapon_sprites/tempest_arc.png",
            "effect": "Hit Core melompatkan petir ke satu musuh terdekat (jarak 170) dengan 40% damage."
        },
        {
            "id": "flame",
            "title": "FLAME",
            "full_name": "FLAME BLESSING",
            "subtitle": "Bakar 4x10% Damage",
            "soul_cost": 2,
            "core_cost": 1,
            "icon": "res://weapons_system/weapon_sprites/warchief_totem.png",
            "effect": "Hit Core membakar musuh: 4x10% damage tiap 0,7 detik (tidak menumpuk)."
        }
    ]

    var selected_key: Array[String] = ["Blessing:chrono"]

    var show_description := func(key: String) -> void:
        selected_key[0] = key
        var soul: int = 0
        var core: int = 0
        if Game != null and Game.inventory_data != null:
            soul = int(Game.inventory_data.items.get("monster_soul_fragment", 0))
            core = int(Game.inventory_data.items.get("dark_crystal_core", 0))
        var active: Array = _get_active_noa_blessings()
        var active_names: Array[String] = []
        for a in active:
            if a is Dictionary:
                active_names.append(str(a.get("type", "")).to_upper())
        var active_summary: String = ", ".join(active_names) if not active_names.is_empty() else "Belum ada"
        var footer_status: String = "

[color=silver]Slot Aktif (%d/%d): %s
Soul: %d | Core: %d
Durasi: Hingga kembali ke Safe Zone[/color]" % [
            active.size(), NOA_MAX_ACTIVE_BLESSINGS, active_summary, soul, core
        ]

        if key.begins_with("Material:"):
            var mat_id: String = key.substr("Material:".length())
            item_type_lbl.text = "MONSTER DROP"
            if mat_id == "monster_soul_fragment":
                item_name_lbl.text = "FRAGMEN JIWA MONSTER"
                spec_rtl.text = "Dimiliki: %d
Material roh dari musuh di Endless Mode untuk mengaktifkan Berkah Noa & peningkatan senjata." % soul + footer_status
            elif mat_id == "dark_crystal_core":
                item_name_lbl.text = "INTI KRISTAL GELAP"
                spec_rtl.text = "Dimiliki: %d
Inti kristal langka dari musuh kuat untuk berkah tingkat tinggi di Noa." % core + footer_status
            else:
                item_type_lbl.text = "STATUS BERKAH"
                item_name_lbl.text = "SLOT BERKAH NOA (%d/%d)" % [active.size(), NOA_MAX_ACTIVE_BLESSINGS]
                spec_rtl.text = "Maksimal 2 berkah dapat aktif bersamaan. Efek bertahan sampai pemain kembali ke Safe Zone." + footer_status
            return

        var target_id: String = key.substr("Blessing:".length()) if key.begins_with("Blessing:") else "chrono"
        for item in entries:
            if str(item["id"]) == target_id:
                var s_cost: int = int(item["soul_cost"])
                var c_cost: int = int(item["core_cost"])
                var cost_parts: Array[String] = []
                if s_cost > 0:
                    cost_parts.append("%d Fragmen Jiwa" % s_cost)
                if c_cost > 0:
                    cost_parts.append("%d Inti Kristal" % c_cost)
                var is_act: bool = active_names.has(target_id.to_upper())
                var state_txt: String = "[color=green]STATUS: AKTIF[/color]" if is_act else ("STATUS: SLOT PENUH (2/2)" if active.size() >= NOA_MAX_ACTIVE_BLESSINGS else "STATUS: TERSEDIA")
                item_type_lbl.text = "NOA BLESSING"
                item_name_lbl.text = str(item["full_name"])
                spec_rtl.text = "Biaya: %s
%s

Efek: %s" % [" + ".join(cost_parts), state_txt, str(item["effect"])] + footer_status
                return

    var card_nodes: Array[PanelContainer] = []
    var name_labels: Array[Label] = []
    var price_labels: Array[RichTextLabel] = []
    var action_btns: Array[Button] = []

    var refresh_ui := func() -> void:
        var soul: int = 0
        var core: int = 0
        if Game != null and Game.inventory_data != null:
            soul = int(Game.inventory_data.items.get("monster_soul_fragment", 0))
            core = int(Game.inventory_data.items.get("dark_crystal_core", 0))

        var active: Array = _get_active_noa_blessings()
        var active_types: Array[String] = []
        for a in active:
            if a is Dictionary:
                active_types.append(str(a.get("type", "")).to_lower())
        var is_full: bool = active.size() >= NOA_MAX_ACTIVE_BLESSINGS

        for i in range(entries.size()):
            var item: Dictionary = entries[i]
            var b_id: String = str(item["id"])
            var s_cost: int = int(item["soul_cost"])
            var c_cost: int = int(item["core_cost"])
            var already_active: bool = active_types.has(b_id)
            var can_afford: bool = (soul >= s_cost) and (core >= c_cost)

            name_labels[i].text = "%s
%s" % [str(item["title"]), str(item["subtitle"])]

            var bb_parts: Array[String] = []
            if s_cost > 0:
                var s_col: String = "green" if soul >= s_cost else "red"
                bb_parts.append("[img=18]res://weapons_system/weapon_sprites/blessing_of_the_angel.png[/img][color=%s]%d/%d[/color]" % [s_col, soul, s_cost])
            if c_cost > 0:
                var c_col: String = "green" if core >= c_cost else "red"
                bb_parts.append("[img=18]res://weapons_system/weapon_sprites/law_of_time.png[/img][color=%s]%d/%d[/color]" % [c_col, core, c_cost])
            price_labels[i].text = "  ".join(bb_parts)

            var btn: Button = action_btns[i]
            if already_active:
                btn.text = "AKTIF"
                btn.disabled = true
            elif is_full:
                btn.text = "PENUH"
                btn.disabled = true
            else:
                btn.text = "BERKAHI"
                btn.disabled = not can_afford

            var card: PanelContainer = card_nodes[i]
            if already_active or btn.has_focus():
                card.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
            else:
                card.self_modulate = Color(0.252028, 0.252028, 0.252028, 1.0)

        for ch in material_page.get_children():
            ch.queue_free()

        var mat_cards: Array[Dictionary] = [
            {
                "key": "Material:monster_soul_fragment",
                "icon": blessing_tex,
                "label": "SOUL: %d" % soul,
                "dim": soul <= 0
            },
            {
                "key": "Material:dark_crystal_core",
                "icon": core_tex,
                "label": "CORE: %d" % core,
                "dim": core <= 0
            },
            {
                "key": "Material:active_slots",
                "icon": blessing_tex,
                "label": "SLOT: %d/%d" % [active.size(), NOA_MAX_ACTIVE_BLESSINGS],
                "dim": active.is_empty()
            }
        ]

        for mc in mat_cards:
            var m_card := PanelContainer.new()
            m_card.custom_minimum_size = Vector2(163, 62)
            m_card.self_modulate = Color(0.252028, 0.252028, 0.252028, 1.0)
            if slot_style != null:
                m_card.add_theme_stylebox_override("panel", slot_style)

            var m_hb := HBoxContainer.new()
            m_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
            m_hb.add_theme_constant_override("separation", 6)
            m_card.add_child(m_hb)

            var m_icon := TextureRect.new()
            m_icon.custom_minimum_size = Vector2(46, 46)
            m_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
            m_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
            m_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
            if mc["icon"] != null:
                m_icon.texture = mc["icon"] as Texture2D
            if bool(mc["dim"]):
                m_icon.modulate = Color(0.55, 0.55, 0.55, 0.9)
            m_hb.add_child(m_icon)

            var m_lbl := Label.new()
            m_lbl.text = str(mc["label"])
            m_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            m_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
            m_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
            m_hb.add_child(m_lbl)

            var m_key: String = str(mc["key"])
            m_card.mouse_entered.connect(func() -> void:
                m_card.self_modulate = Color(0.65, 0.65, 0.65, 1.0)
                if SoundManager != null and SoundManager.has_method("play_sfx"):
                    SoundManager.play_sfx("CursorMoveA")
                show_description.call(m_key)
            )
            m_card.mouse_exited.connect(func() -> void:
                m_card.self_modulate = Color(0.252028, 0.252028, 0.252028, 1.0)
            )
            m_card.gui_input.connect(func(event: InputEvent) -> void:
                var is_click: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
                var is_touch: bool = (event is InputEventScreenTouch and event.pressed)
                if is_click or is_touch:
                    if SoundManager != null and SoundManager.has_method("play_sfx"):
                        SoundManager.play_sfx("CursorMoveA")
                    show_description.call(m_key)
            )
            var m_hit := Button.new()
            m_hit.self_modulate = Color(1, 1, 1, 0)
            m_card.add_child(m_hit)
            m_card.move_child(m_hit, 0)
            m_hit.pressed.connect(func() -> void: show_description.call(m_key))
            material_page.add_child(m_card)

        show_description.call(selected_key[0])

    for i in range(entries.size()):
        var item: Dictionary = entries[i]
        var b_id: String = str(item["id"])
        var d_key: String = "Blessing:" + b_id

        var slot_card := PanelContainer.new()
        slot_card.custom_minimum_size = Vector2(500, 62)
        slot_card.self_modulate = Color(0.252028, 0.252028, 0.252028, 1.0)
        slot_card.mouse_filter = Control.MOUSE_FILTER_STOP
        if slot_style != null:
            slot_card.add_theme_stylebox_override("panel", slot_style)
        blessing_page.add_child(slot_card)

        var row_hb := HBoxContainer.new()
        row_hb.mouse_filter = Control.MOUSE_FILTER_PASS
        row_hb.add_theme_constant_override("separation", 14)
        slot_card.add_child(row_hb)

        var icon_rect := TextureRect.new()
        icon_rect.custom_minimum_size = Vector2(46, 46)
        icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
        var item_tex: Texture2D = load(str(item["icon"])) as Texture2D
        if item_tex == null:
            item_tex = blessing_tex
        icon_rect.texture = item_tex
        row_hb.add_child(icon_rect)

        var info_lbl := Label.new()
        info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        info_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        info_lbl.clip_text = true
        info_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
        row_hb.add_child(info_lbl)

        var right_vb := VBoxContainer.new()
        right_vb.size_flags_horizontal = Control.SIZE_SHRINK_END
        right_vb.alignment = BoxContainer.ALIGNMENT_CENTER
        right_vb.mouse_filter = Control.MOUSE_FILTER_PASS
        row_hb.add_child(right_vb)

        var price_rtl := RichTextLabel.new()
        price_rtl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        price_rtl.bbcode_enabled = true
        price_rtl.fit_content = true
        price_rtl.autowrap_mode = TextServer.AUTOWRAP_OFF
        price_rtl.mouse_filter = Control.MOUSE_FILTER_IGNORE
        right_vb.add_child(price_rtl)

        var act_btn := Button.new()
        act_btn.custom_minimum_size = Vector2(88, 0)
        act_btn.text = "BERKAHI"
        right_vb.add_child(act_btn)

        var try_grant := func() -> void:
            show_description.call(d_key)
            if grant_noa_blessing(b_id):
                if SoundManager != null and SoundManager.has_method("play_sfx"):
                    SoundManager.play_sfx("EquipWeapon")
                refresh_ui.call()
                _show_noa_synergy_active_popup()
            else:
                if SoundManager != null and SoundManager.has_method("play_sfx"):
                    SoundManager.play_sfx("CursorMoveA")

        act_btn.pressed.connect(try_grant)

        var _last_tap: Array[int] = [0]
        var select_card_fn := func() -> void:
            for c_idx in range(card_nodes.size()):
                var c_panel: PanelContainer = card_nodes[c_idx]
                if is_instance_valid(c_panel):
                    c_panel.self_modulate = Color(1.0, 1.0, 1.0, 1.0) if c_idx == i else Color(0.252028, 0.252028, 0.252028, 1.0)
            slot_card.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
            if not act_btn.disabled:
                act_btn.grab_focus()
            if SoundManager != null and SoundManager.has_method("play_sfx"):
                SoundManager.play_sfx("CursorMoveA")
            show_description.call(d_key)

        var hit_btn := Button.new()
        hit_btn.self_modulate = Color(1, 1, 1, 0)
        slot_card.add_child(hit_btn)
        slot_card.move_child(hit_btn, 0)
        hit_btn.pressed.connect(select_card_fn)
        slot_card.gui_input.connect(func(event: InputEvent) -> void:
            var is_click: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
            var is_touch: bool = (event is InputEventScreenTouch and event.pressed)
            if is_click or is_touch:
                var now_ms: int = Time.get_ticks_msec()
                if now_ms - _last_tap[0] < 140:
                    return
                _last_tap[0] = now_ms
                select_card_fn.call()
                get_viewport().set_input_as_handled()
        )

        slot_card.mouse_entered.connect(func() -> void:
            slot_card.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
            if SoundManager != null and SoundManager.has_method("play_sfx"):
                SoundManager.play_sfx("CursorMoveA")
            show_description.call(d_key)
        )
        slot_card.mouse_exited.connect(func() -> void:
            if not act_btn.has_focus():
                var act_now: Array = _get_active_noa_blessings()
                var is_on: bool = false
                for a in act_now:
                    if a is Dictionary and str(a.get("type", "")).to_lower() == b_id:
                        is_on = true
                        break
                slot_card.self_modulate = Color(1.0, 1.0, 1.0, 1.0) if is_on else Color(0.252028, 0.252028, 0.252028, 1.0)
        )
        act_btn.focus_entered.connect(func() -> void:
            slot_card.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
            if SoundManager != null and SoundManager.has_method("play_sfx"):
                SoundManager.play_sfx("CursorMoveA")
            show_description.call(d_key)
        )
        act_btn.focus_exited.connect(func() -> void:
            var act_now: Array = _get_active_noa_blessings()
            var is_on: bool = false
            for a in act_now:
                if a is Dictionary and str(a.get("type", "")).to_lower() == b_id:
                    is_on = true
                    break
            slot_card.self_modulate = Color(1.0, 1.0, 1.0, 1.0) if is_on else Color(0.252028, 0.252028, 0.252028, 1.0)
        )

        card_nodes.append(slot_card)
        name_labels.append(info_lbl)
        price_labels.append(price_rtl)
        action_btns.append(act_btn)

    refresh_ui.call()
    if not action_btns.is_empty():
        action_btns[0].grab_focus()

func _input(event: InputEvent) -> void:
    if get_node_or_null("NoaBlessingLayer") != null:
        if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
            _close_noa_blessing_panel()
            get_viewport().set_input_as_handled()
