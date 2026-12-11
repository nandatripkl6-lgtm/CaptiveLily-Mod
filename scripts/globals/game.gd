extends Node

var player: Player = null
var UI: UIControler = null



var current_chapter: = 1
var current_level: = 7
var is_in_story: = false:
	set(v):
		is_in_story = v
		cinema_mode.set_cinema_on(is_in_story)
		if is_in_story:
			cursor.change_cursor(1)
		else:
			cursor.check_weapon_cursor()
var is_in_battle: = false:
	set(v):
		is_in_battle = v
		player_skill.skill_energy_update.emit()
		if is_in_battle == false:
			player_skill.is_law_of_time_on = false
			player_skill.law_of_time_timer = 0.0
var pause: = false




var is_loaded: = false
var is_dead_back: = false

var in_gallary_mode: = false
var is_endless_mode: = false
var endless_wave: int = 0
var endless_kills: int = 0
var endless_in_shop: bool = false
var endless_weapon_damage_bonus: float = 0.0
var endless_weapon_fire_rate_bonus: float = 0.0
var equipped_core_module: String = ""
var katana_core_module: String = ""
var unlocked_core_modules: Array[String] = []
var cheat_unlimited_ammo: bool = false
var cheat_god_mode: bool = false
var cheat_auto_aim: bool = false
var cheat_auto_dodge: bool = false
var cheat_auto_fire: bool = false
var cheat_no_cooldown: bool = false
var cheat_damage_multiplier: float = 1.0


@onready var weapon_current_stats: WeaponCurrentStats = $WeaponCurrentStats
@onready var player_stats: PlayerStats = $PlayerStats
@onready var effect_manager: EffectManager = $EffectManager
@onready var cursor: Cursor = $CanvasLayer2 / Cursor
@onready var inventory_data: InventoryData = $InventoryData
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var cinema_mode: CinemaMode = $CinemaMode
@onready var dialogue_manager: DialogueManager = $DialogueManager
@onready var flag_manager: FlagManager = $FlagManager
@onready var event_bus: EventBus = $EventBus
@onready var player_skill: PlayerSkill = $PlayerSkill
@onready var time_scale_manager: TimeScaleManager = $TimeScaleManager




func unlock_core_module(module_id: String, auto_equip: bool = true) -> void :
	if module_id == "":
		return

	if not unlocked_core_modules.has(module_id):
		unlocked_core_modules.append(module_id)

	if not auto_equip:
		return

	var eq_arr: Array[String] = []

	if has_meta("equipped_core_modules"):
		var raw_arr = get_meta("equipped_core_modules")
		if raw_arr is Array:
			for item in raw_arr:
				var sid := str(item).strip_edges()
				if sid != "" and not eq_arr.has(sid):
					eq_arr.append(sid)
					if eq_arr.size() >= 2:
						break

	# Kompatibilitas dengan save lama.
	if eq_arr.is_empty() and equipped_core_module != "":
		eq_arr.append(equipped_core_module)

	# Core yang sama sudah terpasang.
	if eq_arr.has(module_id):
		return

	# Kedua slot sudah penuh.
	if eq_arr.size() >= 2:
		return

	# Lepas dari katana jika modul yang sama sedang terpasang di katana.
	if module_id == katana_core_module:
		set_katana_core_module("")

	if eq_arr.is_empty():
		# Slot pertama kosong: pasang sebagai Core utama dan sinkronkan daftar.
		equip_core_module(module_id)
		var single_arr: Array[String] = [module_id]
		set_meta("equipped_core_modules", single_arr)
	else:
		# Slot pertama terisi: tambahkan ke slot kedua tanpa mengganti Core utama.
		eq_arr.append(module_id)
		set_meta("equipped_core_modules", eq_arr)

func equip_core_module(module_id: String) -> void :
	if module_id != "" and not unlocked_core_modules.has(module_id):
		unlocked_core_modules.append(module_id)
	if module_id != "" and katana_core_module == module_id:
		set_katana_core_module("")
	equipped_core_module = module_id
	var eq_arr: Array[String] = []
	if has_meta("equipped_core_modules") and get_meta("equipped_core_modules") is Array:
		for e in get_meta("equipped_core_modules"):
			var sid := str(e)
			if sid != "" and not eq_arr.has(sid):
				eq_arr.append(sid)
	if module_id != "":
		if not eq_arr.has(module_id):
			eq_arr.append(module_id)
		if eq_arr.size() > 2:
			eq_arr = eq_arr.slice(eq_arr.size() - 2)
		set_meta("equipped_core_modules", eq_arr)
	if is_instance_valid(player) and "core_module_slot" in player:
		player.core_module_slot = module_id

