extends PointLight2D

func _ready() -> void :
	if get_tree().current_scene.name == "Level8":
		energy = 0.25 + Game.current_level * 0.05
	else:
		energy = 0.7
