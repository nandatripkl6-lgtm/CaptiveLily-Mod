extends CanvasLayer

@onready var texture_rect: TextureRect = $Control / Container / MarginContainer / HBoxContainer / TextureRect
@onready var label: Label = $Control / Container / MarginContainer / HBoxContainer / VBoxContainer / LabelDescription
@onready var label_name: Label = $Control / Container / MarginContainer / HBoxContainer / VBoxContainer / LabelName
@onready var label_instruction: Label = $Control / Container / MarginContainer / HBoxContainer / VBoxContainer / LabelInstruction
@onready var effect: TextureRect = $Control / Container / MarginContainer / HBoxContainer / TextureRect / Effect
@onready var effect_2: TextureRect = $Control / Container / MarginContainer / HBoxContainer / TextureRect / Effect2
@onready var effect_3: TextureRect = $Control / Container / MarginContainer / HBoxContainer / TextureRect / Effect3


var item: = ""
var can_input = false

var _prev_game_pause: bool = false
var _synergy_close_btn: Control = null

const NOA_BLESSING_ICONS := {
	"chrono": "res://weapons_system/weapon_sprites/law_of_time.png",
	"vitality": "res://weapons_system/weapon_sprites/blessing_of_the_angel.png",
	"might": "res://weapons_system/weapon_sprites/Katana.png",
	"avarice": "res://resources/props/coin-d.png",
	"frost": "res://weapons_system/weapon_sprites/ice.png",
	"blood": "res://weapons_system/weapon_sprites/bone_reaper.png",
	"thunder": "res://weapons_system/weapon_sprites/tempest_arc.png",
	"flame": "res://weapons_system/weapon_sprites/warchief_totem.png"
}

