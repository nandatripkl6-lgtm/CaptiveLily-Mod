extends VBoxContainer
class_name AttachmentSlot

signal change_info(v)


@export_enum("attachment_magzine", "attachment_firerate", "attachment_recoil", "attachment_bullet", "attachment_critical")
var attachment_type: String


@onready var button: Button = $PanelContainer / ChooseAttachment
@onready var attachment_sprite: TextureRect = $PanelContainer / AttachmentSprite

@onready var choices: Control = $Choices
@onready var label: Label = $Label


var current_equiped_attachment: String = ""
var weapon_type: String


func _ready() -> void :
	match attachment_type:
		"attachment_magzine":
			label.text = "AT_MAGAZINE"
		"attachment_firerate":
			label.text = "AT_ACTION"
		"attachment_recoil":
			label.text = "AT_GRIP"
		"attachment_bullet":
			label.text = "AT_AMMO"
		"attachment_critical":
			label.text = "AT_CRITICAL"




func refresh(w_tpye: String) -> void :
	if w_tpye == "Melee":
		hide()
		return

	weapon_type = w_tpye


	if not Game.weapon_current_stats.weapon_data.has(weapon_type):
		hide()
		return
	var w_data: Dictionary = Game.weapon_current_stats.weapon_data[weapon_type]
	if not w_data.has(attachment_type):
		hide()
		return

	show()

	current_equiped_attachment = w_data[attachment_type] if w_data.has(attachment_type) else ""


	if current_equiped_attachment == "":
		attachment_sprite.texture = null
	else:
		attachment_sprite.texture = load("res://weapons_system/attachment_sprite/%s.png" % current_equiped_attachment)


	choices.hide()

	var cs: Array = $Choices / ChoiceContainer.get_children()
	if not cs.is_empty():
		for c in cs:
			c.queue_free()

	var attachment_data: Dictionary = Game.weapon_current_stats.attachment_data

	match attachment_type:
		"attachment_magzine":
			match weapon_type:
				"Revolver":
					if attachment_data["speed_loader"][0] != 0:
						add_choice("speed_loader")
				"SMG":
					if attachment_data["extended_mag"][0] != 0:
						add_choice("extended_mag")
				"Rifle":
					if attachment_data["quick_mag"][0] != 0:
						add_choice("quick_mag")
				"Shotgun":
					if attachment_data["extended_tube"][0] != 0:
						add_choice("extended_tube")
				"Sniper":
					if attachment_data["extended_sniper_mag"][0] != 0:
						add_choice("extended_sniper_mag")
		"attachment_firerate":
			match weapon_type:
				"Revolver":
					if attachment_data["rapid_trigger"][0] != 0:
						add_choice("rapid_trigger")
				"SMG":
					if attachment_data["auto_burst_unit"][0] != 0:
						add_choice("auto_burst_unit")
				"Rifle":
					if attachment_data["auto_burst_unit"][0] != 0:
						add_choice("auto_burst_unit")
				"Shotgun":
					if attachment_data["pump_accelerator"][0] != 0:
						add_choice("pump_accelerator")
		"attachment_recoil":
			match weapon_type:
				"SMG":
					if attachment_data["vertical_grip"][0] != 0:
						add_choice("vertical_grip")
				"Rifle":
					if attachment_data["vertical_grip"][0] != 0:
						add_choice("vertical_grip")
		"attachment_bullet":
			match weapon_type:
				"Revolver":
					if attachment_data["heavy_round"][0] != 0:
						add_choice("heavy_round")
					if attachment_data["penetrator_round"][0] != 0:
						add_choice("penetrator_round")


				"SMG":
					if attachment_data["penetrator_round"][0] != 0:
						add_choice("penetrator_round")
				"Rifle":
					if attachment_data["heavy_round"][0] != 0:
						add_choice("heavy_round")
					if attachment_data["penetrator_round"][0] != 0:
						add_choice("penetrator_round")
				"Shotgun":
					if attachment_data["dense_pellet_load"][0] != 0:
						add_choice("dense_pellet_load")
					if attachment_data["split_shot_module"][0] != 0:
						add_choice("split_shot_module")
				"Sniper":
					if attachment_data["AP_core_round"][0] != 0:
						add_choice("AP_core_round")
				"Grenade":
					if attachment_data["cluster_core"][0] != 0:
						add_choice("cluster_core")
				"GrenadeLauncher":
					if attachment_data["high_impact_filler"][0] != 0:
						add_choice("high_impact_filler")
				"RocketLauncher":
					if attachment_data["high_impact_filler"][0] != 0:
						add_choice("high_impact_filler")
		"attachment_critical":
			if weapon_type in ["Revolver", "SMG", "Rifle", "Shotgun", "Sniper"]:
				if attachment_data["precision_optics"][0] != 0:
					add_choice("precision_optics")

			elif weapon_type in ["Grenade", "GrenadeLauncher", "RocketLauncher"]:
				if attachment_data["shard_core_enhancer"][0] != 0:
					add_choice("shard_core_enhancer")

	add_choice("remove_attachment")


func add_choice(attachment: String) -> void :
	var choice = load("res://UI/attachment_choices.tscn")
	var choice_inst = choice.instantiate()
	choice_inst.attachment = attachment
	choice_inst.attachment_changed.connect(attachment_changed)
	$Choices / ChoiceContainer.add_child(choice_inst)



func attachment_changed(attachment: String):


	var a_owner: String = Game.weapon_current_stats.find_attachment_owner(attachment)

	if a_owner == "" or a_owner == weapon_type:
		attachment_equiped(attachment, "")
	else:
		var panel = load("res://UI/change_attachment_panel.tscn").instantiate()
		panel.weapon_name = a_owner
		panel.attachment = attachment
		panel.attachment_slot = self
		find_parent("WeaponBox").add_child(panel)


func attachment_equiped(attachment: String, previous_weapon: String):

	choices.hide()
	$PanelContainer / ChooseAttachment.grab_focus()

	if previous_weapon != "":
		var previous_w_data: Dictionary = Game.weapon_current_stats.weapon_data[previous_weapon]
		previous_w_data[attachment_type] = ""

	var w_data: Dictionary = Game.weapon_current_stats.weapon_data[weapon_type]
	w_data[attachment_type] = "" if attachment == "remove_attachment" else attachment
	Game.weapon_current_stats.update_stats()
	SoundManager.play_sfx("EquipAttach")
	refresh(weapon_type)
	change_info.emit(weapon_type)



func _on_choose_attachment_pressed() -> void :
	choices.show()


func _input(event: InputEvent) -> void :
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT and not $Choices / ChoiceContainer.get_global_rect().has_point(event.global_position):
			choices.hide()
		if event.button_index == MOUSE_BUTTON_RIGHT:
			choices.hide()



func _on_choices_visibility_changed() -> void :
	if visible:
		var attachment_slots: Array = get_tree().get_nodes_in_group("attachment_slot")
		for slot: AttachmentSlot in attachment_slots:
			if slot != self:
				slot.choices.hide()
