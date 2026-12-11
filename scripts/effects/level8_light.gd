extends DirectionalLight2D

func _ready() -> void :
	energy = Game.current_level * 0.05 + 0.15
