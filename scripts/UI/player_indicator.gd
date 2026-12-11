extends Control

@onready var hearts: = %HeartContainer.get_children()


func _ready():
	if Game.in_gallary_mode:
		hide()
	var heart_scene := load("res://UI/heart.tscn") as PackedScene
	while %HeartContainer.get_child_count() < 10 and heart_scene != null:
		var extra_heart := heart_scene.instantiate()
		extra_heart.name = "Heart%d" % (%HeartContainer.get_child_count() + 1)
		%HeartContainer.add_child(extra_heart)
	hearts = %HeartContainer.get_children()
	Game.player_stats.health_changed.connect(update_hearts)
	update_hearts(Game.player_stats.health, Game.player_stats.effective_max_health)


func update_hearts(current: int, max_health: int):
	for i in range(hearts.size()):
		if i < max_health:
			hearts[i].visible = true
			hearts[i].is_full = true if i < current else false
		else:
			hearts[i].visible = false
