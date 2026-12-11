extends Sprite2D

func _ready() -> void :
	if Game.current_chapter == 3:
		texture = load("res://resources/saferoom/WareHouseProps2.png")
