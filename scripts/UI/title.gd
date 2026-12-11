extends Control

@onready var menu: VBoxContainer = %Menu

@onready var start: Button = %Start
@onready var setting: Button = %Setting
@onready var safe_house: Button = %SafeHouse
@onready var endless_mode: Button = %EndlessMode

@onready var sfxslider: HSlider = %SFX
@onready var bgmslider: HSlider = %BGM
@onready var voiceslider: HSlider = %Voice
@onready var resolution_button: OptionButton = %Resolution
@onready var language_button: OptionButton = %LanguageButton
@onready var setting_panel: VBoxContainer = $PanelContainer / SettingPanel
@onready var logo_texture: TextureRect = $TitleLogo / LogoTexture

const LOGO_EN = preload("res://resources/titleBG/logo_en.png")
const LOGO_JA = preload("res://resources/titleBG/logo_ja.png")

@export var title_bgm: AudioStream

var resolutions = {}
var _mod_button: Button = null
var _mod_panel: VBoxContainer = null
var _mod_damage_value_label: Label = null


func _ready() -> void :




	Game.reset_game()
	_reset_title_mod_defaults()
	Game.cursor.change_cursor(-1)

	refresh()

	var preference = Config.load_preference()

	start.grab_focus()
	for button: Button in menu.get_children():
		button.mouse_entered.connect(button.grab_focus)



	match preference.get("Language"):

		-1:
			TranslationServer.set_locale(OS.get_locale())
			match OS.get_locale():
				"ja":
					logo_texture.texture = LOGO_JA
					language_button.select(1)
				"zh_CN":
					logo_texture.texture = LOGO_JA
					language_button.select(2)
				"zh_TW":
					logo_texture.texture = LOGO_JA
					language_button.select(3)
				"ko":
					logo_texture.texture = LOGO_JA
					language_button.select(4)
				_:
					logo_texture.texture = LOGO_EN
					language_button.select(0)
		0:
			TranslationServer.set_locale("en")
			logo_texture.texture = LOGO_EN
			language_button.select(0)
		1:
			TranslationServer.set_locale("ja")
			logo_texture.texture = LOGO_JA
			language_button.select(1)
		2:
			TranslationServer.set_locale("zh_CN")
			logo_texture.texture = LOGO_JA
			language_button.select(2)
		3:
			TranslationServer.set_locale("zh_TW")
			logo_texture.texture = LOGO_JA
			language_button.select(3)
		4:
			TranslationServer.set_locale("ko")
			logo_texture.texture = LOGO_JA
			language_button.select(4)
		5:
			TranslationServer.set_locale("id")
			logo_texture.texture = LOGO_EN
			language_button.select(5)





	var displaysize: Vector2i = DisplayServer.screen_get_size()

	resolutions["FULLSCREEN"] = true
	if displaysize.x >= 3840 and displaysize.y >= 2160:
		resolutions["3840*2160"] = Vector2i(3840, 2160)
	if displaysize.x >= 2560 and displaysize.y >= 1440:
		resolutions["2560*1440"] = Vector2i(2560, 1440)
	if displaysize.x >= 1920 and displaysize.y >= 1080:
		resolutions["1920*1080"] = Vector2i(1920, 1080)
	if displaysize.x >= 1366 and displaysize.y >= 768:
		resolutions["1366*768"] = Vector2i(1366, 768)
	resolutions["1280*720"] = Vector2i(1280, 720)

	for r in resolutions:
		resolution_button.add_item(r)

	var reso = preference.get("Resolution", "FullScreen")
	if reso == "FullScreen":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		resolution_button.selected = 0
	else:
		var setsize: Vector2i = resolutions[reso]
		if displaysize.x < setsize.x or displaysize.y < setsize.y:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			resolution_button.selected = 0
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			get_window().set_size(resolutions[reso])
			center_window()
			resolution_button.selected = resolutions.values().find(get_window().size)




	sfxslider.value = preference.get("SFX", 1)
	bgmslider.value = preference.get("BGM", 1)
	voiceslider.value = preference.get("Voice", 1)

	SoundManager.set_volume(1, sfxslider.value)
	SoundManager.set_volume(2, bgmslider.value)
	SoundManager.set_volume(3, voiceslider.value)

	SoundManager.setup_ui_sounds(self)
	SoundManager.play_bgm(title_bgm)




