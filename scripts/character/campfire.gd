extends Interactable

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var exclamation_mark: AnimatedSprite2D = $ExclamationMark
@onready var lili_1: Sprite2D = $Lili1
@onready var lili_2: Sprite2D = $Lili2
@onready var lili_3: Sprite2D = $Lili3
@onready var evelyn: Sprite2D = $Evelyn


var next_dialogue: = ""

func _ready() -> void :
	options = []
	Game.dialogue_manager.set_dialogue.connect(_set_dialogue)
	if Game.in_gallary_mode:
		$Lili3.show()
		$Evelyn.show()

func interact(option_id: String) -> void :
	match option_id:
		"TALK":
			if Game.in_gallary_mode:
				Config.ini_set_save_info("EvelynChat", true)
				Dialogic.start("gallary", "Evelyn")
				Game.is_in_story = true
				_set_options()
				return
			var chap: String = "chapter" + str(Game.current_chapter)
			Dialogic.start(chap, next_dialogue)
			Game.is_in_story = true
			Game.dialogue_manager.mark_seen(next_dialogue)
			next_dialogue = ""
			_set_options()
		"DEPART":



			if Game.is_endless_mode:
				Game.resume_endless_from_shop()
				return
			if is_level_clear():
				$"../../UI".show_goto_battle_panel()
			else:
				Dialogic.start("notice", "not_prepared")
				Game.is_in_story = true
		"RECOLLECTION":
			Game.UI.show_recollection_panel("Campfire")



func _set_dialogue():
	if Game.in_gallary_mode:
		_set_options()
		return
	match Game.current_chapter:
		1:
			if Game.is_dead_back:
				lili_1.show()
				next_dialogue = ""
			else:
				match Game.current_level:
					7:
						lili_1.show()
						if not Game.dialogue_manager.has_seen("1-7-Lili"):
							next_dialogue = "1-7-Lili"
						else:
							next_dialogue = ""
					6:
						lili_1.show()
						if not Game.dialogue_manager.has_seen("1-6-Lili"):
							next_dialogue = "1-6-Lili"
						else:
							next_dialogue = ""
					5:
						lili_1.show()
						if not Game.dialogue_manager.has_seen("1-5-Lili"):
							next_dialogue = "1-5-Lili"
						else:
							next_dialogue = ""
					3:
						lili_1.show()
						if not Game.dialogue_manager.has_seen("1-3-Lili"):
							next_dialogue = "1-3-Lili"
						else:
							next_dialogue = ""
		2:
			if Game.is_dead_back:
				lili_2.show()
				next_dialogue = ""
			else:
				match Game.current_level:
					7:
						lili_2.show()
						if not Game.dialogue_manager.has_seen("2-7-Lili"):
							next_dialogue = "2-7-Lili"
						else:
							next_dialogue = ""
					6:
						lili_2.show()
						if not Game.dialogue_manager.has_seen("2-6-Lili"):
							next_dialogue = "2-6-Lili"
						else:
							next_dialogue = ""
					5:
						lili_2.show()
						if not Game.dialogue_manager.has_seen("2-5-Lili"):
							next_dialogue = "2-5-Lili"
						else:
							next_dialogue = ""
					4:
						lili_2.show()
						if not Game.dialogue_manager.has_seen("2-4-Lili"):
							next_dialogue = "2-4-Lili"
						else:
							next_dialogue = ""
					3:
						lili_2.show()
						if not Game.dialogue_manager.has_seen("2-3-Lili") and Game.dialogue_manager.has_seen("2-3-Val1"):
							next_dialogue = "2-3-Lili"
						else:
							next_dialogue = ""
					2:
						if not Game.dialogue_manager.has_seen("2-2-Lili1"):
							lili_2.show()
							next_dialogue = "2-2-Lili1"
						else:
							lili_2.hide()
							next_dialogue = ""
					1:
						lili_2.show()
						if not Game.dialogue_manager.has_seen("2-1-Lili"):
							next_dialogue = "2-1-Lili"
						else:
							next_dialogue = ""
		3:
			if Game.is_dead_back:
				lili_3.show()
				next_dialogue = ""
			else:
				match Game.current_level:
					7:
						lili_3.show()
						if not Game.dialogue_manager.has_seen("3-7-Lili"):
							next_dialogue = "3-7-Lili"
						else:
							next_dialogue = ""
					5:
						if not Game.dialogue_manager.has_seen("3-5-Lili1"):
							lili_3.show()
							evelyn.show()
							next_dialogue = "3-5-Lili1"
						else:
							next_dialogue = ""
					4:
						lili_3.show()
						if not Game.dialogue_manager.has_seen("3-4-Lili"):
							evelyn.show()
							next_dialogue = "3-4-Lili"
						else:
							next_dialogue = ""
					2:
						lili_3.show()
						if not Game.dialogue_manager.has_seen("3-2-Lili"):
							evelyn.show()
							next_dialogue = "3-2-Lili"
						else:
							next_dialogue = ""
					1:
						lili_3.show()
						if not Game.dialogue_manager.has_seen("3-1-Lili"):
							next_dialogue = "3-1-Lili"
						else:
							next_dialogue = ""
		4:
			if Game.is_dead_back:
				lili_1.show()
				next_dialogue = ""
			else:
				match Game.current_level:
					3:
						lili_1.show()
						if not Game.dialogue_manager.has_seen("4-3-Lili"):
							next_dialogue = "4-3-Lili"
						else:
							next_dialogue = ""
	_set_options()


