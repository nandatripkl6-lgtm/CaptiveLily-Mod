extends LimboState

var character: Boss

@onready var effect: Sprite2D = $"../../Facing/Effect"
@onready var effect_2: Sprite2D = $"../../Facing/Effect2"
@onready var effect_3a: Sprite2D = $"../../Facing/Effect3a"
@onready var effect_3b: Sprite2D = $"../../Facing/Effect3b"


func _enter() -> void :
	character = agent
	effect.hide()
	effect_2.hide()
	effect_3a.hide()
	effect_3b.hide()
	character.animation_player.play("dead")
	SoundManager.play_sfx("Death")
	SoundManager.play_bgm(null)

func _update(delta: float) -> void :
	move_to_direction(Vector2.ZERO, delta)

func move_to_direction(dir: Vector2, delta: float) -> void :
	agent.velocity.x = move_toward(agent.velocity.x, dir.x * agent.move_speed, agent.acceleration * delta)
	agent.velocity.y = move_toward(agent.velocity.y, dir.y * agent.move_speed, agent.acceleration * delta)
	agent.move_and_slide()
