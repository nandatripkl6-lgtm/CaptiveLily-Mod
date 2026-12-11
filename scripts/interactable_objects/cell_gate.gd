extends Interactable

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_area: CollisionShape2D = $Collision / CollisionArea


func interact(option_id: String) -> void :
	SoundManager.play_sfx("GateOpen")
	animated_sprite_2d.play("open")
	collision_area.set_deferred("disabled", true)
	monitorable = false
	monitoring = false
