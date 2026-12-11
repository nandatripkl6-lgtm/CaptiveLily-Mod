extends Hitbox


func _ready() -> void :
	damage = Damage.new()
	SoundManager.play_sfx("HitGroud")


func _on_animated_sprite_2d_animation_finished() -> void :
	queue_free()
