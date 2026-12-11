extends Control
class_name CinemaMode

signal cinema_start
signal cinema_finish

@onready var upper: TextureRect = $Upper
@onready var lower: TextureRect = $Lower
@onready var vignette: ColorRect = $Vignette


func set_cinema_on(v: bool):

	var tween = get_tree().create_tween()
	if v:
		tween.tween_property(upper, "position", Vector2(0, 0), 1).from(Vector2(0, -108))
		tween.parallel().tween_property(lower, "position", Vector2(0, 540), 1).from(Vector2(0, 648))
		cinema_start.emit()
	else:
		tween.tween_property(upper, "position", Vector2(0, -108), 1).from(Vector2(0, 0))
		tween.parallel().tween_property(lower, "position", Vector2(0, 648), 1).from(Vector2(0, 540))
		cinema_finish.emit()

func reset():
	upper.position = Vector2(0, -108)
	lower.position = Vector2(0, 648)
	var defaults = {
		"alpha": 0.2, 
		"inner_radius": 0.8, 
		"outer_radius": 1.2, 
		"red_intensity": 0.0
	}
	for k in defaults.keys():
		vignette.material.set_shader_parameter(k, defaults[k])
