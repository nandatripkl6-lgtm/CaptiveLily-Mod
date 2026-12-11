extends Interactable

@onready var exclamation_mark: AnimatedSprite2D = $ExclamationMark

var next_dialogue: = ""

func _init() -> void :
	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(1, true)


func _ready() -> void :
	if noa_appear():
		show()
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)
		Game.dialogue_manager.set_dialogue.connect(_set_dialogue)
		options = []
	else:
		queue_free()


func noa_appear() -> bool:
	if Game.is_endless_mode:
		return true
	if Game.in_gallary_mode:
		return true
	if Game.current_chapter == 2 and Game.current_level in [7, 6, 4]:
		return true
	else:
		return false


func interact(option_id: String) -> void :
	match option_id:
		"TALK":
			if Game.in_gallary_mode:
				Config.ini_set_save_info("NoaChat", true)
				Dialogic.start("gallary", "Noa")
				Game.is_in_story = true
				_set_options()
				return
			var chap: String = "chapter" + str(Game.current_chapter)
			Dialogic.start(chap, next_dialogue)
			Game.is_in_story = true
			Game.dialogue_manager.mark_seen(next_dialogue)

			next_dialogue = ""
			_set_options()
		"HEAL":
			if Game.player_stats.is_full_heal():
				Game.is_in_story = true
				Dialogic.start("chapter2", "noa_heal_no")
				Game.dialogue_manager.mark_seen("noa_heal_no")
				_set_options()
			else:

				if not Game.dialogue_manager.has_seen("noa_heal_yes"):
					Game.is_in_story = true
					Dialogic.start("chapter2", "noa_heal_yes")
					Game.dialogue_manager.mark_seen("noa_heal_yes")
					_set_options()
				else:
					Game.player_stats.full_heal()
					Game.effect_manager.spawn_heal_effect()
					_set_options()
		"BLESSING":
			var scene = get_tree().current_scene
			if scene != null and scene.has_method("show_noa_blessing_panel"):
				scene.call("show_noa_blessing_panel")
		"RECOLLECTION":
			Game.UI.show_recollection_panel("Noa")


func _set_dialogue():
	if not noa_appear():
		return
	if Game.is_endless_mode:
		next_dialogue = ""
		_set_options()
		return
	if Game.in_gallary_mode:
		_set_options()
		return
	if Game.is_dead_back:
		next_dialogue = ""
	else:
		match Game.current_level:
			7:
				if Game.dialogue_manager.has_seen("2-7-Sui2") and not Game.dialogue_manager.has_seen("2-7-Noa"):
					next_dialogue = "2-7-Noa"
				else:
					next_dialogue = ""
			6:
				if not Game.dialogue_manager.has_seen("2-6-Noa1"):
					next_dialogue = "2-6-Noa1"
				else:
					next_dialogue = ""
			4:
				if not Game.dialogue_manager.has_seen("2-4-Noa"):
					next_dialogue = "2-4-Noa"
				else:
					next_dialogue = ""
	_set_options()


func _set_options() -> void :
	options = []
	if Game.is_endless_mode:
		options.append("BLESSING")
		exclamation_mark.hide()
		_refresh_interaction()
		return
	if Game.in_gallary_mode:
		var gallary_chat = Config.load_save_info()
		if gallary_chat["NoaChat"] == false:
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
	if Game.dialogue_manager.has_seen("2-7-Sui2"):

		if not Game.player_stats.is_full_heal() or not Game.dialogue_manager.has_seen("noa_heal_no"):
			options.append("HEAL")
	_refresh_interaction()


func _refresh_interaction():
	monitoring = false
	await get_tree().physics_frame
	monitoring = true



func _on_animated_sprite_2d_animation_finished() -> void :
	var wait_time = randf_range(4.0, 6.0)
	await get_tree().create_timer(wait_time, false).timeout
	var ran = randf()
	if ran < 0.5:
		$AnimatedSprite2D.play("default")
	else:
		$AnimatedSprite2D.play("ear")