func _ensure_endless_translation() -> void:
	var tr_map := {
		"en": "Endless Mode",
		"ja": "????????",
		"ko": "?? ??",
		"zh_CN": "????",
		"zh_TW": "????",
		"id": "Mode Tanpa Batas",
	}
	for loc in tr_map.keys():
		var tr := Translation.new()
		tr.locale = loc
		tr.add_message("ENDLESS_MODE", tr_map[loc])
		TranslationServer.add_translation(tr)
	if is_instance_valid(endless_mode):
		endless_mode.text = "ENDLESS_MODE"
		endless_mode.notification(NOTIFICATION_TRANSLATION_CHANGED)


func refresh():
	var save_info = Config.load_save_info()
	var is_cleared: bool = save_info.get("IsGameCleared")
	safe_house.disabled = !is_cleared
	if is_instance_valid(endless_mode):
		endless_mode.disabled = false
		endless_mode.visible = true

	if FileAccess.file_exists("user://savedata.tres"):
		start.text = "CONTINUE_GAME"
		%ClearGameProgress.disabled = false
	else:
		start.text = "NEW_GAME"
		%ClearGameProgress.disabled = true
	if FileAccess.file_exists("user://savedata.tres"):
		var save_data: SaveData = load("user://savedata.tres") as SaveData
		if save_data.current_chapter in [1, 2]:
			$"../Sprite2D".play("7th")
		else:
			$"../Sprite2D".play("3rd")
	else:
		$"../Sprite2D".play("7th")

func _on_start_pressed() -> void :


	if FileAccess.file_exists("user://savedata.tres"):
		Game.load_game()
		if Game.current_level == 9:
			Game.is_loaded = false
			Game.change_scene("res://scenes/level_9.tscn")
		else:
			Game.change_scene("res://scenes/saferoom.tscn")

	else:
		Game.current_chapter = 1
		Game.change_scene("res://scenes/level_9.tscn")


func _on_safe_room_pressed() -> void :
	Game.in_gallary_mode = true
	Game.change_scene("res://scenes/saferoom.tscn")

func _on_endless_mode_pressed() -> void :
	var save_info: Dictionary = Config.load_save_info()
	Game.start_endless_mode()


func _on_setting_pressed() -> void :
	menu.hide()
	setting_panel.show()


func _on_exit_pressed() -> void :
	get_tree().quit()


func _on_language_button_item_selected(index: int) -> void :
	match index:

		0:
			TranslationServer.set_locale("en")
			logo_texture.texture = LOGO_EN
			Config.ini_set_preference("Language", 0)

		1:
			TranslationServer.set_locale("ja")
			logo_texture.texture = LOGO_JA
			Config.ini_set_preference("Language", 1)
		2:
			TranslationServer.set_locale("zh_CN")
			logo_texture.texture = LOGO_JA
			Config.ini_set_preference("Language", 2)
		3:
			TranslationServer.set_locale("zh_TW")
			logo_texture.texture = LOGO_JA
			Config.ini_set_preference("Language", 3)
		4:
			TranslationServer.set_locale("ko")
			logo_texture.texture = LOGO_JA
			Config.ini_set_preference("Language", 4)
		5:
			TranslationServer.set_locale("id")
			logo_texture.texture = LOGO_EN
			Config.ini_set_preference("Language", 5)





func center_window():
	var screen_center = DisplayServer.screen_get_position() + DisplayServer.screen_get_size() / 2
	var window_size = get_window().get_size_with_decorations()
	get_window().set_position(screen_center - window_size / 2)


func _unhandled_input(event: InputEvent) -> void :
	if Input.is_action_just_pressed("escape"):
		close_setting()




