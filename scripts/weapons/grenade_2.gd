extends RigidBody2D

var direction: Vector2 = Vector2.ZERO
var vertical_height: = 42.0
var vertical_velocity: = 0.0
var gravity: = -900.0
var is_grounded: = false
var is_exploded: = false
var muzzle_velocity: = 600.0
@export var grenade_2: Sprite2D

var was_time_stopped: = false

var damage_amount: int
var times: int
var knockback: float
var cri_rate: float
var range: float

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
	grenade_2.position.y = - vertical_height
	linear_velocity = direction.normalized() * muzzle_velocity


func _process(delta: float) -> void :
	if Game.player_skill.is_law_of_time_on:
		return

	if not is_grounded:
		vertical_velocity += gravity * delta
		vertical_height += vertical_velocity * delta
		grenade_2.position.y = minf( - vertical_height, 3)
		if vertical_height <= 3:
			is_grounded = true
			vertical_height = 3
			vertical_velocity = 0

func _physics_process(_delta):
	if is_exploded:
		return

	if Game.player_skill.is_law_of_time_on:
		if not was_time_stopped:
			was_time_stopped = true
			linear_velocity = Vector2.ZERO
			freeze = true
		return

	if was_time_stopped:
		was_time_stopped = false
		linear_velocity = direction.normalized() * muzzle_velocity
		freeze = false

	if is_grounded:
		linear_velocity = Vector2.ZERO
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
			_assign_player_damage_source(dmg, self)
			dmg.origin = Damage.Origin.WEAPON
			dmg.amount = damage_amount
			dmg.damage_type = Damage.DamageType.EXPLOSION
			dmg.knockback = knockback
			dmg.cri_rate = cri_rate
			dmg.direction = (enemy.global_position - global_position).normalized()
			enemy.apply_damage(dmg)
	Game.effect_manager.spawn_explosion(global_position, 1)
	queue_free()


func _on_body_entered(_body: Node) -> void :
	if not is_exploded:
		explode()