const NOA_SYNERGY_POPUP_DATA := {
	"chrono+might": ["TEMPORAL OVERDRIVE", "res://weapons_system/weapon_sprites/law_of_time.png", "-15% Cooldown semua Core Module & setiap 5 hit Core memicu ledakan waktu area (35% damage + slow 40%)."],
	"chrono+vitality": ["ETERNAL REJUVENATION", "res://weapons_system/weapon_sprites/blessing_of_the_angel.png", "Cooldown heal Vitality dipersingkat menjadi 4.0s & setiap heal memulihkan +15 energi semua skill."],
	"avarice+chrono": ["GOLDEN HOURGLASS", "res://weapons_system/weapon_sprites/body_of_plunder.png", "Bonus damage pasif Chrono naik menjadi +15%; setiap memperoleh koin memberi +4 energi skill & -0.12s CD Core."],
	"chrono+frost": ["STASIS GLACIATION", "res://weapons_system/weapon_sprites/eye_of_insight.png", "Durasi slow Frost diperpanjang menjadi 2.6s & musuh melambat menerima +25% damage tambahan."],
	"blood+chrono": ["CRIMSON ACCELERATION", "res://weapons_system/weapon_sprites/power_of_maou.png", "Tick Bleed lebih cepat (0.4s x 5 tick) & setiap tick memulihkan +3 energi semua skill."],
	"chrono+thunder": ["CHAIN RESONANCE", "res://weapons_system/weapon_sprites/tempest_arc.png", "Petir Thunder melompat ke 2 target (jarak 220px) dengan 50% damage."],
	"chrono+flame": ["WILDFIRE SURGE", "res://weapons_system/weapon_sprites/abyssal_sovereign.png", "Tick Flame lebih cepat (0.45s x 5 tick) & meledak area 95px saat musuh terbakar mati."],
	"might+vitality": ["JUGGERNAUT BLOODLUST", "res://weapons_system/weapon_sprites/v_katana.png", "+15% damage Core Module saat HP >50%; ambang hit heal Vitality berkurang -2 hit saat HP <=50%."],
	"avarice+vitality": ["CRIMSON TREASURY", "res://weapons_system/weapon_sprites/medical.png", "Konversi 80 koin = +1 HP; jika HP sudah penuh, heal Vitality dikonversi menjadi +25 Koin."],
	"frost+vitality": ["GLACIAL SANCTUARY", "res://weapons_system/weapon_sprites/ice.png", "Slow Frost meningkat menjadi 65% & menyerang musuh melambat mengurangi CD heal Vitality -0.6s."],
	"blood+vitality": ["SANGUINE VITAE", "res://weapons_system/weapon_sprites/bone_reaper.png", "Ambang hit heal Vitality berkurang -2 hit & membunuh musuh Bleed memulihkan +2 HP."],
	"thunder+vitality": ["STATIC VITALITY", "res://weapons_system/weapon_sprites/silver_waltz.png", "Sambaran petir memberi +20% kecepatan gerak singkat & mengurangi CD heal Vitality -0.5s."],
	"flame+vitality": ["CAUTERIZE", "res://weapons_system/weapon_sprites/warchief_totem.png", "Musuh yang mati dalam status Flame memulihkan +1 HP (CD 3.5s)."],
	"avarice+might": ["GILDED EXECUTION", "res://weapons_system/weapon_sprites/body_of_plunder.png", "Cap bonus damage koin Avarice naik ke +40% (+2%/100 koin) & +8 Koin setiap kill dari Core Module."],
	"frost+might": ["SHATTER IMPACT", "res://weapons_system/weapon_sprites/golem_core.png", "Serangan Core pada musuh Frost memicu ledakan serpihan es +28% damage & knockback +80."],
	"blood+might": ["HEMORRHAGE RUPTURE", "res://weapons_system/weapon_sprites/power_of_maou.png", "Damage tick Bleed naik menjadi 20% & +15% damage langsung pada musuh yang sedang Bleed."],
	"might+thunder": ["THUNDERLORD WRATH", "res://weapons_system/weapon_sprites/tempest_arc.png", "Damage lompatan petir naik menjadi 65% & jarak lompat diperluas menjadi 220px."],
	"flame+might": ["HELLFIRE DETONATION", "res://weapons_system/weapon_sprites/soul_lantern.png", "Damage tick Flame naik menjadi 18% & +15% damage langsung pada musuh yang sedang terbakar."],
	"avarice+frost": ["GILDED PERMAFROST", "res://weapons_system/weapon_sprites/ice.png", "Membunuh musuh yang melambat menjatuhkan +15 Koin tambahan."],
	"avarice+blood": ["BLOOD MONEY", "res://weapons_system/weapon_sprites/bone_reaper.png", "Membunuh musuh saat/karena Bleed menjatuhkan +18 Koin tambahan."],
	"avarice+thunder": ["ARCANE MINT", "res://weapons_system/weapon_sprites/silver_waltz.png", "Setiap lompatan petir Thunder menghasilkan +6 Koin secara langsung."],
	"avarice+flame": ["SMELTING GOLD", "res://weapons_system/weapon_sprites/soul_lantern.png", "Membunuh musuh saat terbakar menjatuhkan +16 Koin tambahan."],
	"blood+frost": ["FROSTBITE HEMORRHAGE", "res://weapons_system/weapon_sprites/eye_of_insight.png", "Musuh yang terkena Frost & Bleed bersamaan menerima +30% damage total."],
	"frost+thunder": ["SUPERCONDUCT", "res://weapons_system/weapon_sprites/tempest_arc.png", "Petir Thunder pada musuh melambat memicu ledakan area 95px (55% damage + slow)."],
	"flame+frost": ["THERMAL SHOCK", "res://weapons_system/weapon_sprites/matter_creation.png", "Mengenai musuh Frost dengan Flame (atau sebaliknya) memicu ledakan uap 45% damage."],
	"blood+thunder": ["GALVANIC SIPHON", "res://weapons_system/weapon_sprites/silver_waltz.png", "Petir Thunder menyebarkan Bleed ke target & memulihkan +1 HP setiap 4 sambaran."],
	"blood+flame": ["CINDER PLAGUE", "res://weapons_system/weapon_sprites/abyssal_sovereign.png", "Musuh mati saat terbakar/berdarah menyebarkan Bleed & Flame ke radius 120px."],
	"flame+thunder": ["PLASMA STORM", "res://weapons_system/weapon_sprites/matter_creation.png", "Sambaran petir Thunder memicu api Flame pada target & +25% damage elemen."]
}

func _close_blessing_synergy_popup() -> void:
	if is_queued_for_deletion():
		return
	Game.pause = _prev_game_pause
	if SoundManager != null and SoundManager.has_method("play_sfx"):
		SoundManager.play_sfx("OpenShop")
	queue_free()

