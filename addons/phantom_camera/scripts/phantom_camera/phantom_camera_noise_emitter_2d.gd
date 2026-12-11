@tool
@icon("res://addons/phantom_camera/icons/phantom_camera_noise_emitter_2d.svg")
class_name PhantomCameraNoiseEmitter2D
extends Node2D










const _constants = preload("res://addons/phantom_camera/scripts/phantom_camera/phantom_camera_constants.gd")




@export var noise: PhantomCameraNoise2D = null:
	set = set_noise, 
	get = get_noise


@export var preview: bool = false:
	set(value):
		preview = value
		_play = value
	get:
		return preview


@export var continuous: bool = false:
	set = set_continuous, 
	get = get_continuous



@export_exp_easing("positive_only", "suffix: s") var growth_time: float = 0:
	set = set_growth_time, 
	get = get_growth_time



@export_range(0, 10, 0.001, "or_greater", "suffix: s") var duration: float = 1.0:
	set = set_duration, 
	get = get_duration



@export_exp_easing("attenuation", "positive_only", "suffix: s") var decay_time: float = 0:
	set = set_decay_time, 
	get = get_decay_time



@export_flags_2d_render var noise_emitter_layer: int = 1:
	set = set_noise_emitter_layer, 
	get = get_noise_emitter_layer






var _play: bool = false:
	set(value):
		_play = value
		if value:
			_elasped_play_time = 0
			_decay_countdown = 0
			_play = true
			_should_grow = true
			_start_duration_countdown = false
			_should_decay = false
		else:
			_should_decay = true
			if noise.randomize_noise_seed:
				noise.noise_seed = randi() & 1000
			else:
				noise.reset_noise_time()
	get:
		return _play

var _start_duration_countdown: bool = false

var _decay_countdown: float = 0

var _should_grow: bool = false

var _should_decay: bool = false

var _elasped_play_time: float = 0

var _noise_output: Transform2D = Transform2D()


var _phantom_camera_manager: Node





func _get_configuration_warnings() -> PackedStringArray:
	if noise == null:
		return ["Noise resource is required in order to trigger emitter."]
	else:
		return []


func _validate_property(property) -> void :
	if property.name == "duration" and continuous:
		property.usage = PROPERTY_USAGE_NO_EDITOR


func _enter_tree() -> void :
	_phantom_camera_manager = get_tree().root.get_node(_constants.PCAM_MANAGER_NODE_NAME)


func _process(delta: float) -> void :
	if not _play and not _should_decay: return
	if noise == null:
		printerr("Noise resource missing in ", name)
		_play = false
		return

	_elasped_play_time += delta

	if _should_grow:
		noise.set_trauma(minf(_elasped_play_time / growth_time, 1))
		if _elasped_play_time >= growth_time:
			_should_grow = false
			_start_duration_countdown = true
			noise.set_trauma(1)
	else:
		noise.set_trauma(1)

	if not continuous:
		if _start_duration_countdown:
			if _elasped_play_time >= duration + growth_time:
				_should_decay = true
				_start_duration_countdown = false

	if _should_decay:
		_decay_countdown += delta
		noise.set_trauma(maxf(1 - (_decay_countdown / decay_time), 0))
		if _decay_countdown >= decay_time:
			noise.set_trauma(0)
			_play = false
			preview = false
			_should_decay = false
			_elasped_play_time = 0
			_decay_countdown = 0

	_noise_output = noise.get_noise_transform(delta)
	_phantom_camera_manager.noise_2d_emitted.emit(_noise_output, noise_emitter_layer)


func _set_layer(current_layers: int, layer_number: int, value: bool) -> int:
	var mask: int = current_layers


	if layer_number < 1 or layer_number > 20:
		printerr("Layer must be between 1 and 20.")
	else:
		if value:
			mask |= 1 << (layer_number - 1)
		else:
			mask &= ~ (1 << (layer_number - 1))

	return mask







func emit() -> void :
	if _play: _play = false
	_play = true


func is_emitting() -> bool:
	return _play


func stop(should_decay: bool = true) -> void :
	if should_decay:
		_should_decay = true
	else:
		_play = false


func toggle() -> void :
	_play = !_play







func set_noise(value: PhantomCameraNoise2D) -> void :
	noise = value
	update_configuration_warnings()


func get_noise() -> PhantomCameraNoise2D:
	return noise



func set_continuous(value: bool) -> void :
	continuous = value
	notify_property_list_changed()


func get_continuous() -> bool:
	return continuous



func set_growth_time(value: float) -> void :
	growth_time = value


func get_growth_time() -> float:
	return growth_time



func set_duration(value: float) -> void :
	duration = value
	if duration == 0:
		duration = 0.001


func get_duration() -> float:
	return duration



func set_decay_time(value: float) -> void :
	decay_time = value


func get_decay_time() -> float:
	return decay_time



func set_noise_emitter_layer(value: int) -> void :
	noise_emitter_layer = value


func set_noise_emitter_value(value: int, enabled: bool) -> void :
	noise_emitter_layer = _set_layer(noise_emitter_layer, value, enabled)


func get_noise_emitter_layer() -> int:
	return noise_emitter_layer
