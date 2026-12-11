extends Hitbox

func _ready() -> void :
	damage = Damage.new()

func _on_animated_sprite_2d_animation_finished() -> void :
	queue_free()
