extends Interactable

signal shop

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var exclamation_mark: AnimatedSprite2D = $ExclamationMark
@onready var animated_sprite_2d_2: AnimatedSprite2D = $AnimatedSprite2D2


var next_dialogue: = ""

func _ready() -> void :
	if Game.current_chapter == 2 and Game.current_level == 2:
		animated_sprite_2d_2.show()
		animated_sprite_2d_2.animation_finished.connect(_on_animated_sprite_2d_2_animation_finished)
	else:
		animated_sprite_2d.show()
		animated_sprite_2d.animation_finished.connect(_on_animated_sprite_2d_animation_finished)
	Game.dialogue_manager.set_dialogue.connect(_set_dialogue)
	options = []



func interact(option_id: String) -> void :
	match option_id:
		"TALK":
			if Game.in_gallary_mode:
				Config.ini_set_save_info("SuiChat", true)
				Dialogic.start("gallary", "Sui")
				Game.is_in_story = true
				_set_options()
				return
			var chap: String = "chapter" + str(Game.current_chapter)
			Dialogic.start(chap, next_dialogue)
			Game.is_in_story = true
			Game.dialogue_manager.mark_seen(next_dialogue)

			next_dialogue = ""
			_set_options()
		"SHOP":
			shop.emit()
		"ENDLESS_SHOP":
			shop.emit()
		"ENDLESS_EQUIP_ADDON":
			Game.event_bus.open_box_prop.emit(true)
		"ENDLESS_NEXT_WAVE":
			Game.resume_endless_from_shop()
		"HEAL":
			if Game.current_level == 2:
				if not Game.dialogue_manager.has_seen("2-heal-Noa"):
					Dialogic.start("chapter2", "2-heal-Noa")
					Game.is_in_story = true
					Game.dialogue_manager.mark_seen("2-heal-Noa")
				else:
					Game.player_stats.full_heal()
					Game.effect_manager.spawn_heal_effect()
			else:
				var item_get_info = load("res://scenes/item_get_info.tscn").instantiate()
				item_get_info.item = "holy_water"
				get_tree().current_scene.add_child(item_get_info)
			_set_options()
		"REFILL_AMMO":
			shop.emit()
		"RECOLLECTION":
			Game.UI.show_recollection_panel("Sui")


func _on_animated_sprite_2d_animation_finished() -> void :
	var wait_time = randf_range(8.0, 12.0)
	await get_tree().create_timer(wait_time, false).timeout
	animated_sprite_2d.play("default")


