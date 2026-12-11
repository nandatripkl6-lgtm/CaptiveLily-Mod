extends PanelContainer


signal b_pressed
signal show_description(str)


@export_enum("SMG", "Rifle", "Shotgun", "Sniper", 
	"Grenade", "GrenadeLauncher", "RocketLauncher")
var weapon_type: String = ""


@onready var weapon_sprite: TextureRect = %WeaponSprite

@onready var button: Button = $HBoxContainer / VBoxContainer / Button

@onready var ammo_label: Label = $HBoxContainer / AmmoLabel

@onready var price_label: RichTextLabel = $HBoxContainer / VBoxContainer / PriceLabel



const weapon_price = {
	"SMG": 300, 
	"Rifle": 1000, 
	"Shotgun": 1500, 
	"Grenade": 2000, 
	"Sniper": 2500, 
	"GrenadeLauncher": 3000, 
	"RocketLauncher": 3500
}

const ammo_price = {
	"SMG": 30, 
	"Rifle": 30, 
	"Shotgun": 30, 
	"Grenade": 20, 
	"Sniper": 50, 
	"GrenadeLauncher": 120, 
	"RocketLauncher": 50
}

var maximum_ammo = Game.weapon_current_stats.maximum_ammo

const ammo_refill_amount = {
	"SMG": 30, 
	"Rifle": 30, 
	"Shotgun": 10, 
	"Grenade": 1, 
	"Sniper": 10, 
	"GrenadeLauncher": 6, 
	"RocketLauncher": 1
}


func _ready() -> void :

	weapon_sprite.texture = load("res://weapons_system/weapon_sprites/%s.png" % weapon_type)



func refresh() -> void :
	var all_w_data: Dictionary = Game.weapon_current_stats.weapon_data
	var w_data: Dictionary = all_w_data[weapon_type]
	var is_obtained: bool = w_data["is_obtained"]
	var current_ammo = w_data["ammo"] + w_data["remain_ammo"] if weapon_type != "Grenade" else w_data["ammo"]


	weapon_sprite.self_modulate = Color(1, 1, 1, 1) if is_obtained else Color(0, 0, 0, 1)

	ammo_label.text = ""


	var price: int

	if is_obtained:
		ammo_label.text = str(current_ammo) + "(Max)" if current_ammo >= maximum_ammo[weapon_type] else str(current_ammo)
		price = ammo_price[weapon_type]
		price_label.text += " [color=gray](+%d)[/color]" % ammo_refill_amount[weapon_type]
		button.text = "REFILL_AMMO"
	else:
		if Game.current_chapter == 3:
			hide()
		price = weapon_price[weapon_type]
		button.text = "BUY"

	if price > Game.inventory_data.money:
		price_label.text = "[img=20]res://resources/UI/ice.png[/img][color=red]%d[/color]" % price
		button.disabled = true
	else:
		price_label.text = "[img=20]res://resources/UI/ice.png[/img][color=green]%d[/color]" % price
		button.disabled = false



func _on_button_pressed() -> void :

	var all_w_data: Dictionary = Game.weapon_current_stats.weapon_data
	var w_data: Dictionary = all_w_data[weapon_type]
	var is_obtained: bool = w_data["is_obtained"]
	var current_ammo = w_data["ammo"] + w_data["remain_ammo"] if weapon_type != "Grenade" else w_data["ammo"]

	if is_obtained:

		var difference = maximum_ammo[weapon_type] - current_ammo


		if difference <= 0:
			b_pressed.emit()

			return

		var refill_amount: int = ammo_refill_amount[weapon_type]
		if difference < refill_amount:
			refill_amount = difference

		if weapon_type != "Grenade":
			w_data["remain_ammo"] += refill_amount
		else:
			w_data["ammo"] += refill_amount

		Game.inventory_data.money -= ammo_price[weapon_type]
		SoundManager.play_sfx("BuyAmmo")

	else:
		Game.inventory_data.money -= weapon_price[weapon_type]
		w_data["is_obtained"] = 1
		Game.weapon_current_stats.equip_to_first_empty_slot(weapon_type)
		SoundManager.play_sfx("BuyWeapon")


	b_pressed.emit()





func _on_button_focus_entered() -> void :
	self_modulate = Color(1, 1, 1, 1)
	show_description.emit(weapon_type)


func _on_button_focus_exited() -> void :
	self_modulate = Color(0.25, 0.25, 0.25, 1)
	SoundManager.play_sfx("CursorMoveA")


func _on_mouse_entered() -> void :
	button.grab_focus()