func _setup_blessing_synergy_ui(pair_key: String) -> void:
	layer = 300
	process_mode = Node.PROCESS_MODE_ALWAYS
	var parts: PackedStringArray = pair_key.split("+")
	var b1: String = parts[0] if parts.size() >= 1 else ""
	var b2: String = parts[1] if parts.size() >= 2 else ""
	var info: Array = NOA_SYNERGY_POPUP_DATA.get(pair_key, ["SINERGI BERKAH NOA", "res://weapons_system/weapon_sprites/blessing_of_the_angel.png", "Kombinasi dua Berkah Noa aktif secara bersamaan."])
	var syn_title: String = str(info[0])
	var logo_path: String = str(info[1])
	var syn_desc: String = str(info[2])

	var logo_tex: Texture2D = load(logo_path) as Texture2D
	if logo_tex != null:
		texture_rect.texture = logo_tex
	effect.self_modulate = Color(1.0, 0.9, 0.35, 1.0)
	effect_2.self_modulate = Color(0.45, 0.95, 1.0, 0.9)
	effect_3.self_modulate = Color(1.0, 0.85, 0.3, 1.0)

	# Tambahkan 2 lencana ikon berkah penyusun di sudut bawah logo sinergi
	for idx in range(2):
		var bk: String = b1 if idx == 0 else b2
		var bp: String = str(NOA_BLESSING_ICONS.get(bk, ""))
		if bp != "" and ResourceLoader.exists(bp):
			var badge := TextureRect.new()
			badge.texture = load(bp) as Texture2D
			badge.custom_minimum_size = Vector2(28, 28)
			badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			badge.anchor_left = 0.0 if idx == 0 else 1.0
			badge.anchor_right = 0.0 if idx == 0 else 1.0
			badge.anchor_top = 1.0
			badge.anchor_bottom = 1.0
			badge.offset_left = -4.0 if idx == 0 else -24.0
			badge.offset_right = 24.0 if idx == 0 else 4.0
			badge.offset_top = -24.0
			badge.offset_bottom = 4.0
			texture_rect.add_child(badge)

	label_name.text = "SINERGI AKTIF: " + syn_title
	label_name.add_theme_color_override("font_color", Color(1.0, 0.88, 0.32, 1.0))
	label.text = "[%s + %s]
%s" % [b1.to_upper(), b2.to_upper(), syn_desc]
	label_instruction.text = "Tekan tombol [X] di bagian bawah untuk menutup"
	label_instruction.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0, 0.95))

	_ensure_bottom_close_btn()
	$Control.add_to_group("synergy_popup")

func _ready() -> void :
	_prev_game_pause = Game.pause
	Game.pause = true
	show_item(item)


func _process(delta: float) -> void :
	effect.rotation += 0.1 * delta
	effect_2.rotation -= 0.1 * delta
	effect_3.rotation += 0.15 * delta



