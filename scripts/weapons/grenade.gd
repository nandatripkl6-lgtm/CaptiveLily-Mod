extends RigidBody2D

var power: = 0.0
var direction: Vector2 = Vector2.ZERO
var charge: float = 1.0

var vertical_height: = 50.0
var base_velocity: = 300.0
var vertical_velocity: float
var gravity: = -1200.0
var is_grounded: = false


var _time_stopped: = false
var _saved_linear_velocity: = Vector2.ZERO
var _saved_angular_velocity: = 0.0

var range: float
var damage_amount: int
var times: int
var knockback: float
var cri_rate: float
var muzzle_velocity: float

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
	$Grenade.position.y = - vertical_height
	vertical_velocity = power * base_velocity
	linear_velocity = direction.normalized() * muzzle_velocity * clamp(power, 0.1, 1.5)
	$Timer.start(3.0 - power)


func _process(delta: float) -> void :

	if Game.player_skill.is_law_of_time_on:
		return

	if not is_grounded:
		vertical_velocity += gravity * delta
		vertical_height += vertical_velocity * delta
		$Grenade.position.y = minf( - vertical_height, 7)

		if vertical_height <= 7:
			is_grounded = true
			vertical_height = 7
			vertical_velocity = 0


func _physics_process(delta):

	if Game.player_skill.is_law_of_time_on:
		if not _time_stopped:
			_time_stopped = true
			_saved_linear_velocity = linear_velocity
			_saved_angular_velocity = angular_velocity
			freeze = true
			linear_velocity = Vector2.ZERO
			angular_velocity = 0.0
		return


	if _time_stopped:
		_time_stopped = false
		freeze = false
		linear_velocity = _saved_linear_velocity
		angular_velocity = _saved_angular_velocity

	if is_grounded:

		linear_velocity = linear_velocity.move_toward(Vector2.ZERO, 800 * delta)



var has_exploded: = false

func explode() -> void :
	if has_exploded:
		return
	has_exploded = true

	var burst_count: = clampi(times, 1, 3)
	for i in burst_count:
		if i > 0:
			await get_tree().create_timer(0.2, false, false, false).timeout
		_explode_once()

	queue_free()


func _explode_once() -> void :
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if not enemy.has_method("apply_damage"):
			continue

		var distance: = global_position.distance_to(enemy.global_position)
		if distance > range:
			continue

		var dmg: = Damage.new()
		_assign_player_damage_source(dmg, self)
		dmg.origin = Damage.Origin.WEAPON
		dmg.amount = damage_amount
		dmg.damage_type = Damage.DamageType.EXPLOSION
		dmg.knockback = knockback
		dmg.cri_rate = cri_rate
		dmg.direction = (enemy.global_position - global_position).normalized()
		enemy.apply_damage(dmg)

	Game.effect_manager.spawn_explosion(global_position, 1)



func _on_timer_timeout() -> void :
	explode()