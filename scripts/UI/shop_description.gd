extends VBoxContainer


@onready var item_type: Label = $ItemType
@onready var item_name: Label = $ItemName
@onready var spec: RichTextLabel = $Spec



var maximum_ammo = Game.weapon_current_stats.maximum_ammo

func show_des(str: String):
	var w_data: Dictionary = Game.weapon_current_stats.weapon_base_stats
	var a_data: Dictionary = Game.weapon_current_stats.attachment_data

	if str.begins_with("CoreModule:"):
		var mod_id: String = str.substr("CoreModule:".length())
		var info: Dictionary = _build_core_module_info(mod_id)
		item_type.text = "CORE MODULE"
		item_name.text = str(info["title"])
		spec.text = str(info["spec"])
		return

	if str.begins_with("MonsterDrop:"):
		var drop_id: String = str.substr("MonsterDrop:".length())
		var cnt: int = int(Game.inventory_data.items.get(drop_id, 0)) if (Game != null and Game.inventory_data != null) else 0
		item_type.text = "MONSTER DROP"
		if drop_id == "monster_soul_fragment":
			item_name.text = "FRAGMEN JIWA MONSTER"
			spec.text = "Dimiliki: %d\nMaterial dari monster untuk penukaran di Noa & Lilith (Safe House)." % cnt
		elif drop_id == "dark_crystal_core":
			item_name.text = "INTI KRISTAL GELAP"
			spec.text = "Dimiliki: %d\nInti langka dari musuh kuat untuk peningkatan khusus di Safe House." % cnt
		else:
			item_name.text = drop_id.to_upper()
			spec.text = "Dimiliki: %d" % cnt
		return

	match str:
		"SMG":
			item_type.text = "SMG"
			item_name.text = "MP7"
			var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
			var line2: String = tr("FIRE_RATE") + ": " + str(w_data[str]["fire_rate"])
			var line3: String = tr("MAGAZINE_SIZE") + ": " + str(w_data[str]["magazine_size"])
			var line4: String = tr("RELOAD_TIME") + ": " + str(w_data[str]["reload_time"])
			var line5: String = tr("MAX_CARRY_AMMO") + ": " + str(maximum_ammo[str])
			spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n" + line4 + "\n" + line5 + "\n\n"
		"Rifle":
			item_type.text = "RIFLE"
			item_name.text = "AK-74"
			var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
			var line2: String = tr("FIRE_RATE") + ": " + str(w_data[str]["fire_rate"])
			var line3: String = tr("MAGAZINE_SIZE") + ": " + str(w_data[str]["magazine_size"])
			var line4: String = tr("RELOAD_TIME") + ": " + str(w_data[str]["reload_time"])
			var line5: String = tr("MAX_CARRY_AMMO") + ": " + str(maximum_ammo[str])
			spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n" + line4 + "\n" + line5 + "\n\n"
		"Shotgun":
			item_type.text = "SHOTGUN"
			item_name.text = "M870"
			var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
			var line2: String = tr("FIRE_RATE") + ": " + str(w_data[str]["fire_rate"])
			var line3: String = tr("MAGAZINE_SIZE") + ": " + str(w_data[str]["magazine_size"])
			var line4: String = tr("RELOAD_TIME") + ": " + str(w_data[str]["reload_time"])
			var line5: String = tr("MAX_CARRY_AMMO") + ": " + str(maximum_ammo[str])
			var infoline: String = ""
			spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n" + line4 + "\n" + line5 + "\n\n"
		"Sniper":
			item_type.text = "SNIPER"
			item_name.text = "TAC-50"
			var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
			var line2: String = tr("FIRE_RATE") + ": " + str(w_data[str]["fire_rate"])
			var line3: String = tr("MAGAZINE_SIZE") + ": " + str(w_data[str]["magazine_size"])
			var line4: String = tr("RELOAD_TIME") + ": " + str(w_data[str]["reload_time"])
			var line5: String = tr("MAX_CARRY_AMMO") + ": " + str(maximum_ammo[str])
			spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n" + line4 + "\n" + line5 + "\n\n"
		"Grenade":
			item_type.text = "GRENADE"
			item_name.text = "M67"
			var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
			var line2: String = tr("MAX_CARRY_AMMO") + ": " + str(maximum_ammo[str])
			spec.text = line1 + "\n" + line2 + "\n\n"
		"GrenadeLauncher":
			item_type.text = "GRENADELAUNCHER"
			item_name.text = "M32"
			var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
			var line2: String = tr("FIRE_RATE") + ": " + str(w_data[str]["fire_rate"])
			var line3: String = tr("MAGAZINE_SIZE") + ": " + str(w_data[str]["magazine_size"])
			var line4: String = tr("RELOAD_TIME") + ": " + str(w_data[str]["reload_time"])
			var line5: String = tr("MAX_CARRY_AMMO") + ": " + str(maximum_ammo[str])
			spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n" + line4 + "\n" + line5 + "\n\n"
		"RocketLauncher":
			item_type.text = "ROCKETLAUNCHER"
			item_name.text = "RPG-7"
			var line1: String = tr("DAMAGE") + ": " + str(w_data[str]["damage"])
			var line2: String = tr("FIRE_RATE") + ": " + str(w_data[str]["fire_rate"])
			var line3: String = tr("MAGAZINE_SIZE") + ": " + str(w_data[str]["magazine_size"])
			var line4: String = tr("RELOAD_TIME") + ": " + str(w_data[str]["reload_time"])
			var line5: String = tr("MAX_CARRY_AMMO") + ": " + str(maximum_ammo[str])
			spec.text = line1 + "\n" + line2 + "\n" + line3 + "\n" + line4 + "\n" + line5 + "\n\n"
		_:

			var current_a_data: Array = a_data[str]
			var current_level = current_a_data[0]
			var max_level = current_a_data[1]
			if current_level <= 0:
				item_type.text = ""
				item_name.text = "???"
				spec.text = ""
			else:
				item_type.text = "ATTACHMENT"
				item_name.text = str.to_upper()

				var a_level: String = tr("LEVEL") + ": " + str(current_level) + "/" + str(max_level)
				if current_level >= max_level:
					a_level += " (MAX)"

				var a_description: String
				var compatible_description: String
				match str:
					"extended_mag":
						a_description = tr("MAGAZINE_SIZE") + "+10"
						compatible_description = tr("SMG")
					"extended_tube":
						a_description = tr("MAGAZINE_SIZE") + "+3"
						compatible_description = tr("SHOTGUN")
					"speed_loader":
						a_description = tr("SPEEDLOADER_DESC")
						compatible_description = tr("REVOLVER")
					"quick_mag":
						a_description = tr("RELOAD_TIME") + "-50%"
						compatible_description = tr("RIFLE")
					"extended_sniper_mag":
						a_description = tr("MAGAZINE_SIZE") + "+5\n" + tr("RELOAD_TIME") + "+50%"
						compatible_description = tr("SNIPER")
					"penetrator_round":
						a_description = tr("MUZZLE_VELOCITY") + "+15%\n" + tr("PENETRATION") + "+1\n" + tr("DAMAGE") + "-25%"
						compatible_description = tr("REVOLVER") + "/" + tr("SMG") + "/" + tr("RIFLE")
					"heavy_round":
						a_description = tr("KNOCKBACK") + "+50%/100%"
						compatible_description = tr("REVOLVER") + "/" + tr("RIFLE")
					"AP_core_round":
						a_description = tr("MUZZLE_VELOCITY") + "+15%/30%\n" + tr("PENETRATION") + "+1/+2\n" + tr("DAMAGE") + "-10%/20%"
						compatible_description = tr("SNIPER")
					"dense_pellet_load":
						a_description = tr("KNOCKBACK") + "+50%/100%/150%/200%"
						compatible_description = tr("SHOTGUN")
					"split_shot_module":
						a_description = tr("BULLET_SPLIT") + "+1/+2"
						compatible_description = tr("SHOTGUN")



					"precision_optics":
						a_description = tr("CRITICAL_RATE") + "+5%/10%/15%/20%"
						compatible_description = tr("REVOLVER") + "/" + tr("SMG") + "/" + tr("RIFLE") + "/" + tr("SHOTGUN") + "/" + tr("SNIPER")
					"vertical_grip":
						a_description = tr("RECOIL_STRENGTH") + "-15%/30%/45%/60%"
						compatible_description = tr("SMG") + "/" + tr("RIFLE")
					"rapid_trigger":
						a_description = tr("FIRE_RATE") + "+20%/40%"
						compatible_description = tr("REVOLVER")
					"auto_burst_unit":
						a_description = tr("FIRE_RATE") + "+15%/30%/45%/60%"
						compatible_description = tr("SMG") + "/" + tr("RIFLE")
					"pump_accelerator":
						a_description = tr("FIRE_RATE") + "+15%/30%"
						compatible_description = tr("SHOTGUN")
					"shard_core_enhancer":
						a_description = tr("CRITICAL_RATE") + "+5%/10%/15%/20%"
						compatible_description = tr("GRENADE") + "/" + tr("GRENADELAUNCHER") + "/" + tr("ROCKETLAUNCHER")
					"high_impact_filler":
						a_description = tr("RANGE") + "+25%/50%"
						compatible_description = tr("GRENADELAUNCHER") + "/" + tr("ROCKETLAUNCHER")
					"cluster_core":
						a_description = tr("TIMES") + "+1/+2"
						compatible_description = tr("GRENADE")

				var colored_desc: = color_by_level(a_description, current_level)
				spec.text = a_level + "\n" + colored_desc + "\n\n" + tr("COMPATIBLE_WEAPONS") + "：\n" + compatible_description