func show_item(v: String) -> void :
	SoundManager.play_sfx("ItemGet")
	if v.begins_with("blessing_synergy:"):
		_setup_blessing_synergy_ui(v.substr("blessing_synergy:".length()))
	match v:
		"old_pendant":
			texture_rect.texture = load("res://resources/UI/icon/old_pendant.png")
			label.text = "OLD_PENDANT_DES"
			label_name.text = "OLD_PENDANT"
		"heart_container":
			texture_rect.texture = load("res://resources/UI/icon/heart_container.png")
			label.text = "HEART_CONTAINER_DES"
			label_name.text = "HEART_CONTAINER"
		"body_of_plunder":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/body_of_plunder.png")
			label.text = "BODY_OF_PLUNDER_SPEC"
			label_name.text = "BODY_OF_PLUNDER"
		"holy_water":
			texture_rect.texture = load("res://resources/UI/icon/potion.png")
			label.text = "HOLY_WATER_DES"
			label_name.text = "HOLY_WATER"
		"eye_of_insight":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/eye_of_insight.png")
			label.text = "EYE_OF_INSIGHT_SPEC"
			label_name.text = "EYE_OF_INSIGHT"
		"blessing_of_the_angel":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/blessing_of_the_angel.png")
			label.text = "BLESSING_OF_THE_ANGEL_SPEC"
			label_name.text = "BLESSING_OF_THE_ANGEL"
		"holy_water_noa":
			texture_rect.texture = load("res://resources/UI/icon/potion.png")
			label.text = tr("HOLY_WATER_DES") + "\n" + tr("HOLY_WATER_NOA_DES")
			label_name.text = "HOLY_WATER"
		"katana":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/v_katana.png")
			label.text = "VALETTE_KATANA_DES"
			label_name.text = "VALETTE_KATANA"
		"ring":
			texture_rect.texture = load("res://resources/UI/icon/ring.png")
			label.text = "LILIANE_RING_DES"
			label_name.text = "LILIANE_RING"
		"law_of_time":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/law_of_time.png")
			label.text = tr("LAW_OF_TIME_SPEC").format({"time": Game.player_skill.law_of_time_lasttime})
			label_name.text = "LAW_OF_TIME"
		"matter_creation":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/matter_creation.png")
			label.text = tr("MATTER_CREATION_SPEC").format({"time": Game.player_skill.matter_creation_lasttime})
			label_name.text = "MATTER_CREATION"
		"power_of_maou":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/power_of_maou.png")
			label.text = tr("POWER_OF_MAOU_SPEC").format({"time": Game.player_skill.power_of_maou_lasttime})
			label_name.text = "POWER_OF_MAOU"
		"tempest_arc":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/tempest_arc.png")
			label_name.text = "TEMPEST ARC (CORE MODULE)"
			label.text = "Core Module serangan otomatis yang menembakkan petir sian berantai hingga ke 4 musuh sekaligus. Dapat dipasang melalui tab CORE MODULE di Toko atau Weapon Box."
		"abyssal_sovereign":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/abyssal_sovereign.png")
			label_name.text = "ABYSSAL SOVEREIGN (CORE MODULE)"
			label.text = "Core Module serangan otomatis yang membuka lubang hitam gerhana untuk menarik musuh ke pusat sebelum meledak. Dapat dipasang melalui tab CORE MODULE di Toko atau Weapon Box."
		"golem_core":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/golem_core.png")
			label_name.text = "GOLEM CORE (CORE MODULE)"
			label.text = "Core Module serangan otomatis yang menjatuhkan pilar granit & gelombang gempa amber ke musuh. Dapat dipasang atau dilepas melalui tab CORE MODULE di Toko atau Weapon Box."
		"vital_ward":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/medical.png")
			label_name.text = "VITAL WARD (CORE MODULE)"
			label.text = "Core Module pasangan Vitality: memicu serangan proteksi & peluang memulihkan 1 HP. Dapat dipasang melalui tab CORE MODULE di Toko atau Weapon Box."
		"gilded_surge":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/body_of_plunder.png")
			label_name.text = "GILDED SURGE (CORE MODULE)"
			label.text = "Core Module pasangan Avarice: memicu serangan kilat emas & menambah bonus uang saat mengenai target. Dapat dipasang melalui tab CORE MODULE di Toko atau Weapon Box."
		"red_chain":
			texture_rect.texture = load("res://characters/7th/chain_bind.png")
			label_name.text = "RANTAI MERAH (CORE MODULE)"
			label.text = "Core Module serangan otomatis yang menembakkan rantai merah ke musuh terdekat. Dapat dipasang atau dilepas melalui tab CORE MODULE di Toko."

		"bone_reaper":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/bone_reaper.png")
			label_name.text = "BONE REAPER (CORE MODULE)"
			label.text = "Core Module serangan otomatis: dua pedang tulang berputar mengelilingi pemain dan menebas musuh sekitar. Dapat dipasang melalui tab CORE MODULE di Toko atau Weapon Box."
		"warchief_totem":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/warchief_totem.png")
			label_name.text = "WARCHIEF TOTEM (CORE MODULE)"
			label.text = "Core Module serangan otomatis: menancapkan totem api yang membakar musuh sekitar selama 5 detik. Dapat dipasang melalui tab CORE MODULE di Toko atau Weapon Box."
		"soul_lantern":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/soul_lantern.png")
			label_name.text = "SOUL LANTERN (CORE MODULE)"
			label.text = "Core Module serangan otomatis: melepas tiga bola jiwa yang mengejar musuh terdekat. Dapat dipasang melalui tab CORE MODULE di Toko atau Weapon Box."
		"silver_waltz":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/silver_waltz.png")
			label_name.text = "SILVER WALTZ (CORE MODULE)"
			label.text = "Core Module serangan otomatis: menebas hingga 4 musuh terdekat. Aktivasi ke-3 memicu 9 tebasan area dan sambaran petir Valette dengan efek PARALYZE selama 0,8 detik. Dapat dipasang melalui tab CORE MODULE di Toko atau Weapon Box."
		"law_of_time_order":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/law_of_time.png")
			label_name.text = "LAW OF TIME ORDER (CORE MODULE)"
			label.text = "Core Module serangan otomatis: membuka segel stasis waktu + menembakkan 12 bola sihir arah jam. Setiap tembakan ke-3 memanggil Menara Waktu dengan sapuan laser berputar 180 derajat!"
		"crimson_eclipse":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/Katana.png")
			label_name.text = "CRIMSON ECLIPSE (CORE MODULE)"
			label.text = "Core Module serangan otomatis: sabit bulan merah melingkar yang meninggalkan pendarahan tertunda. Dapat dipasang melalui tab CORE MODULE di Toko atau Weapon Box."
		"frost_monolith":
			texture_rect.texture = load("res://resources/UI/ice.png")
			label_name.text = "FROST MONOLITH (CORE MODULE)"
			label.text = "Core Module serangan otomatis: obelisk es yang membekukan musuh lalu meledak jadi serpihan. Dapat dipasang melalui tab CORE MODULE di Toko atau Weapon Box."
		"seraphic_rail":
			texture_rect.texture = load("res://weapons_system/weapon_sprites/matter_creation.png")
			label_name.text = "SERAPHIC RAIL (CORE MODULE)"
			label.text = "Core Module serangan otomatis: berkas laser suci yang menembus seluruh musuh segaris. Dapat dipasang melalui tab CORE MODULE di Toko atau Weapon Box."
	# rarity_tag
	if v == "law_of_time_order":
		label_name.text = "[LEGENDARY] " + label_name.text
		label_name.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
	elif v in ["red_chain", "silver_waltz"]:
		label_name.text = "[EPIC] " + label_name.text
		label_name.add_theme_color_override("font_color", Color(0.85, 0.55, 1.0))
	var tween = get_tree().create_tween()
	tween.tween_property($Control, "modulate:a", 1.0, 1).from(0.0)
	tween.parallel().tween_property($Control, "scale", Vector2(1.0, 1.0), 1).from(Vector2(1.2, 1.2))
	await tween.finished
	can_input = true



