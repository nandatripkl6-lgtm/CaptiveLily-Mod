extends Node2D

const BLOODSTAIN_1 = preload("res://weapons_system/blood/bloodstain1.png")
const BLOODSTAIN_2 = preload("res://weapons_system/blood/bloodstain2.png")
const BLOODSTAIN_3 = preload("res://weapons_system/blood/bloodstain3.png")
const BLOODSTAIN_4 = preload("res://weapons_system/blood/bloodstain4.png")
const BLOODSTAIN_5 = preload("res://weapons_system/blood/bloodstain5.png")
const BLOODSTAIN_6 = preload("res://weapons_system/blood/bloodstain6.png")
const BLOODSTAIN_7 = preload("res://weapons_system/blood/bloodstain7.png")
const BLOODSTAIN_8 = preload("res://weapons_system/blood/bloodstain8.png")
const BLOODSTAIN_9 = preload("res://weapons_system/blood/bloodstain9.png")
const BLOODSTAIN_10 = preload("res://weapons_system/blood/bloodstain10.png")
const BLOODSTAIN_11 = preload("res://weapons_system/blood/bloodstain11.png")
const BLOODSTAIN_12 = preload("res://weapons_system/blood/bloodstain12.png")

const BLOODSTAINS = [
	BLOODSTAIN_1, BLOODSTAIN_2, BLOODSTAIN_3, BLOODSTAIN_4, 
	BLOODSTAIN_5, BLOODSTAIN_6, BLOODSTAIN_7, BLOODSTAIN_8, 
	BLOODSTAIN_9, BLOODSTAIN_10, BLOODSTAIN_11, BLOODSTAIN_12
]

@export var sprite_2d: Sprite2D


func _ready() -> void :
	scale = Vector2(0.3, randf_range(0.1, 0.2))
	sprite_2d.texture = BLOODSTAINS[randi() % BLOODSTAINS.size()]
	sprite_2d.rotation = randf() * TAU
	sprite_2d.scale = Vector2.ONE * randf_range(0.8, 1.2)
	sprite_2d.modulate = Color(1, 1, 1, 0.8)
	await get_tree().create_timer(0.01).timeout
	show()
