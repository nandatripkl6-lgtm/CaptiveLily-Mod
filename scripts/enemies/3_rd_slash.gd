extends Hitbox

@onready var slash: AnimatedSprite2D = $slash
@onready var predict: Sprite2D = $predict

var is_following: = true

func _ready() -> void :
	damage = Damage.new()
	set_physics_process(is_following)
	if is_following:
		predict.scale.y = 0.15
		slash.hide()
		predict.show()
		SoundManager.play_sfx("3RdSkill2")
		var tween = get_tree().create_tween()
		tween.tween_property(predict, "scale:y", 0.02, 0.6)
		tween.tween_callback(emit_slash)
	else:
		slash.hide()
		predict.show()
		SoundManager.play_sfx("3RdSkill3")
		await get_tree().create_timer(0.6, false).timeout
		emit_slash()


func _physics_process(delta: float) -> void :
	global_position = Game.player.sprite_2d.global_position


func emit_slash():
	set_physics_process(false)
	await get_tree().create_timer(0.2, false).timeout
	predict.hide()
	slash.show()
	$CollisionShape2D.disabled = false
	slash.play("default")


func _on_slash_animation_finished() -> void :
	queue_free()