func is_level_clear() -> bool:
	match Game.current_chapter:
		1:
			match Game.current_level:
				7:
					var ids: Array[StringName] = [&"1-7-Sui1", &"1-7-Sui2", &"1-7-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				6:
					var ids: Array[StringName] = [&"1-6-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				5:
					var ids: Array[StringName] = [&"1-5-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				4:
					var ids: Array[StringName] = [&"1-4-Lili2"]
					return Game.dialogue_manager.has_seen_all(ids)
				3:
					var ids: Array[StringName] = [&"1-3-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				_:
					return true

		2:
			match Game.current_level:
				7:
					var ids: Array[StringName] = [&"2-7-Sui2", &"2-7-Noa", &"2-7-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				6:
					var ids: Array[StringName] = [&"2-6-Sui", &"2-6-Noa1", &"2-6-Lili", &"2-6-Val"]
					return Game.dialogue_manager.has_seen_all(ids)
				5:
					var ids: Array[StringName] = [&"2-5-Sui", &"2-5-Val", &"2-5-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				4:
					var ids: Array[StringName] = [&"2-4-Sui", &"2-4-Noa", &"2-4-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				3:
					var ids: Array[StringName] = [&"2-3-Sui", &"2-3-Val1", &"2-3-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				2:
					var ids: Array[StringName] = [&"2-2-Noa1", &"2-2-Lili1"]
					return Game.dialogue_manager.has_seen_all(ids)
				1:
					var ids: Array[StringName] = [&"2-1-Sui1", &"2-1-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				_:
					return true
		3:
			match Game.current_level:
				7:
					var ids: Array[StringName] = [&"3-7-Sui2", &"3-7-Evelyn", &"3-7-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				6:
					var ids: Array[StringName] = [&"3-6-Sui", &"3-6-Evelyn", &"3-6-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				5:
					var ids: Array[StringName] = [&"3-5-Sui", &"3-5-Lili2"]
					return Game.dialogue_manager.has_seen_all(ids)
				4:
					var ids: Array[StringName] = [&"3-4-Sui", &"3-4-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				3:
					var ids: Array[StringName] = [&"3-3-Sui1", &"3-3-Lili", &"3-3-Evelyn"]
					return Game.dialogue_manager.has_seen_all(ids)
				2:
					var ids: Array[StringName] = [&"3-2-Sui", &"3-2-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				1:
					var ids: Array[StringName] = [&"3-1-Sui", &"3-1-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				_:
					return true
		4:
			match Game.current_level:
				3:
					var ids: Array[StringName] = [&"4-3-Lili"]
					return Game.dialogue_manager.has_seen_all(ids)
				_:
					return true
		_:
			return true


func _set_options() -> void :
	options = []
	if Game.is_endless_mode:
		exclamation_mark.show()
		options.append("DEPART")
		_refresh_interaction()
		return
	if Game.in_gallary_mode:
		var gallary_chat = Config.load_save_info()
		if gallary_chat["EvelynChat"] == false:
			options.append("TALK")
			exclamation_mark.show()
		else:
			options.append("RECOLLECTION")
			exclamation_mark.hide()
		_refresh_interaction()
		return


	if next_dialogue != "":
		options.append("TALK")
		exclamation_mark.show()
	else:
		exclamation_mark.hide()
	options.append("DEPART")
	_refresh_interaction()

func _refresh_interaction():
	monitoring = false
	await get_tree().physics_frame
	monitoring = true
