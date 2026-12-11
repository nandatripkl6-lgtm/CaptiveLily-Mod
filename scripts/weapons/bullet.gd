extends Area2D
class_name Bullet


@onready var timer: Timer = $Timer

@onready var hitbox: Hitbox = $Hitbox


var direction: Vector2 = Vector2.RIGHT

var damage: Damage

var muzzle_velocity: = 800.0

var damage_amount: int
var penetration: int
var knockback: float
var cri_rate: float

func _assign_player_damage_source(dmg_obj: Object, fallback_node: Node) -> void:
	if dmg_obj == null:
		return
	if dmg_obj.get("source") != null and is_instance_valid(dmg_obj.get("source")):
		return
	var tree := Engine.get_main_loop() as SceneTree
	var g_node := tree.root.get_node_or_null("Game") if tree != null else null
	var p_node = g_node.get("player") if g_node != null else null
	if p_node != null and is_instance_valid(p_node):
		dmg_obj.set("source", p_node)
	elif fallback_node != null and is_instance_valid(fallback_node):
		dmg_obj.set("source", fallback_node)

func _ready():

	timer.start()
	damage = Damage.new()
	_assign_player_damage_source(damage, self)
	hitbox.damage = damage
	var final_bullet_dmg: int = damage_amount
	if Game != null and Game.inventory_data != null:
		var b_arr = Game.inventory_data.items.get("noa_active_blessings", [])
		if b_arr is Array:
			for b_item in b_arr:
				if b_item is Dictionary and str(b_item.get("type", "")) == "might":
					final_bullet_dmg = maxi(1, int(round(float(damage_amount) * 1.15)))
					break
	damage.amount = final_bullet_dmg
	damage.origin = Damage.Origin.WEAPON
	damage.damage_type = Damage.DamageType.BULLET
	damage.penetration = penetration
	damage.knockback = knockback
	damage.direction = direction

	damage.cri_rate = cri_rate
	set_process(true)

func _process(delta: float) -> void :
	position += direction.normalized() * muzzle_velocity * delta


func _on_body_entered(body: Node2D) -> void :
	if body.name == "Wall":
		var spark_scene = preload("res://weapons_system/hit_spark.tscn")
		var spark = spark_scene.instantiate()
		spark.global_position = global_position
		spark.global_rotation = global_rotation
		var container = get_tree().current_scene.get_node_or_null("Effects")
		if container:
			container.add_child(spark)
	queue_free()


func _on_timer_timeout() -> void :
	queue_free()


func _on_hitbox_hit(_hurtbox: Variant) -> void :
	damage.damage_position = global_position
	if damage.penetration > 0:
		damage.penetration -= 1
	else:
		queue_free()