func set_katana_core_module(module_id: String) -> void :
	if module_id != "" and not unlocked_core_modules.has(module_id):
		unlocked_core_modules.append(module_id)
	katana_core_module = module_id
	set_meta("katana_core_module", module_id)
	if module_id != "":
		var eq_arr: Array[String] = []
		if has_meta("equipped_core_modules"):
			var raw_ec = get_meta("equipped_core_modules")
			if raw_ec is Array:
				for e in raw_ec:
					var sid := str(e)
					if sid != "" and not eq_arr.has(sid):
						eq_arr.append(sid)
		if eq_arr.is_empty() and equipped_core_module != "":
			eq_arr.append(equipped_core_module)
		if eq_arr.has(module_id) or equipped_core_module == module_id:
			var filtered: Array[String] = []
			for item in eq_arr:
				if item != module_id:
					filtered.append(item)
			set_meta("equipped_core_modules", filtered)
			var next_primary: String = filtered[filtered.size() - 1] if not filtered.is_empty() else ""
			equipped_core_module = next_primary
			if is_instance_valid(player) and "core_module_slot" in player:
				player.core_module_slot = next_primary

func get_katana_core_module() -> String:
	return katana_core_module





func set_cheat_damage_multiplier(mult: float) -> void :
	cheat_damage_multiplier = clampf(mult, 0.1, 100.0)

func step_cheat_damage_multiplier(delta_step: float) -> void :
	set_cheat_damage_multiplier(snappedf(cheat_damage_multiplier + delta_step, 0.5))

func refresh_cheat_unlimited_ammo() -> void :
	if not cheat_unlimited_ammo:
		return
	if weapon_current_stats != null and "weapon_data" in weapon_current_stats:
		for w_key in weapon_current_stats.weapon_data.keys():
			var w_entry = weapon_current_stats.weapon_data[w_key]
			if w_entry is Dictionary:
				if "ammo" in w_entry:
					var mag_cap: int = 99
					if "weapon_stats" in weapon_current_stats and weapon_current_stats.weapon_stats.has(w_key):
						var st_entry = weapon_current_stats.weapon_stats[w_key]
						if st_entry is Dictionary and "magazine_size" in st_entry:
							var m_val: float = float(st_entry["magazine_size"])
							if m_val > 0.0:
								mag_cap = int(m_val)
					w_entry["ammo"] = maxi(int(w_entry["ammo"]), mag_cap)
				if "remain_ammo" in w_entry:
					w_entry["remain_ammo"] = maxi(int(w_entry["remain_ammo"]), 999)

func _tick_global_cheat(delta: float) -> void :
	if Engine.is_editor_hint():
		return
	if cheat_unlimited_ammo:
		refresh_cheat_unlimited_ammo()
	if cheat_god_mode and player_stats != null and player_stats.health < player_stats.max_health:
		player_stats.health = player_stats.max_health
func _process(delta: float) -> void :
	_tick_global_cheat(delta)

