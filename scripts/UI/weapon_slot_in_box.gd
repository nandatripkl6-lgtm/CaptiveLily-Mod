extends PanelContainer
class_name WeaponSlotBox

signal b_pressed
signal show_box_description(v)


@export_enum("Revolver", "SMG", "Rifle", "Shotgun", "Sniper", 
	"Grenade", "GrenadeLauncher", "RocketLauncher", "Melee")
var weapon_type: String = ""

@onready var equip: TextureRect = $HBoxContainer / Equip
@onready var weapon_sprite: TextureRect = $HBoxContainer / WeaponSprite
@onready var button: Button = $HBoxContainer / Button


var equiped_slot: int = 0


func _ready() -> void :

	if weapon_type == "Melee":

		equip.texture = load("res://resources/UI/icon/mouse_right_outline.png")

		button.text = "SWITCH"
	else:
		weapon_sprite.texture = load("res://weapons_system/weapon_sprites/%s.png" % weapon_type)




func refresh():
	if weapon_type == "Melee":
		button.disabled = !Game.flag_manager.is_Valette_saved
		var melee_slot: String = Game.weapon_current_stats.quick_slot_5
		match melee_slot:
			"Katana":
				weapon_sprite.texture = load("res://weapons_system/weapon_sprites/Katana.png")
				button.text = "SWITCH"
			"Sword":
				weapon_sprite.texture = load("res://weapons_system/weapon_sprites/Sword.png")
				button.text = "SWITCH"
			_: # EMPTY_MELEE_SLOT_EQUIP_FIX
				weapon_sprite.texture = load("res://weapons_system/weapon_sprites/Sword.png")
				button.text = "EQUIP"
		return
	var all_w_data: Dictionary = Game.weapon_current_stats.weapon_data
	var w_data: Dictionary = all_w_data[weapon_type]
	if w_data["is_obtained"] == 0:
		hide()
	else:
		show()
		check_is_equiped()
func check_is_equiped():
	button.text = "REMOVE"
	match weapon_type:
		Game.weapon_current_stats.quick_slot_1:
			equip.texture = load("res://resources/UI/icon/keyboard_1.png")
			equiped_slot = 1
		Game.weapon_current_stats.quick_slot_2:
			equip.texture = load("res://resources/UI/icon/keyboard_2.png")
			equiped_slot = 2
		Game.weapon_current_stats.quick_slot_3:
			equip.texture = load("res://resources/UI/icon/keyboard_3.png")
			equiped_slot = 3
		Game.weapon_current_stats.quick_slot_4:
			equip.texture = load("res://resources/UI/icon/keyboard_4.png")
			equiped_slot = 4
		_:
			equip.texture = null
			button.text = "EQUIP"
			button.disabled = !Game.weapon_current_stats.has_empty_quick_slot()
			equiped_slot = 0



func _on_button_pressed() -> void :
	if weapon_type == "Melee":
		if not Game.flag_manager.is_Valette_saved:
			return
		match Game.weapon_current_stats.quick_slot_5:
			"Katana":
				Game.weapon_current_stats.quick_slot_5 = "Sword"
			"Sword":
				Game.weapon_current_stats.quick_slot_5 = "Katana"
			_:
				Game.weapon_current_stats.quick_slot_5 = "Sword"
		SoundManager.play_sfx("EquipWeapon")
	else:
		if equiped_slot == 0:
			Game.weapon_current_stats.equip_to_first_empty_slot(weapon_type)
			SoundManager.play_sfx("EquipWeapon")
		else:
			Game.weapon_current_stats.unequip_slot(equiped_slot)
			SoundManager.play_sfx("UnequipWeapon")

	b_pressed.emit()
	show_box_description.emit(weapon_type)
func _gui_input(event: InputEvent) -> void :
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			button.grab_focus()




func _on_mouse_entered() -> void :
	if not button.has_focus():
		self_modulate = Color(0.5, 0.5, 0.5, 1)


func _on_mouse_exited() -> void :
	if not button.has_focus():
		self_modulate = Color(0.25, 0.25, 0.25, 1)


func _on_button_focus_entered() -> void :
	self_modulate = Color(1, 1, 1, 1)
	SoundManager.play_sfx("CursorMoveA")
	show_box_description.emit(weapon_type)


func _on_button_focus_exited() -> void :
	self_modulate = Color(0.25, 0.25, 0.25, 1)
