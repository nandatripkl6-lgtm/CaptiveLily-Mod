extends Hitbox

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void :
	damage = Damage.new()


func start():
	animation_player.play("attack")


func _on_animation_player_animation_finished(anim_name: StringName) -> void :
	match anim_name:
		&"attack":
			animation_player.play("retreat")
		&"retreat":
			queue_free()
