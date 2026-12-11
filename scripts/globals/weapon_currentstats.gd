extends Node
class_name WeaponCurrentStats

signal weapon_change
signal stats_change

@export_enum("Revolver", "SMG", "Rifle", "Shotgun", "Sniper", 
	"Grenade", "GrenadeLauncher", "RocketLauncher")
var quick_slot_1: String = "":
	set(v):
		quick_slot_1 = v
		weapon_change.emit()

@export_enum("Revolver", "SMG", "Rifle", "Shotgun", "Sniper", 
	"Grenade", "GrenadeLauncher", "RocketLauncher")
var quick_slot_2: String = "":
	set(v):
		quick_slot_2 = v
		weapon_change.emit()

@export_enum("Revolver", "SMG", "Rifle", "Shotgun", "Sniper", 
	"Grenade", "GrenadeLauncher", "RocketLauncher")
var quick_slot_3: String = "":
	set(v):
		quick_slot_3 = v
		weapon_change.emit()

@export_enum("Revolver", "SMG", "Rifle", "Shotgun", "Sniper", 
	"Grenade", "GrenadeLauncher", "RocketLauncher")
var quick_slot_4: String = "":
	set(v):
		quick_slot_4 = v
		weapon_change.emit()

@export_enum("Sword", "Katana")
var quick_slot_5: String = "":
	set(v):
		quick_slot_5 = v
		weapon_change.emit()


const maximum_ammo: = {
	"SMG": 240, 
	"Rifle": 180, 
	"Shotgun": 80, 
	"Grenade": 6, 
	"Sniper": 40, 
	"GrenadeLauncher": 18, 
	"RocketLauncher": 6
}



const initial_attachment_data: = {

	"extended_mag": [0, 1], 
	"extended_tube": [0, 1], 
	"speed_loader": [0, 1], 
	"quick_mag": [0, 1], 
	"extended_sniper_mag": [0, 1], 

	"penetrator_round": [0, 1], 
	"heavy_round": [0, 2], 
	"AP_core_round": [0, 2], 
	"dense_pellet_load": [0, 4], 
	"split_shot_module": [0, 2], 


	"precision_optics": [0, 4], 
	"vertical_grip": [0, 4], 

	"rapid_trigger": [0, 2], 
	"auto_burst_unit": [0, 4], 
	"pump_accelerator": [0, 2], 

	"shard_core_enhancer": [0, 4], 
	"high_impact_filler": [0, 2], 
	"cluster_core": [0, 2], 
}

var attachment_data: = initial_attachment_data.duplicate(true)


const initial_weapon_data: = {
	"Revolver": {
		"is_obtained": 1, 
		"ammo": 6, 

		"attachment_magzine": "", 
		"attachment_bullet": "", 
		"attachment_critical": "", 
		"attachment_firerate": "", 

	}, 
	"SMG": {
		"is_obtained": 0, 
		"ammo": 30, 
		"remain_ammo": 60, 
		"attachment_magzine": "", 
		"attachment_bullet": "", 
		"attachment_critical": "", 
		"attachment_firerate": "", 
		"attachment_recoil": "", 
	}, 
	"Rifle": {
		"is_obtained": 0, 
		"ammo": 30, 
		"remain_ammo": 60, 
		"attachment_magzine": "", 
		"attachment_bullet": "", 
		"attachment_critical": "", 
		"attachment_firerate": "", 
		"attachment_recoil": "", 
	}, 
	"Shotgun": {
		"is_obtained": 0, 
		"ammo": 5, 
		"remain_ammo": 16, 
		"attachment_magzine": "", 
		"attachment_bullet": "", 
		"attachment_critical": "", 
		"attachment_firerate": "", 

	}, 
	"Sniper": {
		"is_obtained": 0, 
		"ammo": 5, 
		"remain_ammo": 10, 
		"attachment_magzine": "", 
		"attachment_bullet": "", 
		"attachment_critical": "", 


	}, 
	"GrenadeLauncher": {
		"is_obtained": 0, 
		"ammo": 6, 
		"remain_ammo": 6, 
		"attachment_bullet": "", 
		"attachment_critical": "", 
	}, 
	"RocketLauncher": {
		"is_obtained": 0, 
		"ammo": 1, 
		"remain_ammo": 1, 
		"attachment_bullet": "", 
		"attachment_critical": "", 
	}, 
	"Grenade": {
		"is_obtained": 0, 
		"ammo": 6, 
		"attachment_bullet": "", 
		"attachment_critical": "", 
	}, 
	"Pistol": {
		"is_obtained": 1, 
		"ammo": 17, 






	}, 
}

