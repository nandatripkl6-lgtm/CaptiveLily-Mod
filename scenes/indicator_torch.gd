extends Node2D

@export var number: int


func _ready() -> void :

	if 9 - Game.current_level >= number:
		$MagicFlame.show()
		$MagicParticles.show()
		$Light.show()
	else:
		$MagicFlame.hide()
		$MagicParticles.hide()
		$Light.hide()
