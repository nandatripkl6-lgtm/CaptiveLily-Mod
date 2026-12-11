extends Interactable

signal open_the_door

func interact(option_id: String) -> void :
	$AnimatedSprite2D.play("default")
	SoundManager.play_sfx("Gear")
	open_the_door.emit()
	monitorable = false
	monitoring = false
