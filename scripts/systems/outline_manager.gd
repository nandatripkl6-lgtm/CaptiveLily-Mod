extends Node2D
class_name OutlineManager



const PRIORITY_BUFFER: = 0
const PRIORITY_SKILL: = 10
const PRIORITY_CHARGE_1: = 20
const PRIORITY_CHARGE_2: = 30


@export var target_sprite: Sprite2D


@export var default_max_width: = 0.0
@export var default_min_width: = 0.0
@export var default_speed: = 1.0
@export var default_block_size: = 10.0
@export var default_tolerance: = 0.0













var _requests: = {}


var _order_counter: = 0


func _ready() -> void :
	_apply_top_outline()






func request_outline(
	id: String, 
	priority: int, 
	color, 
	max_width: float = 2.0, 
	min_width: float = 0.0, 
	speed: float = 1.0, 
	block_size: float = 10.0, 
	tolerance: float = 0.0
) -> void :
	_order_counter += 1

	_requests[id] = {
		"priority": priority, 
		"order": _order_counter, 
		"color": color, 
		"max_width": max_width, 
		"min_width": min_width, 
		"speed": speed, 
		"block_size": block_size, 
		"tolerance": tolerance
	}

	_apply_top_outline()


func release_outline(id: String) -> void :
	if _requests.erase(id):
		_apply_top_outline()


func clear_all_outlines() -> void :
	_requests.clear()
	_apply_top_outline()


func has_outline(id: String) -> bool:
	return _requests.has(id)




func update_outline(
	id: String, 
	color, 
	max_width: float, 
	min_width: float, 
	speed: float = 1.0, 
	block_size: float = 20.0, 
	tolerance: float = 0.0
) -> void :
	if not _requests.has(id):
		return

	_requests[id]["color"] = color
	_requests[id]["max_width"] = max_width
	_requests[id]["min_width"] = min_width
	_requests[id]["speed"] = speed
	_requests[id]["block_size"] = block_size
	_requests[id]["tolerance"] = tolerance

	_apply_top_outline()






func _apply_top_outline() -> void :
	var mat: = _get_shader_material()
	if mat == null:
		return


	if _requests.is_empty():
		_disable_outline(mat)
		return

	var top_id: = _get_top_request_id()
	if top_id == "":
		_disable_outline(mat)
		return

	var data: Dictionary = _requests[top_id]

	mat.set_shader_parameter("maxLineWidth", data["max_width"])
	mat.set_shader_parameter("minLineWidth", data["min_width"])
	mat.set_shader_parameter("speed", data["speed"])
	mat.set_shader_parameter("blockSize", data["block_size"])
	mat.set_shader_parameter("tolerance", data["tolerance"])
	mat.set_shader_parameter("color", data["color"])


func _get_top_request_id() -> String:
	var best_id: = ""
	var best_priority: = - INF
	var best_order: = - INF

	for id in _requests.keys():
		var data: Dictionary = _requests[id]
		var p: int = data["priority"]
		var o: int = data["order"]



		if p > best_priority or (p == best_priority and o > best_order):
			best_priority = p
			best_order = o
			best_id = id

	return best_id


func _disable_outline(mat: ShaderMaterial) -> void :
	mat.set_shader_parameter("maxLineWidth", default_max_width)
	mat.set_shader_parameter("minLineWidth", default_min_width)
	mat.set_shader_parameter("speed", default_speed)
	mat.set_shader_parameter("blockSize", default_block_size)
	mat.set_shader_parameter("tolerance", default_tolerance)

	mat.set_shader_parameter("color", Color(1, 1, 1, 0))


func _get_shader_material() -> ShaderMaterial:
	if target_sprite == null:
		return null
	if target_sprite.material == null:
		return null
	return target_sprite.material as ShaderMaterial
