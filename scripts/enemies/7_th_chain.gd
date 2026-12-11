extends Sprite2D

@export var hit_time: float = 0.6

const CENTER: = Vector2.ZERO

var _player: Player
var _spawn_offset: = Vector2.ZERO
var _elapsed: = 0.0
var _stopped: = false
var _final_position: = Vector2.ZERO

func _ready() -> void :
	Game.event_bus.chain_disappear.connect(_on_disappear)
	_player = Game.player
	if _player == null:
		_player = get_tree().get_first_node_in_group("Player")
	var damage = Damage.new()
	damage.knockback = 100.0
	damage.source = self
	$Hitbox.damage = damage
	SoundManager.play_sfx("ChainMovement")
	_spawn_on_ring_and_face_center()
	_apply_transform(0.0)


func _process(delta: float) -> void :
	if _stopped:
		return
	_elapsed += delta
	var p: = clampf(_elapsed / max(hit_time, 0.001), 0.0, 1.0)


	var eased: = 1.0 - pow(1.0 - p, 3.0)

	_apply_transform(eased)
	if p >= 1.0:
		_stopped = true
		_final_position = global_position


func _spawn_on_ring_and_face_center() -> void :
	var ang: = randf_range(0.0, TAU)
	var r: = 4000.0
	_spawn_offset = Vector2.RIGHT.rotated(ang) * r


	rotation = (CENTER - _spawn_offset).angle()


func _apply_transform(eased: float) -> void :

	var move_offset: = _spawn_offset.lerp(Vector2.ZERO, eased)
	global_position = _player.sprite_2d.global_position + move_offset


func _on_disappear():
	queue_free()