func _input(event: InputEvent) -> void :
	if item.begins_with("blessing_synergy:"):
		return
	if not can_input:
		return

	if item == "old_pendant" and event.is_action_pressed("interact"):
		Game.weapon_current_stats.quick_slot_1 = "Revolver"
		Game.weapon_current_stats.quick_slot_5 = "Sword"
		Game.inventory_data.items["old_pendant"] = 1
		Game.inventory_data.item_get.emit("old_pendant")
		Game.inventory_data.item_get.emit("REVOLVER")
		Game.inventory_data.item_get.emit("LONGSWORD")
		Game.cursor.check_weapon_cursor()
		Game.pause = false
		SoundManager.play_sfx("OpenShop")
		queue_free()


	if item == "heart_container" and event.is_action_pressed("interact"):
		Game.inventory_data.items["heart_container"] += 1
		Game.inventory_data.item_get.emit("heart_container")
		Game.cursor.check_weapon_cursor()
		Game.pause = false
		SoundManager.play_sfx("OpenShop")
		queue_free()

	if item == "body_of_plunder" and event.is_action_pressed("interact"):
		Game.inventory_data.items["body_of_plunder"] = 1
		Game.cursor.check_weapon_cursor()
		Game.pause = false
		SoundManager.play_sfx("OpenShop")
		queue_free()

	if item == "holy_water" and event.is_action_pressed("interact"):
		Game.effect_manager.spawn_heal_effect()
		Game.player_stats.full_heal()
		Game.cursor.check_weapon_cursor()
		Game.pause = false
		Game.dialogue_manager.set_dialogue.emit()
		SoundManager.play_sfx("OpenShop")
		queue_free()

	if item == "holy_water_noa" and event.is_action_pressed("interact"):
		Game.effect_manager.spawn_heal_effect()
		Game.player_stats.full_heal()
		Game.cursor.check_weapon_cursor()
		Game.pause = false
		Game.dialogue_manager.set_dialogue.emit()
		SoundManager.play_sfx("OpenShop")
		queue_free()


	if item == "eye_of_insight" and event.is_action_pressed("interact"):
		Game.inventory_data.items["eye_of_insight"] = 1
		Game.cursor.check_weapon_cursor()
		Game.pause = false
		SoundManager.play_sfx("OpenShop")
		queue_free()

	if item == "blessing_of_the_angel" and event.is_action_pressed("interact"):
		Game.inventory_data.items["blessing_of_the_angel"] = 1
		Game.cursor.check_weapon_cursor()
		Game.pause = false
		SoundManager.play_sfx("OpenShop")
		queue_free()

	if item == "katana" and event.is_action_pressed("interact"):
		Game.weapon_current_stats.quick_slot_5 = "Katana"
		var cur_sc := get_tree().current_scene
		var in_endless := (cur_sc != null and cur_sc.scene_file_path.ends_with("endless_mode.tscn"))
		if not in_endless:
			Game.is_in_story = true
			Dialogic.start("chapter2", "2-boss-save-2")
		Game.pause = false
		SoundManager.play_sfx("OpenShop")
		queue_free()

	if (item == "tempest_arc" or item == "abyssal_sovereign") and event.is_action_pressed("interact"):
		Game.pause = false
		SoundManager.play_sfx("OpenShop")
		queue_free()

	if item == "golem_core" and event.is_action_pressed("interact"):
		Game.pause = false
		SoundManager.play_sfx("OpenShop")
		queue_free()

	if item == "red_chain" and event.is_action_pressed("interact"):
		Game.pause = false
		SoundManager.play_sfx("OpenShop")
		queue_free()

	if item == "ring" and event.is_action_pressed("interact"):
		Game.inventory_data.items["ring"] = 1
		Game.inventory_data.item_get.emit("ring")
		Game.pause = false
		Game.cursor.check_weapon_cursor()
		SoundManager.play_sfx("OpenShop")
		queue_free()

	if item == "law_of_time" and event.is_action_pressed("interact"):
		Game.inventory_data.items["law_of_time"] = 1
		Game.pause = false
		Game.cursor.check_weapon_cursor()
		SoundManager.play_sfx("OpenShop")
		queue_free()

	if item == "matter_creation" and event.is_action_pressed("interact"):
		Game.inventory_data.items["matter_creation"] = 1
		Game.pause = false
		Game.cursor.check_weapon_cursor()
		SoundManager.play_sfx("OpenShop")
		queue_free()

	if item == "power_of_maou" and event.is_action_pressed("interact"):
		Game.inventory_data.items["power_of_maou"] = 1
		Game.pause = false
		Game.cursor.check_weapon_cursor()
		SoundManager.play_sfx("OpenShop")
		queue_free()

	# core_popup_fix
	if item in ["law_of_time_order", "seraphic_rail", "crimson_eclipse", "frost_monolith", "vital_ward", "gilded_surge", "bone_reaper", "warchief_totem", "soul_lantern", "silver_waltz"] and event.is_action_pressed("interact"):
		Game.pause = false
		SoundManager.play_sfx("OpenShop")
		queue_free()

	get_viewport().set_input_as_handled()


