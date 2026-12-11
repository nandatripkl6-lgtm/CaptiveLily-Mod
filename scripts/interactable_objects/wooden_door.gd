extends Interactable

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_area: CollisionShape2D = $Collision / CollisionArea
@onready var collision_area2: CollisionShape2D = $Collision / CollisionArea2

@export var upper: = true

func _ready() -> void :
	if Game.current_chapter >= 2 and upper:
		monitorable = false
		monitoring = false

func interact(option_id: String) -> void :
	animated_sprite_2d.play("open")
	SoundManager.play_sfx("DoorOpen")
	collision_area.set_deferred("disabled", true)
	collision_area2.set_deferred("disabled", false)
	monitorable = false
	monitoring = false
