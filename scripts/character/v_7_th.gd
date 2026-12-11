extends Interactable

@onready var exclamation_mark: AnimatedSprite2D = $ExclamationMark


func _init() -> void :
	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(1, true)


func _ready() -> void :
	if Game.in_gallary_mode:
		show()
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)
		Game.dialogue_manager.set_dialogue.connect(_set_dialogue)
		options = []
	else:
		queue_free()



func interact(option_id: String) -> void :
	match option_id:
		"TALK":
			Config.ini_set_save_info("V7thChat", true)
			Dialogic.start("gallary", "V7th")
			Game.is_in_story = true
			_set_options()
		"RECOLLECTION":
			Game.UI.show_recollection_panel("V7th")


func _set_dialogue():
	if Game.in_gallary_mode:
		_set_options()



func _set_options() -> void :
	options = []
	if Game.in_gallary_mode:
		var gallary_chat = Config.load_save_info()
		if gallary_chat["V7thChat"] == false:
			options.append("TALK")
			exclamation_mark.show()
		else:
			options.append("RECOLLECTION")
			exclamation_mark.hide()
		_refresh_interaction()


func _refresh_interaction():
	monitoring = false
	await get_tree().physics_frame
	monitoring = true
