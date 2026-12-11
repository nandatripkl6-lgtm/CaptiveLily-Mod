extends PanelContainer

signal attachment_changed(a)


var tip_tscn = preload("res://UI/tip.tscn")
var tip
@export var content: String = ""


var attachment: String:
	set(v):
		attachment = v
		set_icon(attachment)

func set_icon(v: String) -> void :
	$TextureRect.texture = load("res://weapons_system/attachment_sprite/%s.png" % v)
	set_tooltip()


func set_tooltip():
	if attachment == "remove_attachment":
		content = str("REMOVE")
	else:

		var a_name: String = tr(attachment.to_upper())

		var a_data: Array = Game.weapon_current_stats.attachment_data[attachment]
		var current_level = a_data[0]
		var max_level = a_data[1]
		var a_level: String = tr("LEVEL") + ": " + str(current_level) + "/" + str(max_level)
		if current_level >= max_level:
			a_level += " (MAX)"


		var a_description: String = ""
		match attachment:
			"extended_mag":
				a_description = tr("MAGAZINE_SIZE") + "+10"
			"extended_tube":
				a_description = tr("MAGAZINE_SIZE") + "+3"
			"speed_loader":
				a_description = tr("SPEEDLOADER_DESC")
			"quick_mag":
				a_description = tr("RELOAD_TIME") + "-50%"
			"extended_sniper_mag":
				a_description = tr("MAGAZINE_SIZE") + "+5\n" + tr("RELOAD_TIME") + "+50%"
			"penetrator_round":
				a_description = tr("MUZZLE_VELOCITY") + "+15%\n" + tr("PENETRATION") + "+1\n" + tr("DAMAGE") + "-25%"
			"heavy_round":
				a_description = tr("KNOCKBACK") + "+50%/100%"
			"AP_core_round":
				a_description = tr("MUZZLE_VELOCITY") + "+15%/30%\n" + tr("PENETRATION") + "+1/+2\n" + tr("DAMAGE") + "-10%/20%"
			"dense_pellet_load":
				a_description = tr("KNOCKBACK") + "+50%/100%/150%/200%"
			"split_shot_module":
				a_description = tr("BULLET_SPLIT") + "+1/+2"


			"precision_optics":
				a_description = tr("CRITICAL_RATE") + "+5%/10%/15%/20%"
			"vertical_grip":
				a_description = tr("RECOIL_STRENGTH") + "-15%/30%/45%/60%"
			"rapid_trigger":
				a_description = tr("FIRE_RATE") + "+20%/40%"
			"auto_burst_unit":
				a_description = tr("FIRE_RATE") + "+15%/30%/45%/60%"
			"pump_accelerator":
				a_description = tr("FIRE_RATE") + "+15%/30%"
			"shard_core_enhancer":
				a_description = tr("CRITICAL_RATE") + "+5%/10%/15%/20%"
			"high_impact_filler":
				a_description = tr("RANGE") + "+25%/50%"
			"cluster_core":
				a_description = tr("TIMES") + "+1/+2"

		var colored_desc: = color_by_level(a_description, current_level)
		content = "[color=yellow]" + a_name + "[/color]\n" + a_level + "\n" + colored_desc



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



func _on_button_pressed() -> void :
	attachment_changed.emit(attachment)



func _on_button_mouse_entered() -> void :
	tip = tip_tscn.instantiate()
	tip.set_mouse_tip(content)
	add_child(tip)
	tip.show()


func _on_button_mouse_exited() -> void :
	if tip:
		tip.hide()
		tip.queue_free()
