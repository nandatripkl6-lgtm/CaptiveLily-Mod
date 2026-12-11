extends Interactable


@onready var exclamation_mark: AnimatedSprite2D = $ExclamationMark

var next_dialogue: = ""

func _init() -> void :
	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(1, true)


func _ready() -> void :
	if evelyn_appear():
		show()
		Game.dialogue_manager.set_dialogue.connect(_set_dialogue)
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)
		options = []
	else:
		queue_free()


func evelyn_appear() -> bool:
	var is_evelyn_appear: bool = false
	if Game.current_chapter == 3:
		if Game.is_dead_back:
			is_evelyn_appear = true
		elif Game.current_level == 5 and not Game.dialogue_manager.has_seen("3-5-Lili1"):
			is_evelyn_appear = false
		elif Game.current_level == 4 and not Game.dialogue_manager.has_seen("3-4-Lili"):
			is_evelyn_appear = false
		elif Game.current_level == 2 and not Game.dialogue_manager.has_seen("3-2-Lili"):
			is_evelyn_appear = false
		elif Game.current_level == 1:
			is_evelyn_appear = false
		else:
			is_evelyn_appear = true
	return is_evelyn_appear


func interact(option_id: String) -> void :
	match option_id:
		"TALK":
			var chap: String = "chapter" + str(Game.current_chapter)
			Dialogic.start(chap, next_dialogue)
			Game.is_in_story = true
			Game.dialogue_manager.mark_seen(next_dialogue)

			next_dialogue = ""
			_set_options()
		"HEAL":
			Game.player_stats.full_heal()
			Game.effect_manager.spawn_heal_effect()
			_set_options()


func _set_dialogue():
	if Game.current_chapter != 3:
		return
	if Game.is_dead_back:
		next_dialogue = ""
	else:
		match Game.current_level:
			7:
				if not Game.dialogue_manager.has_seen("3-7-Evelyn"):
					next_dialogue = "3-7-Evelyn"
				else:
					next_dialogue = ""
			6:
				if not Game.dialogue_manager.has_seen("3-6-Evelyn"):
					next_dialogue = "3-6-Evelyn"
				else:
					next_dialogue = ""
			4:
				if not Game.dialogue_manager.has_seen("3-4-Evelyn") and Game.dialogue_manager.has_seen("3-4-Lili"):
					next_dialogue = "3-4-Evelyn"
				else:
					next_dialogue = ""
			3:
				if not Game.dialogue_manager.has_seen("3-3-Evelyn"):
					next_dialogue = "3-3-Evelyn"
				else:
					next_dialogue = ""
	_set_options()


func _set_options() -> void :
	options = []
	if next_dialogue != "":
		options.append("TALK")
		exclamation_mark.show()
	else:
		exclamation_mark.hide()
	if Game.dialogue_manager.has_seen("3-6-Evelyn") and not Game.player_stats.is_full_heal():

		options.append("HEAL")
	_refresh_interaction()


func _refresh_interaction():
	monitoring = false
	await get_tree().physics_frame
	monitoring = true