func _ensure_bottom_close_btn() -> void:
	# Tombol silang (X) di bagian bawah pop-up (hindari pojok kanan atas yang dipakai tombol mod)
	var container: Control = $Control/Container as Control
	var close_holder := Control.new()
	close_holder.name = "SynergyCloseHolder"
	close_holder.custom_minimum_size = Vector2(44, 44)
	close_holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_holder.size_flags_vertical = Control.SIZE_SHRINK_END
	close_holder.z_index = 30
	close_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	close_holder.anchor_left = 0.5
	close_holder.anchor_right = 0.5
	close_holder.anchor_top = 1.0
	close_holder.anchor_bottom = 1.0
	close_holder.offset_left = -22.0
	close_holder.offset_right = 22.0
	close_holder.offset_top = -52.0
	close_holder.offset_bottom = -8.0
	container.add_child(close_holder)

	var x_btn := Button.new()
	x_btn.name = "CloseSynergyCrossBtn"
	x_btn.text = "X"
	x_btn.custom_minimum_size = Vector2(44, 44)
	x_btn.anchor_left = 0.0
	x_btn.anchor_right = 1.0
	x_btn.anchor_top = 0.0
	x_btn.anchor_bottom = 1.0
	x_btn.z_index = 35
	x_btn.focus_mode = Control.FOCUS_NONE
	x_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	x_btn.add_theme_font_size_override("font_size", 20)
	x_btn.add_theme_color_override("font_color", Color(1.0, 0.92, 0.85, 1.0))
	x_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.35, 0.35, 1.0))
	x_btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.2, 0.2, 1.0))
	x_btn.pressed.connect(_close_blessing_synergy_popup)
	x_btn.gui_input.connect(func(ev: InputEvent) -> void:
		var is_click: bool = (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT)
		var is_touch: bool = (ev is InputEventScreenTouch and ev.pressed)
		if is_click or is_touch:
			_close_blessing_synergy_popup()
			x_btn.accept_event()
	)
	close_holder.add_child(x_btn)
	_synergy_close_btn = x_btn