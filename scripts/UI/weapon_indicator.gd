extends Control

@onready var weapon_icon: TextureRect = $MarginContainer / HBoxContainer / WeaponIcon
@onready var ammo_label: Label = $MarginContainer / HBoxContainer / AmmoLabel
@onready var margin_container: MarginContainer = $MarginContainer
@export var player: Player


func _ready() -> void :



	if not player:
		player = get_tree().get_first_node_in_group("Player")


func _process(_delta):
	var weapon = player.get_current_weapon()
	update_ui(weapon)


func update_ui(weapon: WeaponBase):
	if weapon:
		margin_container.visible = true
		var ammo_data = Game.weapon_current_stats.weapon_data[weapon.weapon_type]
		if weapon is ThrowableWeapon:
			ammo_label.text = str(ammo_data["ammo"])
		elif weapon is RangedWeapon:
			var remain_ammo: String = "∞" if weapon.weapon_type == "Revolver" else str(ammo_data["remain_ammo"])
			ammo_label.text = str(ammo_data["ammo"]) + "/" + remain_ammo
		weapon_icon.texture = weapon.weapon_icon
	else:
		margin_container.visible = false
