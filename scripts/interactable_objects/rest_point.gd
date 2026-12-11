extends Interactable



@onready var player_sprite: Sprite2D = $Sprite2D
@onready var lili1_sprite: Sprite2D = $Sprite2D2
@onready var lili2_sprite: Sprite2D = $Sprite2D3

@onready var player: Player = $"../../Player"

func _ready() -> void :
	Game.event_bus.sleep_to_save.connect(_middle)
	options = []
	if Game.in_gallary_mode:
		options.append("LEAVE_SAFE_HOUSE")
	else:
		options.append("SLEEP_SAVE")


func interact(option_id: String) -> void :
	if option_id == "SLEEP_SAVE":
		Game.pause = true
		player_sprite.show()
		player.sprite_2d.hide()
		player.char_shadow.hide()
		Game.animation_player.stop()
		Game.animation_player.play("save_game")
	elif option_id == "LEAVE_SAFE_HOUSE":
		Game.change_scene("res://scenes/title.tscn", 0.1)



func _middle():
	Game.save_game()
	Game.pause = false
	player_sprite.hide()
	player.sprite_2d.show()
	player.char_shadow.show()
	SoundManager.play_sfx("SaveSuccess")

func hide_all():
	player_sprite.hide()
	lili1_sprite.hide()
	lili2_sprite.hide()