func save_endless_checkpoint_snapshot(wave_num: int, kills_value: int) -> bool:
	if not is_endless_mode or wave_num < 5 or Config == null:
		return false
	if inventory_data == null or weapon_current_stats == null or player_stats == null or player_skill == null:
		return false
	endless_kills = kills_value

	var _items: Dictionary = inventory_data.items.duplicate(true)
	var _core_ids: Array[String] = [
		"red_chain", "law_of_time_order", "golem_core", "tempest_arc",
		"abyssal_sovereign", "vital_ward", "gilded_surge", "crimson_eclipse",
		"frost_monolith", "seraphic_rail", "bone_reaper", "warchief_totem",
		"soul_lantern", "silver_waltz"
	]
	var _unlocked: Array[String] = []
	for _core_variant in unlocked_core_modules:
		var _core_id := str(_core_variant).strip_edges()
		if _core_id != "" and not _unlocked.has(_core_id):
			_unlocked.append(_core_id)
	for _owned_core_id in _core_ids:
		if int(_items.get(_owned_core_id, 0)) > 0 and not _unlocked.has(_owned_core_id):
			_unlocked.append(_owned_core_id)

	var _equipped: Array[String] = []
	var _raw_equipped: Variant = get_meta("equipped_core_modules", [])
	if _raw_equipped is Array:
		for _equipped_variant in _raw_equipped:
			var _equipped_id := str(_equipped_variant).strip_edges()
			if _equipped_id != "" and not _equipped.has(_equipped_id):
				_equipped.append(_equipped_id)
	if _equipped.is_empty() and equipped_core_module != "":
		_equipped.append(equipped_core_module)
	if _equipped.size() > 2:
		_equipped = _equipped.slice(_equipped.size() - 2)

	var _snapshot: Dictionary = {
		"schema_version": 2,
		"wave": wave_num,
		"total_kills": kills_value,
		"items": _items,
		"money": int(inventory_data.money),
		"endless_weapon_damage_bonus": endless_weapon_damage_bonus,
		"endless_weapon_fire_rate_bonus": endless_weapon_fire_rate_bonus,
		"health": int(player_stats.health),
		"max_health": int(player_stats.max_health),
		"noa_bonus_max_health": int(player_stats.noa_bonus_max_health),
		"quick_slots": [
			weapon_current_stats.quick_slot_1,
			weapon_current_stats.quick_slot_2,
			weapon_current_stats.quick_slot_3,
			weapon_current_stats.quick_slot_4,
			weapon_current_stats.quick_slot_5
		],
		"attachment_data": weapon_current_stats.attachment_data.duplicate(true),
		"weapon_data": weapon_current_stats.weapon_data.duplicate(true),
		"weapon_stats": weapon_current_stats.weapon_stats.duplicate(true),
		"skill_energy": [
			player_skill.blessing_of_the_angel_current_energy,
			player_skill.matter_creation_current_energy,
			player_skill.law_of_time_current_energy,
			player_skill.power_of_maou_current_energy
		],
		"unlocked_core_modules": _unlocked,
		"equipped_core_modules": _equipped,
		"equipped_core_module": equipped_core_module,
		"katana_core_module": katana_core_module
	}

	Config.ini_set_save_info("EndlessCheckpointWave", wave_num)
	Config.ini_set_save_info("EndlessCheckpointKills", kills_value)
	Config.ini_set_save_info("EndlessCheckpointKatana", int(_items.get("katana_level", 0)))
	Config.ini_set_save_info("EndlessCheckpointKatanaCore", katana_core_module)
	var _legacy_core_pairs: Array = [
		["EndlessCheckpointRedChain", "red_chain"],
		["EndlessCheckpointLawOfTime", "law_of_time_order"],
		["EndlessCheckpointGolemCore", "golem_core"],
		["EndlessCheckpointTempestArc", "tempest_arc"],
		["EndlessCheckpointAbyssalSovereign", "abyssal_sovereign"],
		["EndlessCheckpointVitalWard", "vital_ward"],
		["EndlessCheckpointGildedSurge", "gilded_surge"],
		["EndlessCheckpointCrimsonEclipse", "crimson_eclipse"],
		["EndlessCheckpointFrostMonolith", "frost_monolith"],
		["EndlessCheckpointSeraphicRail", "seraphic_rail"],
		["EndlessCheckpointBoneReaper", "bone_reaper"],
		["EndlessCheckpointWarchiefTotem", "warchief_totem"],
		["EndlessCheckpointSoulLantern", "soul_lantern"],
		["EndlessCheckpointSilverWaltz", "silver_waltz"]
	]
	for _pair in _legacy_core_pairs:
		Config.ini_set_save_info(str(_pair[0]), int(_items.get(str(_pair[1]), 0)))
	Config.ini_set_save_info("EndlessCheckpointEquippedCore", ",".join(_equipped))
	Config.ini_set_save_info("EndlessCheckpointSnapshotJSON", JSON.stringify(_snapshot))

	var _old_info: Dictionary = Config.load_save_info()
	if wave_num > int(_old_info.get("EndlessBestWave", 0)):
		Config.ini_set_save_info("EndlessBestWave", wave_num)

	print("[ENDLESS_SAVE] Complete snapshot saved. Wave=", wave_num,
		" Items=", _items.size(),
		" Weapons=", weapon_current_stats.weapon_data.size(),
		" Money=", inventory_data.money,
		" EquippedCores=", _equipped.size())
	return true
