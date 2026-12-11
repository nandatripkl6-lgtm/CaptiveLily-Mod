extends Hitbox


func _ready() -> void :
	damage = Damage.new()

func sound():
	SoundManager.play_sfx("Boss1Project")


func sound5():
	SoundManager.play_sfx("Boss5Explode")
