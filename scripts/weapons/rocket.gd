extends Area2D



var direction: Vector2 = Vector2.RIGHT

var damage: Damage
var is_exploded: = false
var muzzle_velocity: = 600.0
var weapon_name: String

var damage_amount: int
var times: int
var knockback: float
var cri_rate: float
var range: float

func _ready() -> void :
	SoundManager.play_sfx("rpg_fly")

func _process(delta: float) -> void :
	position += direction.normalized() * muzzle_velocity * delta

func _on_body_entered(_body: Node) -> void :
	if not is_exploded:
		explode()



func explode():
	is_exploded = true
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if not enemy.has_method("apply_damage"):
			continue
		var distance = global_position.distance_to(enemy.global_position)
		if distance <= range:
			var dmg = Damage.new()
			dmg.source = Game.player if Game != null else null
			dmg.origin = Damage.Origin.WEAPON
			dmg.amount = damage_amount
			dmg.damage_type = Damage.DamageType.EXPLOSION
			dmg.knockback = knockback
			dmg.cri_rate = cri_rate
			dmg.direction = (enemy.global_position - global_position).normalized()
			enemy.apply_damage(dmg)
	Game.effect_manager.spawn_explosion(global_position, 2)
	queue_free()


func _on_area_entered(_area: Area2D) -> void :
	if not is_exploded:
		explode()
