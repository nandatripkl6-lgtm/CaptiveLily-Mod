extends Area2D
class_name Hurtbox

signal hurt(damage: Damage)


func receive_hit(damage: Damage) -> void :
     if _is_player_god_mode_active():
          return
     hurt.emit(damage)

func _is_player_god_mode_active() -> bool :
     if Engine.is_editor_hint():
          return false
     var tree := Engine.get_main_loop() as SceneTree
     if tree == null:
          return false
     var g_node := tree.root.get_node_or_null("Game")
     if g_node == null or not bool(g_node.get("cheat_god_mode")):
          return false
     var p_node = g_node.get("player")
     if p_node == null or not is_instance_valid(p_node):
          return false
     var cur: Node = self
     while cur != null:
          if cur == p_node:
               return true
          cur = cur.get_parent()
     return false
