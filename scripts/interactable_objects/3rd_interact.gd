extends Interactable

func _init() -> void :
	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(1, true)


func interact(option_id: String) -> void :
	match option_id:
		"TALK":
			Game.flag_manager.is_Valette_saved = true
			Game.is_in_story = true
			Dialogic.start("chapter2", "2-boss-save")
		"EXECUTE":
			Game.flag_manager.is_Valette_saved = false
			Game.is_in_story = true
			Dialogic.start("chapter2", "2-boss-kill")
			get_parent().queue_free()



func connect_start():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
