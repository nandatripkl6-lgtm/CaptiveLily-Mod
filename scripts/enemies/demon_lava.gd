extends Hitbox

var dir

func _ready() -> void :
	damage = Damage.new()
	scale.x = 1.5 * dir
