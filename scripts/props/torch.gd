extends Node2D

@export var animation_player: AnimationPlayer
@export var is_light: = true:
	set(value):
		is_light = value
		change_light(value)
@export var is_side: = false:
	set(value):
		is_side = value
		change_side(value)

func change_light(value: bool) -> void :
	if value:
		$MagicFlame.visible = true
		$Light.visible = true
		$BlueLight.visible = true
		$MagicParticles.visible = true
	else:
		$MagicFlame.visible = false
		$Light.visible = false
		$BlueLight.visible = false
		$MagicParticles.visible = false

func change_side(value: bool) -> void :
	if value:
		$BlueTorch.visible = false
		$BlueTorch2.visible = true
	else:
		$BlueTorch.visible = true
		$BlueTorch2.visible = false
