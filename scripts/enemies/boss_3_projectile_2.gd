extends Hitbox


func _ready() -> void :
	damage = Damage.new()


func _on_animation_player_animation_finished(anim_name: StringName) -> void :
	queue_free()