func reset_game():
	current_chapter = 1
	current_level = 9
	is_in_battle = false
	pause = false
	is_dead_back = false
	is_loaded = false
	is_in_story = false
	in_gallary_mode = false
	is_endless_mode = false
	endless_wave = 0
	endless_kills = 0
	endless_in_shop = false
	endless_weapon_damage_bonus = 0.0
	endless_weapon_fire_rate_bonus = 0.0
	equipped_core_module = ""
	katana_core_module = ""
	set_meta("katana_core_module", "")
	unlocked_core_modules.clear()
	# FIX AUDIT: clear stale equipped core state
	if has_meta("equipped_core_modules"):
		remove_meta("equipped_core_modules")
	if is_instance_valid(player):
		if "core_module_slot" in player:
			player.core_module_slot = ""
		if "_core_module_timers" in player:
			var core_timers = player.get("_core_module_timers")
			if core_timers is Dictionary:
				core_timers.clear()
	inventory_data.reset()
	player_stats.reset()
	cinema_mode.reset()
	weapon_current_stats.reset()
	dialogue_manager.reset()
	flag_manager.reset()
	player_skill.reset()
	time_scale_manager.clear_all()


func start_endless_mode() -> void:
	var save_info: Dictionary = Config.load_save_info()
	reset_game()
	is_endless_mode = true
	change_scene("res://scenes/endless_mode.tscn", 0.2)

func resume_endless_from_shop() -> void:
	endless_in_shop = false
	is_in_battle = true
	is_in_story = false
	pause = false
	change_scene("res://scenes/endless_mode.tscn", 0.5)


func death_control() -> void :
	is_in_battle = false

	if is_endless_mode:
		var sc := get_tree().current_scene
		if sc != null and sc.has_method("on_endless_player_died"):
			sc.call("on_endless_player_died")
		else:
			back_to_title()
		return
	if current_level in [8, 9]:
		game_over()
	elif current_chapter == 1 and current_level == 3:
		await get_tree().create_timer(3.0).timeout
		Game.UI.boss_hp_bar.hide_boss_hp()
		Dialogic.start("chapter1", "1-boss2")
		Game.is_in_story = true
	else:
		back_to_saferoom()
		player_stats.health = 1
		if current_level in [6, 3, 1]:
			player_skill.blessing_of_the_angel_current_energy += player_skill.blessing_of_the_angel_max_energy * 1.0
			player_skill.matter_creation_current_energy += player_skill.matter_creation_max_energy * 1.0
			player_skill.law_of_time_current_energy += player_skill.law_of_time_max_energy * 1.0
			player_skill.power_of_maou_current_energy += player_skill.power_of_maou_max_energy * 1.0
			inventory_data.money += 500


func game_over():
	var vignette_mat = $CinemaMode / Vignette.material as ShaderMaterial
	vignette_mat.set_shader_parameter("red_intensity", 0.0)
	var tween = get_tree().create_tween()
	tween.tween_property(vignette_mat, "shader_parameter/alpha", 1.0, 2.5)
	tween.parallel().tween_property(vignette_mat, "shader_parameter/inner_radius", 0.0, 2.5)
	tween.parallel().tween_property(vignette_mat, "shader_parameter/outer_radius", 0.0, 2.5)
	await tween.finished
	back_to_title()



func back_to_saferoom():
	is_dead_back = true
	change_scene("res://scenes/saferoom.tscn", 3.0)


func back_to_title():
	change_scene("res://scenes/title.tscn", 0.1)



func can_player_input() -> bool:
	return UI.is_ui_clear() and not is_in_story and not pause


func change_scene(target: String, time: = 0.2) -> void :
	var tree: = get_tree()
	tree.paused = true

	animation_player.play("fade", -1, 1.0 / time, false)
	await animation_player.animation_finished

	tree.change_scene_to_file(target)

	await tree.process_frame
	await tree.process_frame
	tree.paused = false
	animation_player.play("fade_out", -1, 1.0 / time, false)


func shake_screen(amplitude: float, duration: float) -> void :
	get_tree().current_scene.set_camera_shake(amplitude, duration)


func red_flash():
	var vignette_mat = $CinemaMode / Vignette.material as ShaderMaterial
	vignette_mat.set_shader_parameter("red_intensity", 1.0)
	var tween = get_tree().create_tween()
	tween.tween_property(vignette_mat, "shader_parameter/red_intensity", 0.0, 0.3).from(1.0)