var weapon_data: = initial_weapon_data.duplicate(true)



const weapon_base_stats: = {
	"Revolver": {
		"damage": 30.0, 
		"magazine_size": 6, 
		"reload_time": 1.25, 
		"fire_rate": 2.5, 
		"recoil_strength": 12.0, 
		"knockback": 200.0, 
		"penetration": 0, 
		"muzzle_velocity": 600.0, 
		"critical_rate": 0.1, 
	}, 
	"SMG": {
		"damage": 12.0, 
		"magazine_size": 30, 
		"reload_time": 0.75, 
		"fire_rate": 13.0, 
		"recoil_strength": 3.0, 
		"knockback": 100.0, 
		"penetration": 0, 
		"muzzle_velocity": 600.0, 
		"critical_rate": 0.1, 
	}, 
	"Rifle": {
		"damage": 18.0, 
		"magazine_size": 30, 
		"reload_time": 1.25, 
		"fire_rate": 8.0, 
		"recoil_strength": 7.0, 
		"knockback": 150.0, 
		"penetration": 0, 
		"muzzle_velocity": 850.0, 
		"critical_rate": 0.1, 
	}, 
	"Shotgun": {
		"damage": 20.0, 
		"magazine_size": 5, 
		"reload_time": 0.3, 
		"fire_rate": 1.5, 
		"recoil_strength": 16.0, 
		"knockback": 100.0, 
		"penetration": 0, 
		"muzzle_velocity": 600.0, 
		"critical_rate": 0.1, 
	}, 
	"Sniper": {
		"damage": 100.0, 
		"magazine_size": 5, 
		"reload_time": 1.5, 
		"fire_rate": 1.0, 
		"recoil_strength": 20.0, 
		"knockback": 200.0, 
		"penetration": 1, 
		"muzzle_velocity": 1000.0, 
		"critical_rate": 0.1, 
	}, 
	"GrenadeLauncher": {
		"damage": 100.0, 
		"magazine_size": 6, 
		"reload_time": 0.25, 
		"fire_rate": 1.5, 
		"recoil_strength": 5.0, 
		"knockback": 200.0, 

		"muzzle_velocity": 600.0, 
		"critical_rate": 0.1, 
		"range": 200.0, 
		"times": 1, 
	}, 
	"RocketLauncher": {
		"damage": 400.0, 
		"magazine_size": 1, 
		"reload_time": 1.0, 
		"fire_rate": 1.0, 
		"recoil_strength": 10.0, 
		"knockback": 200.0, 

		"muzzle_velocity": 600.0, 
		"critical_rate": 0.1, 
		"range": 200.0, 
		"times": 1, 
	}, 
	"Grenade": {
		"damage": 100.0, 
		"magazine_size": 6, 



		"knockback": 200.0, 

		"muzzle_velocity": 600.0, 
		"critical_rate": 0.1, 
		"range": 200.0, 
		"times": 1, 
	}, 
	"Pistol": {
		"damage": 20.0, 
		"magazine_size": 17, 
		"reload_time": 1.0, 
		"fire_rate": 2.5, 
		"recoil_strength": 12.0, 
		"knockback": 200.0, 
		"penetration": 0, 
		"muzzle_velocity": 600.0, 
		"critical_rate": 0.1, 
	}, 
}

var weapon_stats: = weapon_base_stats.duplicate(true)



func reset():
	quick_slot_1 = ""
	quick_slot_2 = ""
	quick_slot_3 = ""
	quick_slot_4 = ""
	quick_slot_5 = ""
	attachment_data = initial_attachment_data.duplicate(true)
	weapon_data = initial_weapon_data.duplicate(true)
	weapon_stats = weapon_base_stats.duplicate(true)


const ATTACHMENT_KEYS: = [
	"attachment_magzine", 
	"attachment_bullet", 
	"attachment_critical", 
	"attachment_firerate", 
	"attachment_recoil", 
]

