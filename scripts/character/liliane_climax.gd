extends AnimatedSprite2D

func _ready() -> void :
	await get_tree().create_timer(3.0, false).timeout
	play()
