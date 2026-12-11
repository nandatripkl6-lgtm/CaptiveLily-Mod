extends Level

var maou: Maou


func _ready() -> void :
	super ()

	if Game.current_chapter != 3:
		maou = load("res://characters/Maou.tscn").instantiate()
		maou.global_position = Vector2(-52, 598)
		add_child(maou)
	if Game.current_chapter == 4 and Game.current_level != 1:
		SoundManager.play_bgm(load("res://sound/bgm/chp4.ogg"))
	else:
		SoundManager.play_bgm(load("res://sound/bgm/bgm_battleroom.ogg"))
	Dialogic.timeline_ended.connect(_on_timeline_ended)

	if Game.current_chapter == 1:
		if Game.current_level in [8, 3]:
			$Room / Area2D.monitorable = true
			$Room / Area2D.monitoring = true
		if Game.current_level == 6:
			$Room / FightingRoom1 / Boss1BirthAnime.show()
		if Game.current_level == 7:
			$Room / FightingRoom1 / Tutorial3.show()
	if Game.current_chapter == 2:
		if Game.current_level == 8:
			$Room / Area2D.monitorable = true
			$Room / Area2D.monitoring = true
		if Game.current_level == 1:
			$"Room/FightingRoom1/3rdBirth".show()
	if Game.current_chapter == 3:
		if Game.current_level == 8:
			$Room / FightingRoom1 / maou3rd.show()
		if Game.current_level == 1:
			$Room / FightingRoom1 / pre1st.show()
	if Game.current_chapter == 4:
		Game.player_skill.full_recharge_all_skill()
		if Game.current_level == 3:
			$Room / Area2D.monitorable = true
			$Room / Area2D.monitoring = true
		if Game.current_level == 1 and not Game.dialogue_manager.has_seen("4-boss-1"):
			$Room / Area2D.monitorable = true
			$Room / Area2D.monitoring = true



func _on_teleporter_body_entered(body: Node2D) -> void :
	Game.current_level = Game.current_level - 1


func _on_area_2d_body_entered(body: Node2D) -> void :
	$Room / Area2D.set_deferred("monitorable", false)
	$Room / Area2D.set_deferred("monitoring", false)
	Game.is_in_story = true
	if Game.current_chapter == 1:
		if Game.current_level == 8:
			Dialogic.start("chapter1", "1-8-Lili")
		elif Game.current_level == 3:
			Dialogic.start("chapter1", "1-boss1")
	elif Game.current_chapter == 2:
		if Game.current_level == 8:
			Dialogic.start("chapter2", "2-8-Lili")
	elif Game.current_chapter == 4:
		if Game.current_level == 3:
			Dialogic.start("notice", "4-3-battle")
		elif Game.current_level == 1 and not Game.dialogue_manager.has_seen("4-boss-1"):
			Dialogic.start("chapter4", "4-boss-1")
			Game.dialogue_manager.mark_seen("4-boss-1")

func _on_dialogic_signal(argument: String):
	match argument:
		"1-boss-1":


			Game.event_bus.chain_disappear.emit()
			SoundManager.play_bgm(null)
			var boss = get_tree().get_first_node_in_group("7th")
			boss.global_position = maou.global_position + Vector2(150, 0) if maou.global_position.x < 0 else maou.global_position - Vector2(150, 0)
			boss.facing.scale.x = -1 if maou.global_position.x < 0 else 1
			maou.chain_bind_heroine.show()
		"1-boss-2":
			var tween = get_tree().create_tween()
			tween.tween_property($DirectionalLight2D, "energy", 2.0, 5)
		"1-boss-3":
			SoundManager.play_sfx("PendantShining")
			var shine = load("res://effects/pendant_shine.tscn").instantiate()
			shine.global_position = player.global_position + Vector2(0, -15)
			get_tree().current_scene.get_node("Effects").add_child(shine)
		"3rd_ballte_start":
			$Room / FightingRoom1._3rd_start()
		"2-boss-kill":
			SoundManager.play_sfx("pistol_fire")
			await get_tree().create_timer(1.5, false).timeout
			SoundManager.play_sfx("DownToFloor")
			player.global_position = Vector2(40, 37)
			player.sprite_2d.flip_h = true
			player.weapon_manager.hide()
			maou.global_position = Vector2(-40, 37)
		"2-boss-save":
			player.global_position = Vector2(40, 37)
			player.sprite_2d.flip_h = true
			player.weapon_manager.hide()
			maou.global_position = Vector2(-40, 37)

			var boss = get_tree().get_first_node_in_group("3rd")
			boss.change_cloth()
		"2-boss-save-2":
			var item_get_info = load("res://scenes/item_get_info.tscn").instantiate()
			item_get_info.item = "katana"
			get_tree().current_scene.add_child(item_get_info)
			var boss = get_tree().get_first_node_in_group("3rd")
			boss.queue_free()
		"chap2-end":
			SoundManager.play_sfx("PendantShining")
			var shine = load("res://effects/pendant_shine.tscn").instantiate()
			shine.global_position = player.sprite_2d.global_position
			get_tree().current_scene.get_node("Effects").add_child(shine)
		"3-level8":
			$Room / FightingRoom1 / maou3rd / Valkyrie1StIdle.hide()
			player.global_position = Vector2(-49, 234)
			player.sprite_2d.flip_h = false
			player.weapon_manager.hide()
			SoundManager.play_sfx("TimeStop")
		"1st_ballte_start":
			$Room / FightingRoom1._1st_start()
		"1st_ballte_end":
			Game.back_to_saferoom()
		"to_lili_room":
			maou.queue_free()
			Game.back_to_saferoom()
		"tLiliane_teleport":
			var teleport = load("res://items/teleport.tscn").instantiate()
			teleport.global_position = $Room / FightingRoom1 / maou3rd / MaouIdle.global_position
			get_tree().current_scene.get_node("Effects").add_child(teleport)
			$Room / FightingRoom1 / maou3rd.hide()
			player.weapon_manager.show()











func _on_timeline_ended():
	Game.is_in_story = false

func play_7th_appear():
	SoundManager.play_sfx("7ThAppear")