func find_attachment_owner(attachment_name: String) -> String:
	for weapon_name in weapon_data.keys():
		var weapon: Dictionary = weapon_data[weapon_name]
		for slot_key in ATTACHMENT_KEYS:
			if weapon.has(slot_key) and weapon[slot_key] == attachment_name:
				return weapon_name
	return ""





func update_stats():
	var weapons: = weapon_stats.keys()
	for weapon in weapons:

		var w_stat: Dictionary = weapon_stats[weapon]
		var w_base_stat: Dictionary = weapon_base_stats[weapon]
		var w_data: Dictionary = weapon_data[weapon]

		w_stat.merge(w_base_stat, true)




		if w_data.has("attachment_critical"):
			var crit_id: String = w_data["attachment_critical"]
			if crit_id != "":
				match attachment_data[crit_id][0]:
					1:
						w_stat["critical_rate"] = 0.15
					2:
						w_stat["critical_rate"] = 0.2
					3:
						w_stat["critical_rate"] = 0.25
					4:
						w_stat["critical_rate"] = 0.3




		if w_data.has("attachment_bullet"):
			var bullet_id: String = w_data["attachment_bullet"]
			match bullet_id:
				"penetrator_round":
					w_stat["muzzle_velocity"] = w_base_stat["muzzle_velocity"] * 1.15
					w_stat["penetration"] = 1
					w_stat["damage"] = 0.75 * w_base_stat["damage"]
				"heavy_round":
					match attachment_data[bullet_id][0]:
						1:
							w_stat["knockback"] = w_base_stat["knockback"] * 1.5
						2:
							w_stat["knockback"] = w_base_stat["knockback"] * 2.0
				"AP_core_round":
					match attachment_data[bullet_id][0]:
						1:
							w_stat["muzzle_velocity"] = w_base_stat["muzzle_velocity"] * 1.15
							w_stat["penetration"] = 2
							w_stat["damage"] = 0.9 * w_base_stat["damage"]
						2:
							w_stat["muzzle_velocity"] = w_base_stat["muzzle_velocity"] * 1.3
							w_stat["penetration"] = 3
							w_stat["damage"] = 0.8 * w_base_stat["damage"]
				"dense_pellet_load":
					match attachment_data[bullet_id][0]:
						1:
							w_stat["knockback"] = w_base_stat["knockback"] * 1.5
						2:
							w_stat["knockback"] = w_base_stat["knockback"] * 2.0
						3:
							w_stat["knockback"] = w_base_stat["knockback"] * 2.5
						4:
							w_stat["knockback"] = w_base_stat["knockback"] * 3.0
				"high_impact_filler":
					match attachment_data[bullet_id][0]:
						1:
							w_stat["range"] = w_base_stat["range"] * 1.25
						2:
							w_stat["range"] = w_base_stat["range"] * 1.5
				"cluster_core":
					match attachment_data[bullet_id][0]:
						1:
							w_stat["times"] = w_base_stat["times"] + 1
						2:
							w_stat["times"] = w_base_stat["times"] + 2




		if w_data.has("attachment_firerate"):
			var rate_id: String = w_data["attachment_firerate"]
			match rate_id:
				"rapid_trigger":
					match attachment_data[rate_id][0]:
						1:
							w_stat["fire_rate"] = w_base_stat["fire_rate"] * 1.2
						2:
							w_stat["fire_rate"] = w_base_stat["fire_rate"] * 1.4
				"auto_burst_unit":
					match attachment_data[rate_id][0]:
						1:
							w_stat["fire_rate"] = w_base_stat["fire_rate"] * 1.15
						2:
							w_stat["fire_rate"] = w_base_stat["fire_rate"] * 1.3
						3:
							w_stat["fire_rate"] = w_base_stat["fire_rate"] * 1.45
						4:
							w_stat["fire_rate"] = w_base_stat["fire_rate"] * 1.6
				"pump_accelerator":
					match attachment_data[rate_id][0]:
						1:
							w_stat["fire_rate"] = w_base_stat["fire_rate"] * 1.15
						2:
							w_stat["fire_rate"] = w_base_stat["fire_rate"] * 1.3





		if w_data.has("attachment_magzine"):
			var mag_id: String = w_data["attachment_magzine"]
			match mag_id:
				"extended_mag":
					w_stat["magazine_size"] = 40
					w_stat["reload_time"] = w_base_stat["reload_time"] * 1.3
				"extended_tube":
					w_stat["magazine_size"] = 8
				"quick_mag":
					w_stat["reload_time"] = w_base_stat["reload_time"] * 0.5
				"extended_sniper_mag":
					w_stat["magazine_size"] = 10
					w_stat["reload_time"] = w_base_stat["reload_time"] * 1.5





		if w_data.has("attachment_recoil"):
			var rec_id: String = w_data["attachment_recoil"]
			if rec_id == "vertical_grip":
				match attachment_data[rec_id][0]:
					1:
						w_stat["recoil_strength"] = w_base_stat["recoil_strength"] * 0.85
					2:
						w_stat["recoil_strength"] = w_base_stat["recoil_strength"] * 0.7
					3:
						w_stat["recoil_strength"] = w_base_stat["recoil_strength"] * 0.55
					4:
						w_stat["recoil_strength"] = w_base_stat["recoil_strength"] * 0.4
		if Game != null and Game.inventory_data != null:
			var _lilith_level: int = int(Game.inventory_data.items.get("lilith_wep_lv_%s" % str(weapon), 0))
			if _lilith_level > 0:
				w_stat["damage"] = float(w_stat.get("damage", w_base_stat.get("damage", 0.0))) * pow(1.15, _lilith_level)
		if Game != null and Game.is_endless_mode:
			w_stat["damage"] = float(w_stat.get("damage", 0.0)) * (1.0 + Game.endless_weapon_damage_bonus)
			w_stat["fire_rate"] = float(w_stat.get("fire_rate", 0.0)) * (1.0 + Game.endless_weapon_fire_rate_bonus)
	stats_change.emit()




