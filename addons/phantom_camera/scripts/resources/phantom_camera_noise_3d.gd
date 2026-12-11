@tool
@icon("res://addons/phantom_camera/icons/phantom_camera_noise_resource.svg")
class_name PhantomCameraNoise3D
extends Resource











@export_range(0, 100, 0.001, "or_greater") var amplitude: float = 10:
	set = set_amplitude, 
	get = get_amplitude



@export_range(0, 10, 0.001, "or_greater") var frequency: float = 0.2:
	set = set_frequency, 
	get = get_frequency



@export var randomize_noise_seed: bool = true:
	set = set_randomize_noise_seed, 
	get = get_randomize_noise_seed



@export var noise_seed: int = 0:
	set = set_noise_seed, 
	get = get_noise_seed


@export var rotational_noise: bool = true:
	set = set_rotational_noise, 
	get = get_rotational_noise



@export var positional_noise: bool = false:
	set = set_positional_noise, 
	get = get_positional_noise

@export_group("Rotational Multiplier")


@export_range(0, 1, 0.001, "or_greater") var rotational_multiplier_x: float = 1:
	set = set_rotational_multiplier_x, 
	get = get_rotational_multiplier_x



@export_range(0, 1, 0.001, "or_greater") var rotational_multiplier_y: float = 1:
	set = set_rotational_multiplier_y, 
	get = get_rotational_multiplier_y



@export_range(0, 1, 0.001, "or_greater") var rotational_multiplier_z: float = 1:
	set = set_rotational_multiplier_z, 
	get = get_rotational_multiplier_z

@export_group("Positional Multiplier")



@export_range(0, 1, 0.001, "or_greater") var positional_multiplier_x: float = 1:
	set = set_positional_multiplier_x, 
	get = get_positional_multiplier_x




@export_range(0, 1, 0.001, "or_greater") var positional_multiplier_y: float = 1:
	set = set_positional_multiplier_y, 
	get = get_positional_multiplier_y




@export_range(0, 1, 0.001, "or_greater") var positional_multiplier_z: float = 1:
	set = set_positional_multiplier_z, 
	get = get_positional_multiplier_z





var _noise_algorithm: FastNoiseLite = FastNoiseLite.new()

var _noise_rotational_multiplier: Vector3 = Vector3(
	rotational_multiplier_x, 
	rotational_multiplier_y, 
	rotational_multiplier_z, 
)

var _noise_positional_multiplier: Vector3 = Vector3(
	positional_multiplier_x, 
	positional_multiplier_y, 
	positional_multiplier_z, 
)

var _trauma: float = 0.0:
	set(value):
		_trauma = value
		if _trauma == 0.0:
			_noise_time = 0.0

var _noise_time: float = 0.0





func _init():
	_noise_algorithm.noise_type = FastNoiseLite.TYPE_PERLIN

	if randomize_noise_seed: _noise_algorithm.seed = randi()
	_noise_algorithm.frequency = frequency


func _validate_property(property: Dictionary) -> void :
	if randomize_noise_seed and property.name == "noise_seed":
		property.usage = PROPERTY_USAGE_NO_EDITOR

	if not rotational_noise:
		match property.name:
			"rotational_multiplier_x", \
			"rotational_multiplier_y", \
			"rotational_multiplier_z":
				property.usage = PROPERTY_USAGE_NO_EDITOR

	if not positional_noise:
		match property.name:
			"positional_multiplier_x", \
			"positional_multiplier_y", \
			"positional_multiplier_z":
				property.usage = PROPERTY_USAGE_NO_EDITOR


func _get_noise_from_seed(noise_seed: int) -> float:
	return _noise_algorithm.get_noise_2d(noise_seed, _noise_time) * amplitude


func set_trauma(value: float) -> void :
	_trauma = value





func get_noise_transform(delta: float) -> Transform3D:
	var output_rotation: Vector3 = Vector3.ZERO
	var output_position: Vector3 = Vector3.ZERO
	_noise_time += delta
	_trauma = maxf(_trauma, 0.0)

	for i in 3:
		if rotational_noise:
			output_rotation[i] = deg_to_rad(
				_noise_rotational_multiplier[i] * pow(_trauma, 2) * _get_noise_from_seed(i + noise_seed)
			)

		if positional_noise:
			output_position[i] += _noise_positional_multiplier[i] / 10 * \
			pow(_trauma, 2) * _get_noise_from_seed(i + noise_seed)

	return Transform3D(Quaternion.from_euler(output_rotation), output_position)


func reset_noise_time() -> void :
	_noise_time = 0






func set_amplitude(value: float) -> void :
	amplitude = value


func get_amplitude() -> float:
	return amplitude



func set_frequency(value: float) -> void :
	frequency = value
	_noise_algorithm.frequency = value


func get_frequency() -> float:
	return frequency



func set_randomize_noise_seed(value: int) -> void :
	randomize_noise_seed = value
	if value: _noise_algorithm.seed = randi()
	notify_property_list_changed()


func get_randomize_noise_seed() -> int:
	return randomize_noise_seed



func set_noise_seed(value: int) -> void :
	noise_seed = value


func get_noise_seed() -> int:
	return noise_seed



func set_positional_noise(value: bool) -> void :
	positional_noise = value
	notify_property_list_changed()


func get_positional_noise() -> bool:
	return positional_noise



func set_rotational_noise(value: bool) -> void :
	rotational_noise = value
	notify_property_list_changed()


func get_rotational_noise() -> bool:
	return rotational_noise



func set_positional_multiplier_x(value: float) -> void :
	positional_multiplier_x = value
	_noise_positional_multiplier.x = value


func get_positional_multiplier_x() -> float:
	return positional_multiplier_x



func set_positional_multiplier_y(value: float) -> void :
	positional_multiplier_y = value
	_noise_positional_multiplier.y = value


func get_positional_multiplier_y() -> float:
	return positional_multiplier_y



func set_positional_multiplier_z(value: float) -> void :
	positional_multiplier_z = value
	_noise_positional_multiplier.z = value


func get_positional_multiplier_z() -> float:
	return positional_multiplier_z



func set_rotational_multiplier_x(value: float) -> void :
	rotational_multiplier_x = value
	_noise_rotational_multiplier.x = value


func get_rotational_multiplier_x() -> float:
	return rotational_multiplier_x



func set_rotational_multiplier_y(value: float) -> void :
	rotational_multiplier_y = value
	_noise_rotational_multiplier.y = value


func get_rotational_multiplier_y() -> float:
	return rotational_multiplier_y



func set_rotational_multiplier_z(value: float) -> void :
	rotational_multiplier_z = value
	_noise_rotational_multiplier.z = value


func get_rotational_multiplier_z() -> float:
	return rotational_multiplier_z