func close_setting() -> void :
	if is_instance_valid(_mod_panel) and _mod_panel.visible:
		_close_title_mod_menu()
		return
	if setting_panel.visible:
		setting_panel.hide()
		menu.show()
		setting.grab_focus()
		SoundManager.play_sfx("UIFocus")





func _on_sfx_value_changed(value: float) -> void :
	SoundManager.set_volume(1, value)



func _on_bgm_value_changed(value: float) -> void :
	SoundManager.set_volume(2, value)



func _on_voice_value_changed(value: float) -> void :
	SoundManager.set_volume(3, value)



func _on_resolution_item_selected(index: int) -> void :

	if index == 0:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		Config.ini_set_preference("Resolution", "FullScreen")
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		var array = resolutions.values()
		get_window().set_size(array[index])
		center_window()
		var array_keys = resolutions.keys()
		Config.ini_set_preference("Resolution", array_keys[index])


func _on_button_pressed() -> void :
	close_setting()


func _on_clear_game_progress_pressed() -> void :
	var panel = load("res://UI/clear_game_progress_panel.tscn").instantiate()
	add_child(panel)





func _on_sfx_drag_ended(value_changed: bool) -> void :
	Config.ini_set_preference("SFX", sfxslider.value)


func _on_bgm_drag_ended(value_changed: bool) -> void :
	Config.ini_set_preference("BGM", bgmslider.value)


func _on_voice_drag_ended(value_changed: bool) -> void :
	Config.ini_set_preference("Voice", voiceslider.value)

func _reset_title_mod_defaults() -> void:
	Game.inventory_data.unlimited_money_enabled = false

	Game.cheat_unlimited_ammo = false
	Game.cheat_god_mode = false
	Game.cheat_auto_aim = false
	Game.cheat_auto_dodge = false
	Game.cheat_auto_fire = false
	Game.cheat_no_cooldown = false

	Game.cheat_damage_multiplier = 1.0
	Game.player_skill.no_cooldown_enabled = false

	Game.set_meta("cheat_show_fps", false)

	if is_instance_valid(Game.player):
		Game.player.auto_aim_enabled = false
		Game.player.auto_dodge_enabled = false
		Game.player.auto_fire_enabled = false


func _title_mod_label(indonesian: String, english: String) -> String:
	return indonesian if TranslationServer.get_locale().begins_with("id") else english


func _create_title_mod_menu() -> void:
	_mod_button = Button.new()
	_mod_button.name = "ModButton"
	_mod_button.text = "MOD"
	_mod_button.custom_minimum_size = Vector2(72, 36)
	_mod_button.anchor_left = 1.0
	_mod_button.anchor_right = 1.0
	_mod_button.offset_left = -92
	_mod_button.offset_right = -16
	_mod_button.offset_top = 24
	_mod_button.offset_bottom = 64
	_mod_button.z_index = 100
	add_child(_mod_button)
	_mod_button.mouse_entered.connect(_mod_button.grab_focus)
	_mod_button.pressed.connect(_open_title_mod_menu)

	_mod_panel = VBoxContainer.new()
	_mod_panel.name = "ModPanel"
	_mod_panel.visible = false
	_mod_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mod_panel.add_theme_constant_override("separation", 6)
	$PanelContainer.add_child(_mod_panel)

	var heading := Label.new()
	heading.text = _title_mod_label("MENU MOD", "MOD MENU")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mod_panel.add_child(heading)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_mod_panel.add_child(scroll)

	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(layout)

	_title_add_mod_toggle(
		layout,
		_title_mod_label("Uang Tak Terbatas", "Unlimited Money"),
		"money",
		Game.inventory_data.unlimited_money_enabled
	)

	_title_add_mod_toggle(
		layout,
		_title_mod_label("Bidik Otomatis", "Auto Aim"),
		"aim",
		Game.cheat_auto_aim
	)

	_title_add_mod_toggle(
		layout,
		_title_mod_label("Hindar Otomatis", "Auto Dodge"),
		"dodge",
		Game.cheat_auto_dodge
	)

	_title_add_mod_toggle(
		layout,
		_title_mod_label("Tembak Otomatis", "Auto Fire"),
		"fire",
		Game.cheat_auto_fire
	)

	_title_add_mod_toggle(
		layout,
		_title_mod_label("Skill Tanpa Cooldown", "No Skill Cooldown"),
		"no_cooldown",
		Game.cheat_no_cooldown
	)

	_title_add_mod_toggle(
		layout,
		_title_mod_label("Tampilkan FPS", "Show FPS"),
		"fps",
		Game.has_meta("cheat_show_fps") and bool(Game.get_meta("cheat_show_fps"))
	)

	_title_add_mod_toggle(
		layout,
		_title_mod_label("Amunisi Tak Terbatas", "Unlimited Ammo"),
		"unlimited_ammo",
		Game.cheat_unlimited_ammo
	)

	_title_add_mod_toggle(
		layout,
		_title_mod_label("Mode Dewa", "God Mode"),
		"god_mode",
		Game.cheat_god_mode
	)

	_add_title_mod_damage_row(layout)

	var back := Button.new()
	back.text = _title_mod_label("KEMBALI", "BACK")
	back.pressed.connect(_close_title_mod_menu)
	_mod_panel.add_child(back)