func has_empty_quick_slot() -> bool:
	return (
		quick_slot_1 == "" or 
		quick_slot_2 == "" or 
		quick_slot_3 == "" or 
		quick_slot_4 == ""
	)


func equip_to_first_empty_slot(weapon_name: String):
	if quick_slot_1 == "":
		quick_slot_1 = weapon_name
	elif quick_slot_2 == "":
		quick_slot_2 = weapon_name
	elif quick_slot_3 == "":
		quick_slot_3 = weapon_name
	elif quick_slot_4 == "":
		quick_slot_4 = weapon_name


func unequip_slot(number: int):
	match number:
		1:
			quick_slot_1 = ""
		2:
			quick_slot_2 = ""
		3:
			quick_slot_3 = ""
		4:
			quick_slot_4 = ""
		5:
			quick_slot_5 = ""



func get_random_attachment() -> void :
	var candidates: Array[String] = []
	for name1 in attachment_data.keys():
		if attachment_data[name1][0] == 0:
			candidates.append(name1)
	if candidates.is_empty():
		return
	var chosen: = candidates.pick_random() as String
	attachment_data[chosen][0] = 1
	Game.inventory_data.item_get.emit(chosen)


func full_reload_all_weapons() -> void :
	for weapon_name in weapon_data.keys():

		if weapon_name in ["Pistol", "Grenade"]:
			continue
		if weapon_data[weapon_name].get("is_obtained", 0) != 1:
			continue

		var mag_size: int = weapon_stats[weapon_name]["magazine_size"]
		var cur_ammo: int = weapon_data[weapon_name]["ammo"]
		var need: int = max(mag_size - cur_ammo, 0)
		if need == 0:
			continue

		if weapon_name == "Revolver":

			weapon_data[weapon_name]["ammo"] = mag_size
		else:
			var pool: int = weapon_data[weapon_name]["remain_ammo"]
			var give: int = min(need, pool)
			weapon_data[weapon_name]["ammo"] = cur_ammo + give
			weapon_data[weapon_name]["remain_ammo"] = pool - give


func refill_weapon_to_max(weapon_name: String) -> void :
	if not weapon_data.has(weapon_name):
		return

	var cur_data: Dictionary = weapon_data[weapon_name]
	if cur_data.get("is_obtained", 0) != 1:
		return


	var mag_size: int = weapon_stats[weapon_name]["magazine_size"]
	cur_data["ammo"] = mag_size


	if weapon_name == "Revolver":
		return


	if cur_data.has("remain_ammo") and maximum_ammo.has(weapon_name):
		cur_data["remain_ammo"] = maximum_ammo[weapon_name]
