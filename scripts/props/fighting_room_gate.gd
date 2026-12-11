extends StaticBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_area: CollisionShape2D = $CollisionArea


@export var is_opened: = true:
	set(v):
		if is_opened != v:
			is_opened = v
			open_the_door(is_opened)



func open_the_door(v):
	SoundManager.play_sfx("GateOpen")
	if v:
		animated_sprite_2d.play_backwards("close")
		collision_area.set_deferred("disabled", true)
	else:
		animated_sprite_2d.play("close")
		collision_area.set_deferred("disabled", false)
