extends Node2D

@onready var group_1: Node2D = $group1
@onready var group_2: Node2D = $group2

var skill_mode: int

func _ready() -> void :
	attack(skill_mode)
	SoundManager.play_sfx("Groudspine")


func attack(arg: int):
	if arg == 1:
		group_1.show()
		var projectiles = group_1.get_children()
		for projectile in projectiles:
			projectile.start()
	elif arg == 2:
		group_2.show()
		var projectiles = group_2.get_children()
		for projectile in projectiles:
			projectile.start()


func _on_timer_timeout() -> void :
	queue_free()
