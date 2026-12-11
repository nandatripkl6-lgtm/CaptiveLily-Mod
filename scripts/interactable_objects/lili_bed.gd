extends Interactable

@onready var lili: Sprite2D = $Lili
@onready var liliane_climax: AnimatedSprite2D = $"../../LilianeClimax"



func _init() -> void :
	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(1, true)


func _ready() -> void :
	if Game.current_chapter == 1 and Game.current_level == 4:
		if not Game.dialogue_manager.has_seen("1-4-Lili2"):
			set_lili_sprite("lay")
		else:
			set_lili_sprite("sit")
	if Game.current_chapter == 2 and Game.current_level == 2:
		set_lili_sprite("sit")
	if Game.current_chapter == 3 and Game.current_level in [6, 5, 3]:
		if Game.dialogue_manager.has_seen("3-3-Lili"):
			set_lili_sprite("climax")
		else:
			set_lili_sprite("liliane")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func interact(option_id: String) -> void :
	if Game.current_chapter == 1 and Game.current_level == 4:
		if not Game.dialogue_manager.has_seen("1-4-Lili1"):
			Dialogic.start("chapter1", "1-4-Lili1")
			Game.is_in_story = true
			Game.dialogue_manager.mark_seen("1-4-Lili1")
		elif Game.dialogue_manager.has_seen("1-4-Lili1") and not Game.dialogue_manager.has_seen("1-4-Sui"):
			Dialogic.start("notice", "1-4-1")
			Game.is_in_story = true
		elif Game.dialogue_manager.has_seen("1-4-Sui") and not Game.dialogue_manager.has_seen("1-4-Lili2"):
			Dialogic.start("chapter1", "1-4-Lili2")
			Game.is_in_story = true
			Game.dialogue_manager.mark_seen("1-4-Lili2")
		elif Game.dialogue_manager.has_seen("1-4-Lili2"):
			Dialogic.start("notice", "1-4-2")
			Game.is_in_story = true
	if Game.current_chapter == 2 and Game.current_level == 2:
		Dialogic.start("notice", "1-4-2")
		Game.is_in_story = true
	if Game.current_chapter == 3 and Game.current_level == 6:
		if not Game.dialogue_manager.has_seen("3-6-Lili"):
			Dialogic.start("chapter3", "3-6-Lili")
			Game.dialogue_manager.mark_seen("3-6-Lili")
			Game.is_in_story = true
		else:
			Dialogic.start("notice", "1-4-2")
			Game.is_in_story = true
	if Game.current_chapter == 3 and Game.current_level == 5:
		if not Game.dialogue_manager.has_seen("3-5-Lili2") and Game.dialogue_manager.has_seen("3-5-Lili1"):
			Dialogic.start("chapter3", "3-5-Lili2")
			Game.dialogue_manager.mark_seen("3-5-Lili2")
			Game.is_in_story = true
		else:
			Dialogic.start("notice", "1-4-2")
			Game.is_in_story = true
	if Game.current_chapter == 3 and Game.current_level == 3:
		if Game.dialogue_manager.has_seen("3-3-Evelyn") and not Game.dialogue_manager.has_seen("3-3-Lili"):
			Dialogic.start("chapter3", "3-3-Lili")
			Game.dialogue_manager.mark_seen("3-3-Lili")
			Game.is_in_story = true
		else:
			Dialogic.start("notice", "1-4-2")
			Game.is_in_story = true

func set_lili_sprite(v: String):
	match v:
		"lay":
			lili.texture = load("res://characters/maou1sprite/heroin_bed.png")
			lili.position = Vector2(-91, 41)
			liliane_climax.hide()
		"sit":
			lili.texture = load("res://characters/maou1sprite/heroin_bed_sit.png")
			lili.position = Vector2(-108, 29)
			liliane_climax.hide()
		"liliane":
			lili.texture = load("res://characters/boxsit/maou3_sit.png")
			lili.position = Vector2(-67, 41)
			liliane_climax.hide()
		"climax":
			lili.texture = null
			liliane_climax.show()
			liliane_climax.play()
