extends Interactable

@onready var exclamation_mark: AnimatedSprite2D = $ExclamationMark

var next_dialogue: = ""

func _init() -> void :
	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(1, true)


func _ready() -> void :
	if valette_appear():
		show()
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)
		Game.dialogue_manager.set_dialogue.connect(_set_dialogue)
		options = []
	else:
		queue_free()



func valette_appear() -> bool:
	if Game.in_gallary_mode:
		return true
	if Game.current_chapter != 2:
		return false
	if Game.is_dead_back:
		return false
	if Game.current_level == 6 and not Game.dialogue_manager.has_seen("2-6-Val"):
		return true
	elif Game.current_level == 5 and not Game.dialogue_manager.has_seen("2-5-Val"):
		return true
	elif Game.current_level == 3 and not Game.dialogue_manager.has_seen("2-3-Val1"):
		return true
	else:
		return false


func interact(option_id: String) -> void :
	match option_id:
		"TALK":
			var chap: String = "chapter" + str(Game.current_chapter)
			Dialogic.start(chap, next_dialogue)
			Game.is_in_story = true
			Game.dialogue_manager.mark_seen(next_dialogue)

			next_dialogue = ""
			_set_options()
		"RECOLLECTION":
			Game.UI.show_recollection_panel("Valette")


func _set_dialogue():
	if not valette_appear():
		return
	if Game.in_gallary_mode:
		_set_options()
		return
	else:
		match Game.current_level:
			6:
				if not Game.dialogue_manager.has_seen("2-6-Val"):
					next_dialogue = "2-6-Val"
				else:
					next_dialogue = ""
			5:
				if not Game.dialogue_manager.has_seen("2-5-Val"):
					next_dialogue = "2-5-Val"
				else:
					next_dialogue = ""
			3:
				if not Game.dialogue_manager.has_seen("2-3-Val1"):
					next_dialogue = "2-3-Val1"
				else:
					next_dialogue = ""
	_set_options()


func _set_options() -> void :
	options = []
	if Game.in_gallary_mode:
		options.append("RECOLLECTION")
		_refresh_interaction()
		return
	if next_dialogue != "":
		options.append("TALK")
		exclamation_mark.show()
	else:
		exclamation_mark.hide()
	_refresh_interaction()


func _refresh_interaction():
	monitoring = false
	await get_tree().physics_frame
	monitoring = true


func _on_animated_sprite_2d_animation_finished() -> void :
	var wait_time = randf_range(8.0, 12.0)
	await get_tree().create_timer(wait_time, false).timeout
	$AnimatedSprite2D.play("default")
