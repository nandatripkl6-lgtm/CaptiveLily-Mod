extends Interactable

signal touch_chained_heroin

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var sprite_2d_2: Sprite2D = $Sprite2D2


func _ready() -> void :
	sprite_2d.texture = load("res://characters/maou1sprite/chain.png")
	if Game.current_chapter == 3:
		sprite_2d_2.texture = load("res://characters/maou1sprite/chained_maou1.png")
	elif Game.current_chapter == 4:
		sprite_2d_2.texture = load("res://characters/maou1sprite/chained_heroin_open_eye1.png")
	else:
		sprite_2d_2.texture = load("res://characters/maou1sprite/chained_heroin1.png")


func interact(option_id: String) -> void :
	$CollisionShape2D.set_deferred("disabled", true)
	monitorable = false
	monitoring = false
	touch_chained_heroin.emit()

func stage(v: int):
	match v:
		2:
			sprite_2d_2.texture = load("res://characters/maou1sprite/chained_heroin_open_eye1.png")
		3:
			sprite_2d.texture = load("res://characters/maou1sprite/chained_heroin_empty.png")
			sprite_2d_2.texture = null
			$StaticBody2D / CollisionShape2D.set_deferred("disabled", true)
