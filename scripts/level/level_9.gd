extends Level

@onready var animation_player: AnimationPlayer = $Cutscene / AnimationPlayer

func _ready() -> void :
	super ()
	SoundManager.play_bgm(null)
	Game.current_level = 9



	if Game.current_chapter == 3 and Game.dialogue_manager.has_seen("3-boss2") and Game.is_dead_back:
		player.global_position = Vector2(-453, -359)
		player.sprite_2d.flip_h = true
		player.weapon_manager.hide()
		$Room / StoryChar.show()
		$CinemaCamera.priority = 2
		Game.is_in_story = true
		Dialogic.start("chapter3", "3-0-Lili2")
		return
	if Game.current_chapter == 4 and Game.dialogue_manager.has_seen("4-boss-2"):
		$Room / EndGameChar.show()
		player.global_position = Vector2(-363, -304)
		player.sprite_2d.flip_h = true
		player.weapon_manager.hide()
		Game.is_in_story = true
		Dialogic.start("chapter4", "4-0-Lili2")
		return

	Game.is_dead_back = false


	$Room / Gear.open_the_door.connect(_open_the_door)

	$Decoration / ChainedHeroin.touch_chained_heroin.connect(_story_touch_chained_heroin)
	match Game.current_chapter:
		1:

			player.sprite_2d.hide()
			var fake_player = preload("res://characters/fake_player.tscn").instantiate()
			player.global_position = Vector2(-306, -323)
			fake_player.global_position = Vector2(-306, -360)
			add_child(fake_player)

			$CinemaCamera.priority = 2

			Game.is_in_story = true

			animation_player.play("start_game")

			await animation_player.animation_finished
			Dialogic.start("chapter1", "1-9-start")
		2:

			player.sprite_2d.hide()
			player.weapon_manager.hide()
			var fake_player = preload("res://characters/fake_player.tscn").instantiate()
			player.global_position = Vector2(-336, -68)
			fake_player.global_position = Vector2(-336, -105)
			add_child(fake_player)

			$CinemaCamera.priority = 2
			Game.is_in_story = true
			Dialogic.start("chapter2", "2-9-start")
		3:
			$Decoration / Torch2.is_light = true
			var objs = get_tree().get_nodes_in_group("HideObject")
			for obj in objs:
				obj.queue_free()
			player.sprite_2d.hide()
			player.weapon_manager.hide()
			var fake_player = preload("res://characters/fake_player.tscn").instantiate()
			player.global_position = Vector2(-336, -68)
			fake_player.global_position = Vector2(-336, -105)
			add_child(fake_player)

			$CinemaCamera.priority = 2
			await $CinemaCamera.tween_completed
			Game.is_in_story = true
			Dialogic.start("chapter3", "3-9-start")
		4:
			player.sprite_2d.hide()
			player.weapon_manager.hide()
			var fake_player = preload("res://characters/fake_player.tscn").instantiate()
			player.global_position = Vector2(-336, -68)
			fake_player.global_position = Vector2(-336, -105)
			add_child(fake_player)

			$CinemaCamera.priority = 2
			await $CinemaCamera.tween_completed
			Game.is_in_story = true
			Dialogic.start("chapter4", "4-9-start")




func _open_the_door():
	$Room / ControlableGate.open_the_door()


func _story_touch_chained_heroin():
	$CinemaCamera.priority = 2
	Game.is_in_story = true
	await $CinemaCamera.tween_completed
	if Game.current_chapter == 1:
		$Decoration / ChainedHeroin.stage(2)
		Dialogic.start("chapter1", "1-9-Lili")
	elif Game.current_chapter == 2:
		$Decoration / ChainedHeroin.stage(2)
		Dialogic.start("chapter2", "2-9-Lili")
	elif Game.current_chapter == 3:
		Dialogic.start("chapter3", "3-9-Lili")
	elif Game.current_chapter == 4:
		Dialogic.start("chapter4", "4-9-Lili")




func _on_dialogic_signal(argument: String):
	match argument:

		"light":
			var tween = get_tree().create_tween()
			tween.tween_property($DirectionalLight2D, "energy", 0.9, 1).from(3.0)

		"light2":
			$Room / StoryChar.show()
			var tween = get_tree().create_tween()
			tween.tween_property($DirectionalLight2D, "energy", 0.9, 1).from(3.0)
		"light3":
			$Room / EndGameChar.show()
			var tween = get_tree().create_tween()
			tween.tween_property($DirectionalLight2D, "energy", 0.9, 1).from(3.0)
		"start_finish":
			var fake = get_node("FakePlayer") as AnimatedSprite2D
			fake.play("default")
			await fake.animation_finished
			player.sprite_2d.show()
			player.weapon_manager.show()
			fake.queue_free()
			$CinemaCamera.priority = 0
			Game.is_in_story = false
			if Game.current_chapter == 2:
				var item_get_info = load("res://scenes/item_get_info.tscn").instantiate()
				item_get_info.item = "body_of_plunder"
				add_child(item_get_info)

		"break_chain":
			if Game.current_chapter == 3:
				$Decoration / MaouIdle.show()
				$Decoration / MaouIdle.flip_h = true if player.global_position.x > -432 else false
			else:
				var maou = load("res://characters/Maou.tscn")
				var maou_inst = maou.instantiate()
				maou_inst.global_position = Vector2(-435, 430)
				add_child(maou_inst)
			$Decoration / ChainedHeroin.stage(3)
			SoundManager.play_sfx("Chain")
			$Room / Gear.monitorable = true
			$Room / Gear.monitoring = true
		"touch_heroin_finish":

			if Game.current_chapter == 4:
				var teleport = load("res://items/teleport.tscn").instantiate()
				teleport.global_position = player.sprite_2d.global_position
				get_tree().current_scene.get_node("Effects").add_child(teleport)
				player.sprite_2d.hide()
				player.weapon_manager.hide()
				await get_tree().create_timer(1.0).timeout
				Game.is_in_story = false
				Game.current_level = 3
				Game.change_scene("res://scenes/saferoom.tscn", 3.0)
				return

			$CinemaCamera.priority = 0
			Game.is_in_story = false
		"chapter3_end":
			SoundManager.play_sfx("PendantShining")
			var shine = load("res://effects/pendant_shine.tscn").instantiate()
			shine.global_position = player.sprite_2d.global_position
			get_tree().current_scene.get_node("Effects").add_child(shine)
		"player_get_transparent2":
			var tween = get_tree().create_tween()
			tween.tween_property(player.sprite_2d, "self_modulate:a", 0.3, 2.0)
		"game_end":

			Config.ini_set_save_info("IsGameCleared", true)

			Game.back_to_title()
		"tLiliane_teleport":
			var teleport = load("res://items/teleport.tscn").instantiate()
			teleport.global_position = $Decoration / MaouIdle.global_position
			get_tree().current_scene.get_node("Effects").add_child(teleport)
			$Decoration / MaouIdle.hide()



func play_start_sfx():
	SoundManager.play_sfx("StartCutin")


func _on_teleporter_body_entered(body: Node2D) -> void :
	Game.current_level = 8


func voice(number: int):
	match number:
		1:
			SoundManager.play_sfx("E198Echo")
		2:
			SoundManager.play_sfx("E199Echo")
		3:
			SoundManager.play_sfx("E200Echo")
