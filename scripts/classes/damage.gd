extends RefCounted
class_name Damage

enum DamageType{
     BULLET,
     EXPLOSION,
     MELEE,
     PROJECTILE,
     Lili
}

enum Origin {
    OTHER,
    WEAPON,
    CORE
}


var amount: int = 0
var random_variation: float = 0.1
var origin: Origin = Origin.OTHER

var damage_type: DamageType = DamageType.BULLET


var direction: Vector2 = Vector2.ZERO
var source: Node2D
var damage_position: Vector2


var knockback: float = 0.0
var penetration: int = 0


var cri_rate: float = 0.1


func _is_player_originated_damage() -> bool :
    if Engine.is_editor_hint():
        return false
    var tree := Engine.get_main_loop() as SceneTree
    if tree == null:
        return false
    var g_node := tree.root.get_node_or_null("Game")
    if g_node == null:
        return false
    var p_node = g_node.get("player")
    if source != null and is_instance_valid(source):
        var cur: Node = source
        while cur != null:
            if p_node != null and is_instance_valid(p_node) and cur == p_node:
                return true
            if cur.is_in_group("enemy") or cur.is_in_group("enemies") or cur.is_in_group("boss"):
                return false
            var sc: Script = cur.get_script() as Script
            if sc != null:
                var sp: String = sc.resource_path.to_lower()
                if sp.contains("/enemies/") or sp.contains("/enemy") or sp.contains("/boss"):
                    return false
                if sp.contains("weapons_system") or sp.contains("bullet") or sp.contains("projectile") or sp.contains("player"):
                    return true
            var cn: String = cur.name.to_lower()
            if cn.contains("bullet") or cn.contains("projectile") or cn.contains("slash") or cn.contains("weapon"):
                return true
            cur = cur.get_parent()
    return false

func _get_cheat_damage_multiplier() -> float :
    if not _is_player_originated_damage():
        return 1.0
    var tree := Engine.get_main_loop() as SceneTree
    if tree == null:
        return 1.0
    var g_node := tree.root.get_node_or_null("Game")
    if g_node == null:
        return 1.0
    var mult_val = g_node.get("cheat_damage_multiplier")
    if mult_val != null:
        return maxf(0.1, float(mult_val))
    return 1.0


func get_final_damage() -> Array:
    var delta: = randf_range( - random_variation, random_variation)
    var adjusted: float = amount * (1.0 + delta)
    var mult_val: float = _get_cheat_damage_multiplier()
    var adjusted_cri: = cri_rate
    var cri_dmg: float = 1.5
    var cri: = randf()
    var is_big_damage = delta > 0
    if cri <= adjusted_cri:
            return [int(max(adjusted * cri_dmg * mult_val, 0)), true, true]
    else:
            return [int(max(adjusted * mult_val, 0)), false, is_big_damage]
