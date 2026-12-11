extends AnimatedSprite2D

var is_cri: = false
var is_big: = false

func _ready() -> void :
	if is_cri:
		play("large")
	elif is_big:
		play("middle")
	else:
		play("small")



func _on_animation_finished() -> void :
	queue_free()