func _title_add_mod_toggle(parent: VBoxContainer, label_text: String, cheat_id: String, initial_state: bool) -> void:
	var toggle := CheckButton.new()
	toggle.text = label_text
	toggle.button_pressed = initial_state
	toggle.custom_minimum_size = Vector2(0, 42)
	parent.add_child(toggle)
	toggle.toggled.connect(_on_title_mod_toggled.bind(cheat_id))


func _open_title_mod_menu() -> void:
	menu.hide()
	setting_panel.hide()
	_mod_panel.show()


func _close_title_mod_menu() -> void:
	_mod_panel.hide()
	menu.show()
	_mod_button.grab_focus()


func _on_title_mod_toggled(enabled: bool, cheat_id: String) -> void:
	match cheat_id:
		"money":
			Game.inventory_data.unlimited_money_enabled = enabled

		"aim":
			Game.cheat_auto_aim = enabled
			if is_instance_valid(Game.player):
				Game.player.auto_aim_enabled = enabled

		"dodge":
			Game.cheat_auto_dodge = enabled
			if is_instance_valid(Game.player):
				Game.player.auto_dodge_enabled = enabled

		"fire":
			Game.cheat_auto_fire = enabled
			if is_instance_valid(Game.player):
				Game.player.auto_fire_enabled = enabled

		"no_cooldown":
			Game.cheat_no_cooldown = enabled
			Game.player_skill.no_cooldown_enabled = enabled

		"fps":
			Game.set_meta("cheat_show_fps", enabled)

		"unlimited_ammo":
			Game.cheat_unlimited_ammo = enabled
			if enabled:
				Game.refresh_cheat_unlimited_ammo()

		"god_mode":
			Game.cheat_god_mode = enabled
			if enabled and Game.player_stats != null:
				Game.player_stats.full_heal()


func _add_title_mod_damage_row(parent: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER

	var title := Label.new()
	title.text = "Damage"
	row.add_child(title)

	var minus := Button.new()
	minus.text = "-"
	minus.pressed.connect(_on_title_mod_damage_step.bind(-0.5))
	row.add_child(minus)

	_mod_damage_value_label = Label.new()
	_refresh_title_mod_damage_label()
	row.add_child(_mod_damage_value_label)

	var plus := Button.new()
	plus.text = "+"
	plus.pressed.connect(_on_title_mod_damage_step.bind(1.0))
	row.add_child(plus)

	parent.add_child(row)


func _on_title_mod_damage_step(step: float) -> void:
	Game.step_cheat_damage_multiplier(step)
	_refresh_title_mod_damage_label()


func _refresh_title_mod_damage_label() -> void:
	if is_instance_valid(_mod_damage_value_label):
		_mod_damage_value_label.text = "x%.1f" % float(Game.cheat_damage_multiplier)
