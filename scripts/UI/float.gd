extends Node2D

var text: String:
	set(value):
		text = value
		$Label.text = text

var velocity: = Vector2(randf_range(-75, 75), -150)
var gravity: = Vector2(0, 400)

var is_critical: = false

func _ready() -> void :
	if is_critical:
		$Label.modulate = Color(1, 0, 0, 1)
		$Label.scale = Vector2(1.5, 1.5)
	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.parallel().tween_property(self, "scale", Vector2(1, 1), 0.1).from(Vector2(0.4, 0.4))
	tween.tween_property(self, "modulate:a", 0, 1.0)
	tween.parallel().tween_property(self, "scale", Vector2(0.4, 0.4), 1.0).from_current()
	tween.tween_callback(self.queue_free)

func _process(delta: float) -> void :
	velocity += gravity * delta
	position += velocity * delta
