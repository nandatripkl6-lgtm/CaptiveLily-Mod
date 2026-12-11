extends Node2D
class_name WeaponBase

@export_enum("Revolver", "SMG", "Rifle", "Shotgun", "Sniper", 
	"GrenadeLauncher", "RocketLauncher", "Grenade", "Katana", "Pistol")
var weapon_type: String


@export var weapon_icon: Texture

@export var projectile_scene: PackedScene
