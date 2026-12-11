extends Sprite2D

func _ready() -> void :
	var tex_size: Vector2 = texture.get_size()
	var target_size: = Vector2(24, 24)
	var scale_factor: = target_size / tex_size
	scale = scale_factor

	await get_tree().create_timer(1.0).timeout
	var tween = get_tree().create_tween()
	tween.tween_property(self, "position", Vector2.UP * 115, 0.4)
	tween.parallel().tween_property(self, "modulate:a", 0, 0.4)
	tween.tween_callback(queue_free)
