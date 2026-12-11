extends Node
class_name TimeScaleManager


var _next_id: = 1


var _requests: = {}


func request(scale: float) -> int:
	var id: = _next_id
	_next_id += 1
	_requests[id] = clampf(scale, 0.01, 1.0)
	_apply()
	return id


func release(id: int) -> void :
	if _requests.erase(id):
		_apply()


func clear_all() -> void :
	_requests.clear()
	_apply()




func _apply() -> void :
	if _requests.is_empty():
		Engine.time_scale = 1.0
		return

	var s: = 1.0
	for id in _requests.keys():
		s = min(s, float(_requests[id]))
	Engine.time_scale = s
