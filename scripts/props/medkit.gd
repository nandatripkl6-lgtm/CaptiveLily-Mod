extends Node2D
class_name MedkitThrow

@export var sprite: Sprite2D
@export var pickup_area: Area2D

@export var horizontal_speed: = 260.0
@export var start_height: = 42.0
@export var start_vertical_speed: = 220.0
@export var gravity: = -900.0
@export var ground_y: = 3.0
@export var rotation_speed: = 8.0

var direction: = Vector2.ZERO
var velocity: = Vector2.ZERO

var vertical_height: = 0.0
var vertical_velocity: = 0.0

var is_grounded: = false
var is_picked: = false


func _ready() -> void :
	vertical_height = start_height
	vertical_velocity = start_vertical_speed
	_update_visual_height()

	pickup_area.body_entered.connect(_on_pickup_area_body_entered)
	SoundManager.play_sfx("Medkit")


func setup(from_pos: Vector2, target_pos: Vector2) -> void :
	global_position = from_pos
	direction = (target_pos - from_pos).normalized()
	velocity = direction * horizontal_speed


func _process(delta: float) -> void :
	if is_picked:
		return

	if not is_grounded:
		global_position += velocity * delta

		vertical_velocity += gravity * delta
		vertical_height += vertical_velocity * delta
		sprite.rotation += rotation_speed * delta

		if vertical_height <= ground_y:
			_land()

	_update_visual_height()


func _update_visual_height() -> void :
	if sprite:
		sprite.position.y = - vertical_height


func _land() -> void :
	is_grounded = true
	vertical_height = ground_y
	vertical_velocity = 0.0
	velocity = Vector2.ZERO
	sprite.rotation = 0.0


func _on_pickup_area_body_entered(body: Player) -> void :
	if is_picked:
		return
	if not body.is_alive():
		return

	is_picked = true

	Game.player_stats.heal(1)
	Game.effect_manager.spawn_heal_effect()
	queue_free()
