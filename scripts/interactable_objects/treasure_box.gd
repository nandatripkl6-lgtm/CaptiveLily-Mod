extends Interactable

func _ready() -> void :
	$AnimatedSprite2D2.play("default")
	$AnimatedSprite2D3.play("default")
	SoundManager.play_sfx("ChestReveal")

func interact(option_id: String) -> void :
	SoundManager.play_sfx("OpenChest")
	$AnimatedSprite2D.play("default")
	$CollisionShape2D.set_deferred("disabled", true)
	monitorable = false
	monitoring = false
	Game.weapon_current_stats.get_random_attachment()