func white_flash():
	animation_player.play("cum")

func force_clear_time_stop_effect() -> void :
	var mat: = $CanvasLayer / TimeStop.material as ShaderMaterial
	mat.set_shader_parameter("grayscale_amount", 0.0)
	mat.set_shader_parameter("blur_strength", 0.0)
	mat.set_shader_parameter("flash_strength", 0.0)




func save_game():
	var save_data: SaveData = SaveData.new()


	save_data.current_chapter = current_chapter
	save_data.current_level = current_level
	save_data.is_dead_back = is_dead_back
	save_data.items = inventory_data.items
	save_data.money = inventory_data.money
	save_data.health = player_stats.health
	save_data.max_health = player_stats.max_health
	save_data.quick_slot = [weapon_current_stats.quick_slot_1, weapon_current_stats.quick_slot_2, weapon_current_stats.quick_slot_3, weapon_current_stats.quick_slot_4, weapon_current_stats.quick_slot_5]
	save_data.attachment_data = weapon_current_stats.attachment_data
	save_data.weapon_data = weapon_current_stats.weapon_data
	save_data.weapon_stats = weapon_current_stats.weapon_stats
	save_data.is_Valette_saved = flag_manager.is_Valette_saved
	save_data.choose_sui = flag_manager.choose_sui
	save_data.seen_dialogues = dialogue_manager.seen_dialogues
	save_data.skill_energy = [player_skill.blessing_of_the_angel_current_energy, player_skill.matter_creation_current_energy, player_skill.law_of_time_current_energy, player_skill.power_of_maou_current_energy]


	ResourceSaver.save(save_data, "user://savedata.tres")
	UI.show_game_saved_info()


func load_game():
	var save_data: SaveData = load("user://savedata.tres") as SaveData
	is_loaded = true

	current_chapter = save_data.current_chapter
	current_level = save_data.current_level
	is_dead_back = save_data.is_dead_back
	inventory_data.items = save_data.items
	inventory_data.money = save_data.money
	player_stats.max_health = save_data.max_health
	player_stats.health = save_data.health
	weapon_current_stats.quick_slot_1 = save_data.quick_slot[0]
	weapon_current_stats.quick_slot_2 = save_data.quick_slot[1]
	weapon_current_stats.quick_slot_3 = save_data.quick_slot[2]
	weapon_current_stats.quick_slot_4 = save_data.quick_slot[3]
	weapon_current_stats.quick_slot_5 = save_data.quick_slot[4]
	weapon_current_stats.attachment_data = save_data.attachment_data
	weapon_current_stats.weapon_data = save_data.weapon_data
	weapon_current_stats.weapon_stats = save_data.weapon_stats
	flag_manager.is_Valette_saved = save_data.is_Valette_saved
	# _resume_restore_default_sword_v1
	if flag_manager.is_Valette_saved and weapon_current_stats.quick_slot_5 == "":
		weapon_current_stats.quick_slot_5 = "Sword"
		print("[RESUME_FIX] Long Sword dipulihkan karena slot melee kosong.")
	print("[RESUME_LOAD] ranged_slots=", [weapon_current_stats.quick_slot_1, weapon_current_stats.quick_slot_2, weapon_current_stats.quick_slot_3, weapon_current_stats.quick_slot_4], " melee_slot=", weapon_current_stats.quick_slot_5)
	flag_manager.choose_sui = save_data.choose_sui
	dialogue_manager.seen_dialogues = save_data.seen_dialogues
	player_skill.blessing_of_the_angel_current_energy = save_data.skill_energy[0]
	player_skill.matter_creation_current_energy = save_data.skill_energy[1]
	player_skill.law_of_time_current_energy = save_data.skill_energy[2]
	player_skill.power_of_maou_current_energy = save_data.skill_energy[3]


func _input(event: InputEvent) -> void :
	if event is InputEventKey and event.pressed and OS.is_debug_build():
		match event.keycode:
			KEY_6: TranslationServer.set_locale("en")
			KEY_7: TranslationServer.set_locale("ja")
			KEY_8: TranslationServer.set_locale("zh_CN")
			KEY_9: TranslationServer.set_locale("zh_TW")
			KEY_0: TranslationServer.set_locale("ko")
