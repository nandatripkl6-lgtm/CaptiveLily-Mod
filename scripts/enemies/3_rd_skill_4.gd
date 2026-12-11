extends Node2D


@onready var cover_1: Sprite2D = $Node2D / cover1
@onready var cover_2: Sprite2D = $Node2D / cover2

var reverse: bool = false
var boss: Boss

func _ready() -> void :
	if boss:
		boss.stop_lighting.connect(queue_free)
	$Node2D.scale.x = -1 if reverse else 1
	var tween = get_tree().create_tween()
	tween.tween_property(cover_1, "modulate:a", 0.5, 1.2)
	tween.parallel().tween_property(cover_2, "modulate:a", 0.5, 1.2)
	tween.tween_callback(self.finish)


func finish():
	Game.effect_manager.spwan_lighting_effect(reverse)
	queue_free()
