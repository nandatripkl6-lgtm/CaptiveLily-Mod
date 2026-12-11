extends RigidBody2D
class_name Shell

@export var sprite: CompressedTexture2D = preload("res://weapons_system/weapon_sprites/shell_middle.png")

var vertical_height: = 1.0
var vertical_velocity: float = 100
var gravity: = -1200.0
var is_grounded: = false



func _ready():
	vertical_velocity = randf_range(100, 250)
	$Sprite2D.texture = sprite
	$Sprite2D.rotation = randf_range(0, TAU)

func _process(delta: float) -> void :
	if not is_grounded:
		vertical_velocity += gravity * delta
		vertical_height += vertical_velocity * delta
		$Sprite2D.position.y = minf( - vertical_height, 42)
		if vertical_height <= -42:
			is_grounded = true
			vertical_height = -42
			vertical_velocity = 0

func _physics_process(_delta: float) -> void :
	if is_grounded:
		linear_velocity = Vector2.ZERO


func _on_timer_timeout() -> void :
	queue_free()
