extends Node2D


var enemy: Node2D

func _ready() -> void :
	Game.player_skill.eye_of_insight_end.connect(skill_end)

	var tween = create_tween()
	tween.set_ignore_time_scale(true)
	tween.tween_property($Sprite2D, "scale", Vector2(0.75, 0.75), 0.2)
	tween.parallel().tween_property($Sprite2D, "modulate:a", 1, 0.2)

func _physics_process(delta: float) -> void :
	global_position = enemy.get_body_center()


func skill_end():
	queue_free()
