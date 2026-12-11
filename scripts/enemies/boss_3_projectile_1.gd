extends Hitbox

@onready var animation_player: AnimationPlayer = $AnimationPlayer
var source: Boss

func _ready() -> void :
	damage = Damage.new()
	source.died.connect(queue_free)
	animation_player.play("start")
	await animation_player.animation_finished
	animation_player.play("loop")
