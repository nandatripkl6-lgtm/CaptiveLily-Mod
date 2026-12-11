extends Node2D

@export var player: Player

func _draw():
	if player == null:
		return
	for i in player.footstep_points.size():
		var point = player.footstep_points[i]
		draw_circle(point, 4.0, Color.DEEP_SKY_BLUE)
		if i < player.footstep_points.size() - 1:
			var next = player.footstep_points[i + 1]
			draw_line(point, next, Color.SKY_BLUE, 1.5)

func _process(_delta):
	queue_redraw()
