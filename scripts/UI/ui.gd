extends CanvasLayer
class_name UIControler
var show_fps: bool = false

@onready var weapon_indicator: Control = $WeaponIndicator
@onready var player_indicator: Control = $PlayerIndicator
@onready var shop: Control = $Shop
@onready var test_info: Label = $TestInfo
@onready var weapon_box: Control = %WeaponBox
@onready var boss_hp_bar: Control = $BossHPBar
@onready var pause_menu: Control = $PauseMenu

@export var h_scene_controller: Node2D

const RECOLLECTION_PANEL = preload("res://UI/recollection_panel.tscn")
var recollection_panel: Control = null
const CG_GALLERY_PANEL = preload("res://UI/cg_panel.tscn")
var cg_gallery_panel: Control = null
var _fps_label: Label = null

@export var cg_viewer: TextureRect


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	Game.UI = self
	if Game != null and Game.has_meta("cheat_show_fps"):
		show_fps = bool(Game.get_meta("cheat_show_fps"))
	_create_mod_menu()



var _fps_accum: float = 0.0


func _process(delta: float) -> void:
	if show_fps:
		if not is_instance_valid(_fps_label) or _fps_label.get_parent() != self:
			_fps_label = null
			_ensure_fps_label()

		if is_instance_valid(_fps_label):
			if not _fps_label.visible:
				_fps_label.show()
			_fps_accum += delta
			if _fps_accum >= 0.25:
				_fps_accum = 0.0
				_fps_label.text = "FPS: %d" % Engine.get_frames_per_second()
	else:
		if is_instance_valid(_fps_label) and _fps_label.visible:
			_fps_label.hide()
		_fps_accum = 0.0

func is_ui_clear() -> bool:
	return !shop.visible and !weapon_box.visible and !pause_menu.visible and !recollection_panel and !cg_gallery_panel


func _unhandled_input(event: InputEvent) -> void :
	if event.is_action_pressed("escape"):
		if Game.can_player_input() and not Game.player_skill.is_law_of_time_on:
			pause_menu.visible = true
			return
		if shop.visible:
			shop.visible = false
		if weapon_box.visible:
			weapon_box.visible = false
		if pause_menu.visible:
			pause_menu.visible = false
		if recollection_panel:
			recollection_panel.close()
		if cg_gallery_panel:
			cg_gallery_panel.close()


func show_recollection_panel(character_id: String) -> void :
	if recollection_panel:
		return
	recollection_panel = RECOLLECTION_PANEL.instantiate()
	recollection_panel.character_id = character_id
	recollection_panel.tree_exited.connect( func(): recollection_panel = null)
	add_child(recollection_panel)


func show_cg_gallery_panel() -> void :
	if cg_gallery_panel:
		return
	cg_gallery_panel = CG_GALLERY_PANEL.instantiate()
	cg_gallery_panel.tree_exited.connect( func(): cg_gallery_panel = null)
	add_child(cg_gallery_panel)


func show_goto_battle_panel():
	if has_node("GotoBattlePanel"):
		return
	var panel = load("res://UI/goto_battle_panel.tscn").instantiate()
	add_child(panel)


func show_game_saved_info():
	$SavedInfo.show()
	$SavedInfo.modulate.a = 1.0
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property($SavedInfo, "modulate:a", 1.0, 3.0)
	tween.tween_property($SavedInfo, "modulate:a", 0.0, 1.0)
	tween.tween_callback($SavedInfo.hide)


func show_cg(texture: Texture2D) -> void :
	if cg_viewer == null:
		return

	cg_viewer.texture = texture
	cg_viewer.show()


func hide_cg() -> void :
	if cg_viewer == null:
		return

	cg_viewer.texture = null
	cg_viewer.hide()

func _is_en_locale() -> bool:
	return str(TranslationServer.get_locale()).to_lower().begins_with("en")

func _mod_tr(id_txt: String, en_txt: String) -> String:
	return en_txt if _is_en_locale() else id_txt

var _mod_heading_label: Label = null
var _mod_dmg_title_label: Label = null
var _mod_toggle_refs: Dictionary = {}

func _refresh_mod_menu_texts() -> void:
	if _mod_heading_label != null and is_instance_valid(_mod_heading_label):
		_mod_heading_label.text = _mod_tr("MENU MOD", "MOD MENU")
	if _mod_dmg_title_label != null and is_instance_valid(_mod_dmg_title_label):
		_mod_dmg_title_label.text = _mod_tr("Damage", "Damage")
	for cheat_id in _mod_toggle_refs.keys():
		var t_btn := _mod_toggle_refs[cheat_id] as CheckButton
		if t_btn != null and is_instance_valid(t_btn):
			match str(cheat_id):
				"money":
					t_btn.text = _mod_tr("Uang Tak Terbatas", "Unlimited Money")
				"aim":
					t_btn.text = _mod_tr("Bidik Otomatis", "Auto Aim")
				"dodge":
					t_btn.text = _mod_tr("Hindar Otomatis", "Auto Dodge")
				"fire":
					t_btn.text = _mod_tr("Tembak Otomatis", "Auto Fire")
				"no_cooldown":
					t_btn.text = _mod_tr("Skill Tanpa Cooldown", "No Skill Cooldown")
				"fps":
					t_btn.text = _mod_tr("Tampilkan FPS", "Show FPS")