func _set_dialogue():
	if Game.in_gallary_mode:
		_set_options()
		return
	match Game.current_chapter:
		1:
			if Game.is_dead_back:
				if not Game.dialogue_manager.has_seen("1-death-Sui"):
					next_dialogue = "1-death-Sui"
				else:
					next_dialogue = ""
			else:
				match Game.current_level:
					7:
						if Game.dialogue_manager.has_seen("1-7-Sui1") and not Game.dialogue_manager.has_seen("1-7-Sui2"):
							next_dialogue = "1-7-Sui2"
						else:
							next_dialogue = ""
					6:
						if not Game.dialogue_manager.has_seen("1-6-Sui"):
							next_dialogue = "1-6-Sui"
						else:
							next_dialogue = ""
					5:
						if not Game.dialogue_manager.has_seen("1-5-Sui"):
							next_dialogue = "1-5-Sui"
						else:
							next_dialogue = ""
					4:
						if not Game.dialogue_manager.has_seen("1-4-Sui") and Game.dialogue_manager.has_seen("1-4-Lili1"):
							next_dialogue = "1-4-Sui"
						else:
							next_dialogue = ""
					3:
						if not Game.dialogue_manager.has_seen("1-3-Sui"):
							next_dialogue = "1-3-Sui"
						else:
							next_dialogue = ""
		2:
			if Game.is_dead_back:
				if not Game.dialogue_manager.has_seen("2-heal-Sui") and Game.current_level in [5, 3, 1]:
					next_dialogue = "2-heal-Sui"
				else:
					next_dialogue = ""

			else:
				match Game.current_level:
					7:
						if Game.dialogue_manager.has_seen("2-7-Sui1") and not Game.dialogue_manager.has_seen("2-7-Sui2"):
							next_dialogue = "2-7-Sui2"
						else:
							next_dialogue = ""
					6:
						if not Game.dialogue_manager.has_seen("2-6-Sui"):
							next_dialogue = "2-6-Sui"
						else:
							next_dialogue = ""
					5:
						if not Game.dialogue_manager.has_seen("2-5-Sui"):
							next_dialogue = "2-5-Sui"
						else:
							next_dialogue = ""
					4:
						if not Game.dialogue_manager.has_seen("2-4-Sui"):
							next_dialogue = "2-4-Sui"
						else:
							next_dialogue = ""
					3:
						if not Game.dialogue_manager.has_seen("2-3-Sui"):
							next_dialogue = "2-3-Sui"
						else:
							next_dialogue = ""
					2:
						if not Game.dialogue_manager.has_seen("2-2-Noa1"):
							next_dialogue = "2-2-Noa1"
						else:
							next_dialogue = ""
					1:
						if not Game.dialogue_manager.has_seen("2-1-Sui1"):
							next_dialogue = "2-1-Sui1"
						elif Game.dialogue_manager.has_seen("2-1-Sui1") and not Game.dialogue_manager.has_seen("2-1-Sui2"):
							next_dialogue = "2-1-Sui2"
						else:
							next_dialogue = ""
		3:
			if Game.is_dead_back:
				if Game.dialogue_manager.has_seen("3-boss2") and Game.current_level == 1 and not Game.dialogue_manager.has_seen("3-0-Sui"):
					next_dialogue = "3-0-Sui"
				else:
					next_dialogue = ""
			else:
				match Game.current_level:
					7:
						if Game.dialogue_manager.has_seen("3-7-Sui1") and not Game.dialogue_manager.has_seen("3-7-Sui2"):
							next_dialogue = "3-7-Sui2"
						else:
							next_dialogue = ""
					6:
						if not Game.dialogue_manager.has_seen("3-6-Sui"):
							next_dialogue = "3-6-Sui"
						else:
							next_dialogue = ""
					5:
						if not Game.dialogue_manager.has_seen("3-5-Sui"):
							next_dialogue = "3-5-Sui"
						else:
							next_dialogue = ""
					4:
						if not Game.dialogue_manager.has_seen("3-4-Sui"):
							next_dialogue = "3-4-Sui"
						else:
							next_dialogue = ""
					3:
						if not Game.dialogue_manager.has_seen("3-3-Sui1"):
							next_dialogue = "3-3-Sui1"
						elif Game.dialogue_manager.has_seen("3-3-Sui1") and not Game.dialogue_manager.has_seen("3-3-Sui2"):
							next_dialogue = "3-3-Sui2"
						else:
							next_dialogue = ""
					2:
						if not Game.dialogue_manager.has_seen("3-2-Sui"):
							next_dialogue = "3-2-Sui"
						else:
							next_dialogue = ""
					1:
						if not Game.dialogue_manager.has_seen("3-1-Sui"):
							next_dialogue = "3-1-Sui"
						else:
							next_dialogue = ""
		4:
			pass
	_set_options()


func _set_options() -> void :
	options = []
	if Game.is_endless_mode:
		exclamation_mark.show()
		options = ["ENDLESS_SHOP", "ENDLESS_EQUIP_ADDON"]
		_refresh_interaction()
		return
	if Game.in_gallary_mode:
		exclamation_mark.hide()
		var gallary_chat = Config.load_save_info()
		if gallary_chat["NoaChat"] and not gallary_chat["SuiChat"]:
			options.append("TALK")
			exclamation_mark.show()
		elif gallary_chat["SuiChat"]:
			options.append("RECOLLECTION")
		_refresh_interaction()
		return


	if next_dialogue != "":
		options.append("TALK")
		exclamation_mark.show()
	else:
		exclamation_mark.hide()

	if Game.current_chapter != 3 and Game.dialogue_manager.has_seen("1-7-Sui2"):

		if not (Game.current_chapter == 2 and Game.current_level == 2):
			options.append("SHOP")

		elif Game.dialogue_manager.has_seen("2-2-Noa1"):
			options.append("SHOP")

	elif Game.current_chapter == 3 and Game.dialogue_manager.has_seen("3-7-Sui2"):
		options.append("REFILL_AMMO")

	if Game.current_chapter == 2 and not Game.player_stats.is_full_heal():

		if Game.current_level == 2:
			options.append("HEAL")

		elif Game.is_dead_back:

			if Game.dialogue_manager.has_seen("2-heal-Sui") and Game.current_level in [5, 3, 1]:
				options.append("HEAL")


	_refresh_interaction()

func _refresh_interaction():
	monitoring = false
	await get_tree().physics_frame
	monitoring = true


func _on_animated_sprite_2d_2_animation_finished() -> void :
	var wait_time = randf_range(8.0, 12.0)
	await get_tree().create_timer(wait_time, false).timeout
	animated_sprite_2d_2.play("default")
