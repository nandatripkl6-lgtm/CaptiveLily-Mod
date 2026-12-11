extends PanelContainer

@onready var heart_animation: AnimationPlayer = $HeartAnimation
@export var is_full: bool = false:
	set(value):
		if is_full == value:
			if is_full:
				play_bounce()
			else:
				play_empty()
			return
		if value:
			play_heal()
		else:
			play_damage()
		is_full = value

func play_empty() -> void :
	heart_animation.play("empty")

func play_bounce() -> void :
	heart_animation.play("Bounce")

func play_damage() -> void :
	heart_animation.play("Damage")

func play_heal() -> void :
	heart_animation.play("Heal")
	await heart_animation.animation_finished
	if is_full:
		heart_animation.play("Bounce")