func _ensure_fps_label() -> void:
	if is_instance_valid(_fps_label) and _fps_label.get_parent() != self:
		_fps_label = null

	if not is_instance_valid(_fps_label):
		_fps_label = Label.new()
		_fps_label.name = "ModFpsLabel"
		_fps_label.anchor_left = 1.0
		_fps_label.anchor_right = 1.0
		_fps_label.offset_left = -210
		_fps_label.offset_right = -102
		_fps_label.offset_top = 28
		_fps_label.offset_bottom = 60
		_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_fps_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_fps_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fps_label.z_index = 105
		_fps_label.add_theme_font_size_override("font_size", 18)
		_fps_label.add_theme_color_override("font_color", Color(0.45, 1.0, 0.45, 1.0))
		_fps_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
		_fps_label.add_theme_constant_override("outline_size", 4)
		add_child(_fps_label)

	_fps_label.visible = show_fps
	_fps_label.text = "FPS: %d" % Engine.get_frames_per_second()

func _create_mod_menu() -> void:
	_ensure_fps_label()
	_mod_toggle_refs.clear()
	var button := Button.new()
	button.name = "ModMenuButton"
	button.text = "MOD"
	button.custom_minimum_size = Vector2(72, 36)
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.offset_left = -92
	button.offset_right = -16
	button.offset_top = 24
	button.offset_bottom = 64
	button.z_index = 100
	add_child(button)

	var panel := PanelContainer.new()
	panel.name = "ModMenuPanel"
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -280
	panel.offset_right = -16
	panel.offset_top = 72
	panel.offset_bottom = 400
	panel.z_index = 100
	panel.visible = false
	add_child(panel)
	var layout := VBoxContainer.new()
	panel.add_child(layout)
	var heading := Label.new()
	heading.text = _mod_tr("MENU MOD", "MOD MENU")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(heading)
	_mod_heading_label = heading
	_add_mod_toggle(layout, _mod_tr("Uang Tak Terbatas", "Unlimited Money"), "money", Game.inventory_data.unlimited_money_enabled)
	_add_mod_toggle(layout, _mod_tr("Bidik Otomatis", "Auto Aim"), "aim", Game.cheat_auto_aim)
	_add_mod_toggle(layout, _mod_tr("Hindar Otomatis", "Auto Dodge"), "dodge", Game.cheat_auto_dodge)
	_add_mod_toggle(layout, _mod_tr("Tembak Otomatis", "Auto Fire"), "fire", Game.cheat_auto_fire)
	_add_mod_toggle(layout, _mod_tr("Skill Tanpa Cooldown", "No Skill Cooldown"), "no_cooldown", Game.cheat_no_cooldown)
	_add_mod_toggle(layout, _mod_tr("Tampilkan FPS", "Show FPS"), "fps", show_fps)
	_add_mod_toggle(layout, _mod_tr("Amunisi Tak Terbatas", "Unlimited Ammo"), "unlimited_ammo", Game.cheat_unlimited_ammo)
	_add_mod_toggle(layout, _mod_tr("Mode Dewa", "God Mode"), "god_mode", Game.cheat_god_mode)
	_add_mod_damage_multiplier_row(layout)
	_refresh_mod_menu_texts()
	button.pressed.connect(_toggle_mod_menu.bind(panel))

func _toggle_mod_menu(panel: PanelContainer) -> void :
	panel.visible = not panel.visible
	if panel.visible:
		_refresh_mod_menu_texts()

func _add_mod_toggle(parent: VBoxContainer, label_text: String, cheat_id: String, initial_state: bool) -> void :
	var toggle := CheckButton.new()
	toggle.text = label_text
	toggle.button_pressed = initial_state
	toggle.custom_minimum_size = Vector2(0, 44)
	toggle.toggled.connect(_on_mod_cheat_toggled.bind(cheat_id))
	parent.add_child(toggle)
	_mod_toggle_refs[cheat_id] = toggle

func _on_mod_cheat_toggled(enabled: bool, cheat_id: String) -> void :
	match cheat_id:
		"unlimited_ammo":
			Game.cheat_unlimited_ammo = enabled
			if enabled:
				Game.refresh_cheat_unlimited_ammo()
		"god_mode":
			Game.cheat_god_mode = enabled
			if enabled and Game.player_stats != null:
				Game.player_stats.full_heal()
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
			show_fps = enabled
			_fps_accum = 0.0
			if Game != null:
				Game.set_meta("cheat_show_fps", enabled)
			_ensure_fps_label()

var _mod_dmg_value_label: Label = null


func _add_mod_damage_multiplier_row(parent: VBoxContainer) -> void :
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)

	var lbl_title := Label.new()
	lbl_title.text = _mod_tr("Damage", "Damage")
	_mod_dmg_title_label = lbl_title
	row.add_child(lbl_title)

	var btn_minus := Button.new()
	btn_minus.text = "-"
	btn_minus.custom_minimum_size = Vector2(36, 36)
	btn_minus.pressed.connect(_on_mod_dmg_minus)
	row.add_child(btn_minus)

	_mod_dmg_value_label = Label.new()
	_mod_dmg_value_label.text = "x%.1f" % float(Game.cheat_damage_multiplier)
	row.add_child(_mod_dmg_value_label)

	var btn_plus := Button.new()
	btn_plus.text = "+"
	btn_plus.custom_minimum_size = Vector2(36, 36)
	btn_plus.pressed.connect(_on_mod_dmg_plus)
	row.add_child(btn_plus)

	parent.add_child(row)


func _refresh_mod_dmg_label() -> void :
	if _mod_dmg_value_label != null and is_instance_valid(_mod_dmg_value_label):
		_mod_dmg_value_label.text = "x%.1f" % float(Game.cheat_damage_multiplier)


func _on_mod_dmg_minus() -> void :
	Game.step_cheat_damage_multiplier(-0.5)
	_refresh_mod_dmg_label()


func _on_mod_dmg_plus() -> void :
	Game.step_cheat_damage_multiplier(1.0)
	_refresh_mod_dmg_label()