func color_by_level(desc: String, level: int) -> String:





	var lines: = desc.split("\n")
	for i in lines.size():
		var line: = lines[i]


		var plus_idx: = line.find("+")
		var minus_idx: = line.find("-")
		var idx: = -1

		if plus_idx == -1:
			idx = minus_idx
		elif minus_idx == -1:
			idx = plus_idx
		else:
			idx = min(plus_idx, minus_idx)

		if idx == -1:
			continue

		var prefix: = line.substr(0, idx)
		var rest: = line.substr(idx)

		var parts: = rest.split("/")


		if level >= 1 and level <= parts.size():
			parts[level - 1] = "[color=green]%s[/color]" % parts[level - 1]

		lines[i] = prefix + "/".join(parts)

	return "\n".join(lines)

func _build_core_module_info(mod_id: String) -> Dictionary:
	var lv: int = maxi(1, int(Game.inventory_data.items.get(mod_id, 1))) if (Game != null and Game.inventory_data != null) else 1
	var eq_list: Array[String] = []
	if Game != null and Game.has_meta("equipped_core_modules"):
		var raw_ec = Game.get_meta("equipped_core_modules")
		if raw_ec is Array:
			for e in raw_ec:
				eq_list.append(str(e))
	if eq_list.is_empty() and Game != null and str(Game.equipped_core_module) != "":
		eq_list.append(str(Game.equipped_core_module))

	var ktn_core: String = Game.katana_core_module if (Game != null and "katana_core_module" in Game) else ""
	var is_on_katana: bool = (ktn_core == mod_id)

	var active_blessings: Array[String] = []
	if Game != null and Game.inventory_data != null:
		var b_arr = Game.inventory_data.items.get("noa_active_blessings", [])
		if b_arr is Array:
			for b in b_arr:
				if b is Dictionary:
					active_blessings.append(str(b.get("type", "")).to_lower())

	var title := mod_id.to_upper()
	var stats_txt := ""
	var synergies: Array[Array] = []
	var noa_syn := ""
	var katana_fc_txt := ""

	match mod_id:
		"red_chain":
			title = "RANTAI MERAH (LV.%d)" % lv
			stats_txt = "Damage: %d (+20/lv), 3 target | Serangan ke-4: hujan rantai | CD: 1.05s" % (100 + (lv - 1) * 20)
			synergies = [["tempest_arc", "Crimson Thunderbolt (+2 pantulan petir)"], ["seraphic_rail", "Judgment Piercer (+30% dmg laser)"], ["crimson_eclipse", "Bloodbound Reaver (tebasan sabit bleed)"]]
			noa_syn = "Might: +1 Lv | Chrono: -0.20s CD | Vitality: +1 HP/4 hit | Avarice: +15 koin/kill"
			katana_fc_txt = "Crimson Lash Pull: Rantai merah 340px menarik musuh ke titik tebasan."
		"law_of_time_order":
			title = "LAW OF TIME ORDER (LV.%d)" % lv
			stats_txt = "Segel: %d | Orb: %d | Laser serangan ke-3: %d | CD: 1.15s\nEfek: Segel stasis (slow 75%% 1.2s) + 12 bola arah jam. Tembakan ke-3: Menara Waktu menyapu laser 180 derajat." % [110 + (lv - 1) * 20, 35 + (lv - 1) * 7, 85 + (lv - 1) * 16]
			synergies = [["abyssal_sovereign", "Event Horizon Paradox (+25% dmg & radius)"], ["frost_monolith", "Absolute Zero Stasis (beku +25% dmg)"], ["seraphic_rail", "Chrono Prism Beam (laser pecah 3 arah)"]]
			noa_syn = "Might: +20% radius & bola besar | Chrono: +1 Lv | Vitality: Time Stop penuh 1.0s | Avarice: -12% CD semua Core & koin"
			katana_fc_txt = "Temporal Severance: Time Stop singkat (%.2fs) pada musuh tertebas + ledakan waktu." % (1.6 + float(lv - 1) * 0.15)
		"golem_core":
			var q_dmg: int = 84 + (lv - 1) * 18
			title = "GOLEM CORE (LV.%d)" % lv
			stats_txt = "Pilar: %d | Gempa: %d (+18/lv) | KB: 220 | CD: 1.40s\nEfek: Menjatuhkan pilar granit & gelombang gempa." % [int(round(float(q_dmg) * 1.25)), q_dmg]
			synergies = [["frost_monolith", "Glacial Tectonic (+45 dmg target beku)"], ["vital_ward", "Bastion Sanctuary (pulse hijau & KB 320)"], ["crimson_eclipse", "Shatter Cleave (sabit merah area)"]]
			noa_syn = "Might: +1 Lv & KB 300 | Chrono: -0.20s CD | Vitality: +1 HP (>=3 hit) | Avarice: 35% +20 koin"
			katana_fc_txt = "Tectonic Cleave: 3 pilar granit beruntun + gempa stun 0.8s & KB 320."
		"tempest_arc":
			title = "TEMPEST ARC (LV.%d)" % lv
			stats_txt = "Petir: %d (+14/lv) | Pantul: %d (+10/lv) | CD: 1.15s\nEfek: Sambaran petir sian memantul hingga 4 musuh." % [68 + (lv - 1) * 14, 48 + (lv - 1) * 10]
			synergies = [["red_chain", "Crimson Thunderbolt (+2 pantulan petir)"], ["frost_monolith", "Superconduct Storm (+30% dmg & slow)"], ["gilded_surge", "Arcane Mint (+6 koin per pantulan)"]]
			noa_syn = "Might: +1 Lv | Chrono: +1 pantulan | Vitality: +15% gerak singkat | Avarice: +5 koin/hit"
			katana_fc_txt = "Thunderclap Flash: Sambaran petir memantul hingga 5 musuh dari target tertebas."
		"abyssal_sovereign":
			title = "ABYSSAL SOVEREIGN (LV.%d)" % lv
			stats_txt = "Ledakan Void: %d (+22/lv) | Radius: 95-120 | CD: 1.55s\nEfek: Lubang hitam gerhana menyedot musuh lalu meledak." % (105 + (lv - 1) * 22)
			synergies = [["law_of_time_order", "Event Horizon Paradox (+25% dmg & radius)"], ["crimson_eclipse", "Void Harvest (+30% dmg & tebasan)"], ["gilded_surge", "Midas Singularity (6 keping emas & +18 koin)"]]
			noa_syn = "Might: +30% tarik | Chrono: +1 Lv & -15% CD | Vitality: +1 HP (>=4 hit) | Avarice: +25% koin"
			katana_fc_txt = "Eclipse Singularity: Lubang hitam gerhana menyedot musuh lalu meledak."
		"vital_ward":
			title = "VITAL WARD (LV.%d)" % lv
			stats_txt = "Damage Pulse: %d (+16/lv) | Radius: 130 | CD: 1.80s\nEfek: Cincin energi hijau pendorong musuh & heal +1 HP/6 siklus." % (80 + (lv - 1) * 16)
			synergies = [["golem_core", "Bastion Sanctuary (pulse instan & KB 320)"], ["seraphic_rail", "Aegis Halo (3 sinar cahaya & heal 2x cepat)"], ["gilded_surge", "Blessed Treasury (-0.35s CD per 100 koin)"]]
			noa_syn = "Might: Radius 165px | Chrono: +10 energi | Vitality: CD 1.35s & heal/4 siklus | Avarice: +12 koin"
			katana_fc_txt = "Emerald Siphon Slash: Gelombang hijau & heal +1 HP (kena >=2 musuh / Boss)."
		"gilded_surge":
			title = "GILDED SURGE (LV.%d)" % lv
			stats_txt = "Damage: %d x3 (+14/lv) | +8 Koin/tembak | CD: 1.05s\nEfek: Kipas 3 proyektil emas (+1%% dmg tiap 100 koin)." % (58 + (lv - 1) * 14)
			synergies = [["tempest_arc", "Arcane Mint (+6 koin per pantulan)"], ["abyssal_sovereign", "Midas Singularity (semburan 6 keping emas)"], ["vital_ward", "Blessed Treasury (+20% dmg & -CD Ward)"]]
			noa_syn = "Might: Tembus +1 musuh | Chrono: -0.15s CD | Vitality: +1 HP/150 koin | Avarice: 5 proyektil & 2x koin"
			katana_fc_txt = "Golden Harvest Arc: Kipas 5 bilah emas & +%d koin per musuh tertebas." % (25 + (lv - 1) * 5)
		"crimson_eclipse":
			title = "CRIMSON ECLIPSE (LV.%d)" % lv
			stats_txt = "Tebasan: %d (+16/lv) + %d Bleed | Radius: 125 | CD: 1.20s\nEfek: Sabit bulan merah melingkar & pendarahan tertunda." % [78 + (lv - 1) * 16, 15 + lv * 3]
			synergies = [["red_chain", "Bloodbound Reaver (sabit di target rantai)"], ["golem_core", "Shatter Cleave (sabit di titik pilar)"], ["abyssal_sovereign", "Void Harvest (+30% dmg & tebasan vortex)"]]
			noa_syn = "Might: +1 Lv | Chrono: Radius 150px | Vitality: +1 HP/8 hit | Avarice: +10 koin/tebasan"
			katana_fc_txt = "Blood Moon Dance: 3 gelombang sabit merah 360 derajat + bleed tertunda."
		"frost_monolith":
			title = "FROST MONOLITH (LV.%d)" % lv
			stats_txt = "Impact: %d (+22/lv) + %d Serpihan | Radius: 110 | CD: 1.35s\nEfek: Obelisk es pembeku musuh & ledakan serpihan." % [64 + (lv - 1) * 15, 42 + (lv - 1) * 10]
			synergies = [["law_of_time_order", "Absolute Zero Stasis (beku +25% dmg)"], ["golem_core", "Glacial Tectonic (+45 dmg hancurkan es)"], ["tempest_arc", "Superconduct Storm (+30% dmg petir)"]]
			noa_syn = "Might: 6 serpihan es | Chrono: Beku lebih pekat | Vitality: +1 HP (>=3 beku) | Avarice: +18 koin/pecah"
			katana_fc_txt = "Glacial Horizon: Membekukan musuh tertebas 2.0s & menyebar serpihan es."
		"seraphic_rail":
			title = "SERAPHIC RAIL (LV.%d)" % lv
			stats_txt = "Damage Laser: %d (+26/lv) | Jarak: 560 | CD: 1.65s\nEfek: Berkas laser suci menembus seluruh musuh segaris." % (135 + (lv - 1) * 26)
			synergies = [["red_chain", "Judgment Piercer (+30% dmg laser)"], ["law_of_time_order", "Chrono Prism Beam (pecah 3 sinar)"], ["vital_ward", "Aegis Halo (3 sinar mini & heal cepat)"]]
			noa_syn = "Might: Lebar 40px | Chrono: -0.25s CD | Vitality: +1 HP (>=3 tembus) | Avarice: +8 koin/tembus"
			katana_fc_txt = "Judgment Horizon Beam: Laser suci 620px menembus seluruh musuh segaris."

		"bone_reaper":
			title = "BONE REAPER (LV.%d)" % lv
			stats_txt = "Damage: %d (+16/lv) x4 tebasan | Radius: 95 | CD: 4.0s\nEfek: Dua pedang tulang berputar mengelilingi pemain selama 2 detik." % (55 + (lv - 1) * 12)
			synergies = [["crimson_eclipse", "Reaper's Harvest (+30% dmg)"]]
			noa_syn = "Might: +1 Lv | Chrono: CD 3.2s | Vitality: heal kecil (>=3 kena) | Avarice: +3 koin/tebasan"
			katana_fc_txt = "Bone Whirl: Putaran pedang tulang 360 derajat (radius 150) menebas semua musuh sekitar."
		"warchief_totem":
			title = "WARCHIEF TOTEM (LV.%d)" % lv
			stats_txt = "Damage: %d/dtk (+10/lv) | Radius: 130 | Durasi: 5s | CD: 10.0s\nEfek: Totem api ditancapkan di posisi pemain dan membakar musuh sekitar tiap detik." % (42 + (lv - 1) * 10)
			synergies = [["golem_core", "Earthen Bonfire (+30% dmg)"]]
			noa_syn = "Might: +1 Lv | Chrono: CD 8.0s | Vitality: heal kecil (>=3 kena) | Avarice: +2 koin/kena"
			katana_fc_txt = "Warchief Bonfire: Api unggun di depan tebasan membakar 3 kali (radius 110)."
		"soul_lantern":
			title = "SOUL LANTERN (LV.%d)" % lv
			stats_txt = "Damage: %d/bola (+14/lv) x3 bola | CD: 5.0s\nEfek: Tiga bola jiwa mengejar musuh terdekat." % (58 + (lv - 1) * 14)
			synergies = [["law_of_time_order", "Spirit Hourglass (+2 bola jiwa)"]]
			noa_syn = "Might: +1 Lv | Chrono: CD 4.0s | Vitality: 20% heal/bola | Avarice: +4 koin/bola"
			katana_fc_txt = "Soul Barrage: 5 bola jiwa menghantam 5 musuh terdekat."
		"silver_waltz":
			title = "SILVER WALTZ (LV.%d)" % lv
			stats_txt = "Tebasan: %d | Jurus ke-3: 9x%d + petir %d | CD: 2.20s\nEfek: Dimensional Waltz menebas hingga 4 target terdekat (jangkauan 440). Aktivasi ke-3 memicu 9 tebasan area dan sambaran petir Valette (radius 175) dengan PARALYZE selama 0,8 detik." % [130 + (lv - 1) * 22, 25 + (lv - 1) * 5, 200 + (lv - 1) * 30]

			synergies = [["tempest_arc", "Storm Waltz (6 target, +25% dmg & 3 pantulan petir)"]]
			noa_syn = "Might: +1 Lv & +25% area | Chrono: CD 1.75s | Vitality: +1 HP (>=6 hit kombo) | Avarice: +6 koin/tebasan & +25 koin petir"
			katana_fc_txt = "Ninefold Lightning Iaido: Mengunci titik depan lalu memicu 9 tebasan kilat + sambaran petir raksasa (PARALYZE 0,8 detik)."

	# rarity_tag
	if mod_id == "law_of_time_order":
		title = "[LEGENDARY] " + title
		stats_txt = "[color=gold]LEGENDARY[/color]\n" + stats_txt
	elif mod_id in ["red_chain", "silver_waltz"]:
		title = "[EPIC] " + title
		stats_txt = "[color=violet]EPIC[/color]\n" + stats_txt
	if is_on_katana:
		title += " [KATANA]"

	var syn_lines: Array[String] = []
	for pair in synergies:
		var partner_id: String = str(pair[0])
		var desc_s: String = str(pair[1])
		if eq_list.has(partner_id):
			syn_lines.append("[color=green] [AKTIF] %s[/color]" % desc_s)
		else:
			syn_lines.append(" %s" % desc_s)

	var noa_prefix := "[color=yellow]Sinergi Noa (AKTIF):[/color]" if not active_blessings.is_empty() else "Sinergi Noa:"
	var ktn_prefix := "[color=orange]Full Charge Katana [TERPASANG]:[/color]" if is_on_katana else "[color=orange]Full Charge Katana:[/color]"
	var full_spec := "%s\n\n%s %s\n\n[color=cyan]Sinergi Core (Pasang 2 Core):[/color]\n%s\n\n%s %s" % [
		stats_txt, ktn_prefix, katana_fc_txt, "\n".join(syn_lines), noa_prefix, noa_syn
	]
	return {"title": title, "spec": full_spec}
