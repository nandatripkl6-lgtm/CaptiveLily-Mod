extends Node2D

@export var play_time: = 0.0
@onready var hitbox: Hitbox = $Hitbox

@onready var timer: Timer = $Timer
@onready var timer_2: Timer = $Timer2

@onready var collision_shape_2d: CollisionShape2D = $Hitbox / CollisionShape2D

var source: AttackTower
var running: = true
var fires: = []

func _ready() -> void :
	source.died.connect(_source_destoried)

	var damage = Damage.new()
	damage.knockback = 100.0
	damage.source = self
	hitbox.damage = damage

	fires = $FireAnime.get_children()
	var first_fire: AnimatedSprite2D = fires[0]

	timer.start()
	for fire in fires:
		fire.play("start")
	await first_fire.animation_finished
	if not running:
		return
	for fire in fires:
		fire.play("loop")
	var time = clampf(play_time, 2.6, 12.5)
	var loop_time = time - 2.5
	await get_tree().create_timer(loop_time, false).timeout
	if not running:
		return
	timer_2.start()
	for fire in fires:
		fire.play("end")
	await first_fire.animation_finished
	queue_free()



func _on_timer_timeout() -> void :
	collision_shape_2d.set_deferred("disabled", false)


func _source_destoried(_node):
	running = false
	timer.stop()
	timer_2.start()
	var first_fire: AnimatedSprite2D = fires[0]
	for fire in fires:
		fire.play("end")
	await first_fire.animation_finished
	queue_free()


func _on_timer_2_timeout() -> void :
	collision_shape_2d.set_deferred("disabled", true)
