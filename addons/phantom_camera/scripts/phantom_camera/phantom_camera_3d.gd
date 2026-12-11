@tool
@icon("res://addons/phantom_camera/icons/phantom_camera_3d.svg")
class_name PhantomCamera3D
extends Node3D










const _constants = preload("res://addons/phantom_camera/scripts/phantom_camera/phantom_camera_constants.gd")







signal became_active


signal became_inactive


signal follow_target_changed


signal look_at_target_changed



signal dead_zone_changed


signal dead_zone_reached



signal tween_started



signal is_tweening




signal tween_interrupted(pcam_3d: PhantomCamera3D)



signal tween_completed


signal noise_emitted(noise_output: Transform3D)

signal physics_target_changed










enum FollowMode{
	NONE = 0, 
	GLUED = 1, 
	SIMPLE = 2, 
	GROUP = 3, 
	PATH = 4, 
	FRAMED = 5, 
	THIRD_PERSON = 6, 
}





enum LookAtMode{
	NONE = 0, 
	MIMIC = 1, 
	SIMPLE = 2, 
	GROUP = 3, 
}





enum InactiveUpdateMode{
	ALWAYS, 
	NEVER, 

}

enum FollowLockAxis{
	NONE = 0, 
	X = 1, 
	Y = 2, 
	Z = 3, 
	XY = 4, 
	XZ = 5, 
	YZ = 6, 
	XYZ = 7, 
}











@export var priority_override: bool = false:
	set(value):
		if Engine.is_editor_hint() and _has_valid_pcam_owner():
			if value == true:
				priority_override = value
				get_pcam_host_owner().pcam_priority_override(self)
			else:
				priority_override = value
				get_pcam_host_owner().pcam_priority_updated(self)
				get_pcam_host_owner().pcam_priority_override_disabled()
	get:
		return priority_override











@export var priority: int = 0:
	set = set_priority, 
	get = get_priority





@export var follow_mode: FollowMode = FollowMode.NONE:
	set(value):
		follow_mode = value

		if follow_mode == FollowMode.NONE:
			_should_follow = false
			top_level = false
			_is_parents_physics()
			notify_property_list_changed()
			return

		match follow_mode:
			FollowMode.PATH:
				if is_instance_valid(follow_path):
					_should_follow_checker()
			FollowMode.GROUP:
				_follow_targets_size_check()
			_:
				_should_follow_checker()

		if follow_mode == FollowMode.FRAMED:
			if _follow_framed_initial_set and follow_target:
				_follow_framed_initial_set = false
				dead_zone_changed.connect(_on_dead_zone_changed)
		else:
			if dead_zone_changed.is_connected(_on_dead_zone_changed):
				dead_zone_changed.disconnect(_on_dead_zone_changed)

		if follow_mode == FollowMode.THIRD_PERSON:
			top_level = false
		else:
			top_level = true

		notify_property_list_changed()
	get:
		return follow_mode




@export var follow_target: Node3D = null:
	set = set_follow_target, 
	get = get_follow_target


@export var follow_targets: Array[Node3D] = []:
	set = set_follow_targets, 
	get = get_follow_targets





@export var follow_path: Path3D = null:
	set = set_follow_path, 
	get = get_follow_path





@export var look_at_mode: LookAtMode = LookAtMode.NONE:
	set(value):
		look_at_mode = value

		if look_at_mode == LookAtMode.NONE:
			_should_look_at = false
			notify_property_list_changed()
			return

		if not look_at_mode == LookAtMode.GROUP:
			if look_at_target is Node3D:
				_should_look_at = true
		else:
			_look_at_targets_size_check()
		notify_property_list_changed()
	get:
		return look_at_mode




@export var look_at_target: Node3D = null:
	set = set_look_at_target, 
	get = get_look_at_target



@export var look_at_targets: Array[Node3D] = []:
	set = set_look_at_targets, 
	get = get_look_at_targets








@export var tween_resource: PhantomCameraTween = PhantomCameraTween.new():
	set = set_tween_resource, 
	get = get_tween_resource







@export var tween_on_load: bool = true:
	set = set_tween_on_load, 
	get = get_tween_on_load





@export var inactive_update_mode: InactiveUpdateMode = InactiveUpdateMode.ALWAYS:
	set = set_inactive_update_mode, 
	get = get_inactive_update_mode




@export var camera_3d_resource: Camera3DResource:
	set = set_camera_3d_resource, 
	get = get_camera_3d_resource


@export var attributes: CameraAttributes = null:
	set = set_attributes, 
	get = get_attributes


@export var environment: Environment = null:
	set = set_environment, 
	get = get_environment

@export_group("Follow Parameters")

@export var follow_offset: Vector3 = Vector3.ZERO:
	set = set_follow_offset, 
	get = get_follow_offset




@export var follow_damping: bool = false:
	set = set_follow_damping, 
	get = get_follow_damping





@export var follow_damping_value: Vector3 = Vector3(0.1, 0.1, 0.1):
	set = set_follow_damping_value, 
	get = get_follow_damping_value




@export var follow_axis_lock: FollowLockAxis = FollowLockAxis.NONE:
	set = set_follow_axis_lock, 
	get = get_follow_axis_lock
var _follow_axis_is_locked: bool = false
var _follow_axis_lock_value: Vector3 = Vector3.ZERO




@export var follow_distance: float = 1:
	set = set_follow_distance, 
	get = get_follow_distance








@export var auto_follow_distance: bool = false:
	set = set_auto_follow_distance, 
	get = get_auto_follow_distance






@export var auto_follow_distance_min: float = 1:
	set = set_auto_follow_distance_min, 
	get = get_auto_follow_distance_min


@export var auto_follow_distance_max: float = 5:
	set = set_auto_follow_distance_max, 
	get = get_auto_follow_distance_max









@export var auto_follow_distance_divisor: float = 10:
	set = set_auto_follow_distance_divisor, 
	get = get_auto_follow_distance_divisor

@export_subgroup("Dead Zones")





@export_range(0, 1) var dead_zone_width: float = 0:
	set(value):
		dead_zone_width = value
		dead_zone_changed.emit()
	get:
		return dead_zone_width






@export_range(0, 1) var dead_zone_height: float = 0:
	set(value):
		dead_zone_height = value
		dead_zone_changed.emit()
	get:
		return dead_zone_height



@export var show_viewfinder_in_play: bool = false




@export_subgroup("Spring Arm")


@export var spring_length: float = 1:
	set = set_spring_length, 
	get = get_spring_length


@export_flags_3d_physics var collision_mask: int = 1:
	set = set_collision_mask, 
	get = get_collision_mask


@export var shape: Shape3D = null:
	set = set_shape, 
	get = get_shape


@export var margin: float = 0.01:
	set = set_margin, 
	get = get_margin

@export_group("Look At Parameters")


@export var look_at_offset: Vector3 = Vector3.ZERO:
	set = set_look_at_offset, 
	get = get_look_at_offset




@export var look_at_damping: bool = false:
	set = set_look_at_damping, 
	get = get_look_at_damping





@export_range(0.0, 1.0, 0.001, "or_greater") var look_at_damping_value: float = 0.25:
	set = set_look_at_damping_value, 
	get = get_look_at_damping_value


@export_group("Noise")


@export var noise: PhantomCameraNoise3D:
	set = set_noise, 
	get = get_noise





@export var _preview_noise: bool = true:
	set(value):
		_preview_noise = value
		if not value:
			_transform_noise = Transform3D()



@export_flags_3d_render var noise_emitter_layer: int:
	set = set_noise_emitter_layer, 
	get = get_noise_emitter_layer





var _is_active: bool = false

var _is_third_person_follow: bool = false

var _should_follow: bool = false
var _follow_target_physics_based: bool = false
var _physics_interpolation_enabled: bool = false

var _has_multiple_follow_targets: bool = false
var _follow_targets_single_target_index: int = 0
var _follow_targets: Array[Node3D]

var _should_look_at: bool = false
var _look_at_target_physics_based: bool = false

var _has_multiple_look_at_targets: bool = false
var _look_at_targets_single_target_index: int = 0

var _tween_skip: bool = false

var _follow_velocity_ref: Vector3 = Vector3.ZERO

var _follow_framed_initial_set: bool = false
var _follow_framed_offset: Vector3

var _follow_spring_arm: SpringArm3D
var _has_follow_spring_arm: bool = false

var _current_rotation: Vector3

var _has_noise_resource: bool = false

var _transform_output: Transform3D
var _transform_noise: Transform3D


var _phantom_camera_manager: Node






var pcam_host_owner: PhantomCameraHost = null:
	set = set_pcam_host_owner, 
	get = get_pcam_host_owner

var tween_duration: float:
	set = set_tween_duration, 
	get = get_tween_duration
var tween_transition: PhantomCameraTween.TransitionType:
	set = set_tween_transition, 
	get = get_tween_transition
var tween_ease: PhantomCameraTween.EaseType:
	set = set_tween_ease, 
	get = get_tween_ease

var cull_mask: int:
	set = set_cull_mask, 
	get = get_cull_mask
var h_offset: float:
	set = set_h_offset, 
	get = get_h_offset
var v_offset: float:
	set = set_v_offset, 
	get = get_v_offset
var projection: Camera3DResource.ProjectionType:
	set = set_projection, 
	get = get_projection
var fov: float:
	set = set_fov, 
	get = get_fov
var size: float:
	set = set_size, 
	get = get_size
var frustum_offset: Vector2:
	set = set_frustum_offset, 
	get = get_frustum_offset
var far: float:
	set = set_far, 
	get = get_far
var near: float:
	set = set_near, 
	get = get_near

var viewport_position: Vector2






func _validate_property(property: Dictionary) -> void :



	if property.name == "follow_target":
		if follow_mode == FollowMode.NONE or \
		follow_mode == FollowMode.GROUP:
			property.usage = PROPERTY_USAGE_NO_EDITOR

	if property.name == "follow_path" and \
	follow_mode != FollowMode.PATH:
		property.usage = PROPERTY_USAGE_NO_EDITOR




	if follow_mode == FollowMode.NONE:
		match property.name:
			"follow_offset", \
			"follow_damping", \
			"follow_damping_value":
				property.usage = PROPERTY_USAGE_NO_EDITOR

	if property.name == "follow_offset":
		if follow_mode == FollowMode.PATH or \
		follow_mode == FollowMode.GLUED:
			property.usage = PROPERTY_USAGE_NO_EDITOR

	if property.name == "follow_damping_value" and not follow_damping:
		property.usage = PROPERTY_USAGE_NO_EDITOR

	if property.name == "follow_offset":
		if follow_mode == FollowMode.PATH:
			property.usage = PROPERTY_USAGE_NO_EDITOR

	if property.name == "follow_distance":
		if not follow_mode == FollowMode.FRAMED:
			if not follow_mode == FollowMode.GROUP or \
			auto_follow_distance:\
			property.usage = PROPERTY_USAGE_NO_EDITOR




	if property.name == "follow_targets" and \
	not follow_mode == FollowMode.GROUP:
		property.usage = PROPERTY_USAGE_NO_EDITOR

	if property.name == "auto_follow_distance" and \
	not follow_mode == FollowMode.GROUP:
		property.usage = PROPERTY_USAGE_NO_EDITOR

	if not auto_follow_distance or not follow_mode == FollowMode.GROUP:
		match property.name:
			"auto_follow_distance_min", \
			"auto_follow_distance_max", \
			"auto_follow_distance_divisor":
				property.usage = PROPERTY_USAGE_NO_EDITOR




	if not follow_mode == FollowMode.FRAMED:
		match property.name:
			"dead_zone_width", \
			"dead_zone_height", \
			"show_viewfinder_in_play":
				property.usage = PROPERTY_USAGE_NO_EDITOR




	if not follow_mode == FollowMode.THIRD_PERSON:
		match property.name:
			"spring_length", \
			"collision_mask", \
			"shape", \
			"margin":
				property.usage = PROPERTY_USAGE_NO_EDITOR




	if look_at_mode == LookAtMode.NONE:
		match property.name:
			"look_at_target", \
			"look_at_offset", \
			"look_at_damping", \
			"look_at_damping_value":
				property.usage = PROPERTY_USAGE_NO_EDITOR
	elif look_at_mode == LookAtMode.GROUP:
		match property.name:
			"look_at_target":
				property.usage = PROPERTY_USAGE_NO_EDITOR

	if property.name == "look_at_target":
		if look_at_mode == LookAtMode.NONE or \
		look_at_mode == LookAtMode.GROUP:
			property.usage = PROPERTY_USAGE_NO_EDITOR

	if property.name == "look_at_targets" and \
	not look_at_mode == LookAtMode.GROUP:
		property.usage = PROPERTY_USAGE_NO_EDITOR

	if property.name == "look_at_damping_value" and \
	not look_at_damping:
		property.usage = PROPERTY_USAGE_NO_EDITOR





func _enter_tree() -> void :
	_phantom_camera_manager = get_tree().root.get_node(_constants.PCAM_MANAGER_NODE_NAME)

	_phantom_camera_manager.pcam_added(self)

	if not _phantom_camera_manager.get_phantom_camera_hosts().is_empty():
		set_pcam_host_owner(_phantom_camera_manager.get_phantom_camera_hosts()[0])

	if not visibility_changed.is_connected(_check_visibility):
		visibility_changed.connect(_check_visibility)

	_should_follow_checker()
	if follow_mode == FollowMode.GROUP:
		_follow_targets_size_check()
	elif follow_mode == FollowMode.NONE:
		_is_parents_physics()












func _exit_tree() -> void :
	if is_instance_valid(_phantom_camera_manager):
		_phantom_camera_manager.pcam_removed(self)

	if _has_valid_pcam_owner():
		get_pcam_host_owner().pcam_removed_from_scene(self)

	if not follow_mode == FollowMode.GROUP:
		follow_targets = []


func _ready():
	match follow_mode:
		FollowMode.THIRD_PERSON:
			_is_third_person_follow = true
			if not Engine.is_editor_hint():
				if not is_instance_valid(_follow_spring_arm):
					_follow_spring_arm = SpringArm3D.new()
					_follow_spring_arm.top_level = true
					_follow_spring_arm.rotation = global_rotation
					_follow_spring_arm.spring_length = spring_length
					_follow_spring_arm.collision_mask = collision_mask
					if shape:
						_follow_spring_arm.shape = shape
					else:
						_follow_spring_arm.shape = _get_camera_shape()
					_follow_spring_arm.margin = margin
					_follow_spring_arm.add_excluded_object(follow_target)
					get_parent().add_child.call_deferred(_follow_spring_arm)
					reparent.call_deferred(_follow_spring_arm)



					await _follow_spring_arm.ready
					_follow_spring_arm.position = _get_target_position_offset() if is_instance_valid(follow_target) else global_position
					_follow_spring_arm.global_rotation = global_rotation
					_has_follow_spring_arm = true
		FollowMode.FRAMED:
			if not Engine.is_editor_hint():
				_follow_framed_offset = global_position - _get_target_position_offset()
				_current_rotation = global_rotation
		FollowMode.GROUP:
			_follow_targets_size_check()

	if not Engine.is_editor_hint():
		_preview_noise = true



	_transform_output = global_transform

	_phantom_camera_manager.noise_3d_emitted.connect(_noise_emitted)


func _process(delta: float) -> void :
	if _follow_target_physics_based or _is_active: return
	process_logic(delta)


func _physics_process(delta: float) -> void :
	if not _follow_target_physics_based or _is_active: return
	process_logic(delta)


func process_logic(delta: float) -> void :
	if _is_active:
		if _has_noise_resource and _preview_noise:
			_transform_noise = noise.get_noise_transform(delta)
	else:
		match inactive_update_mode:
			InactiveUpdateMode.NEVER: return



	if _should_follow:
		_follow(delta)
	else:
		_transform_output.origin = global_transform.origin

	if _should_look_at:
		_look_at(delta)
	else:
		_transform_output.basis = global_basis

	if _follow_axis_is_locked:
		match follow_axis_lock:
			FollowLockAxis.X:
				_transform_output.origin.x = _follow_axis_lock_value.x
			FollowLockAxis.Y:
				_transform_output.origin.y = _follow_axis_lock_value.y
			FollowLockAxis.Z:
				_transform_output.origin.z = _follow_axis_lock_value.z
			FollowLockAxis.XY:
				_transform_output.origin.x = _follow_axis_lock_value.x
				_transform_output.origin.y = _follow_axis_lock_value.y
			FollowLockAxis.XZ:
				_transform_output.origin.x = _follow_axis_lock_value.x
				_transform_output.origin.z = _follow_axis_lock_value.z
			FollowLockAxis.YZ:
				_transform_output.origin.y = _follow_axis_lock_value.y
				_transform_output.origin.z = _follow_axis_lock_value.z
			FollowLockAxis.XYZ:
				_transform_output.origin.x = _follow_axis_lock_value.x
				_transform_output.origin.y = _follow_axis_lock_value.y
				_transform_output.origin.z = _follow_axis_lock_value.z


func _follow(delta: float) -> void :
	var follow_position: Vector3

	var follow_target_node: Node3D = self

	match follow_mode:
		FollowMode.GLUED:
			follow_position = follow_target.global_position

		FollowMode.SIMPLE:
			follow_position = _get_target_position_offset()

		FollowMode.GROUP:
			if _has_multiple_follow_targets:
				var bounds: AABB = AABB(_follow_targets[0].global_position, Vector3.ZERO)
				for target in _follow_targets:
					bounds = bounds.expand(target.global_position)
				var distance: float
				if auto_follow_distance:
					distance = lerpf(auto_follow_distance_min, auto_follow_distance_max, bounds.get_longest_axis_size() / auto_follow_distance_divisor)
					distance = clampf(distance, auto_follow_distance_min, auto_follow_distance_max)
				else:
					distance = follow_distance

				follow_position = \
				bounds.get_center() + \
				follow_offset + \
				get_transform().basis.z * \
				Vector3(distance, distance, distance)
			else:
				follow_position = \
				follow_targets[_follow_targets_single_target_index].global_position + \
				follow_offset + \
				get_transform().basis.z * \
				Vector3(follow_distance, follow_distance, follow_distance)

		FollowMode.PATH:
			var path_position: Vector3 = follow_path.global_position
			follow_position = \
			follow_path.curve.get_closest_point(
					follow_target.global_position - path_position
				) + path_position

		FollowMode.FRAMED:
			if not Engine.is_editor_hint():
				if not _is_active || get_pcam_host_owner().get_trigger_pcam_tween():
					follow_position = _get_position_offset_distance()
					_interpolate_position(follow_position, delta)
					return

				viewport_position = get_viewport().get_camera_3d().unproject_position(_get_target_position_offset())
				var visible_rect_size: Vector2 = get_viewport().get_visible_rect().size
				viewport_position = viewport_position / visible_rect_size
				_current_rotation = global_rotation

				if _current_rotation != global_rotation:
					follow_position = _get_position_offset_distance()

				if _get_framed_side_offset() != Vector2.ZERO:
					var target_position: Vector3 = _get_target_position_offset() + _follow_framed_offset
					var glo_pos: Vector3

					if dead_zone_width == 0 || dead_zone_height == 0:
						if dead_zone_width == 0 && dead_zone_height != 0:
							glo_pos = _get_position_offset_distance()
							glo_pos.z = target_position.z
							follow_position = glo_pos
						elif dead_zone_width != 0 && dead_zone_height == 0:
							glo_pos = _get_position_offset_distance()
							glo_pos.x = target_position.x
							follow_position = glo_pos
						else:
							follow_position = _get_position_offset_distance()
					else:
						if _current_rotation != global_rotation:
							var opposite: float = sin( - global_rotation.x) * follow_distance + _get_target_position_offset().y
							glo_pos.y = _get_target_position_offset().y + opposite
							glo_pos.z = sqrt(pow(follow_distance, 2) - pow(opposite, 2)) + _get_target_position_offset().z
							glo_pos.x = global_position.x

							follow_position = glo_pos
							_current_rotation = global_rotation
						else:
							dead_zone_reached.emit()
							follow_position = target_position
				else:
					_follow_framed_offset = global_position - _get_target_position_offset()
					_current_rotation = global_rotation
					return
			else:
				follow_position = _get_position_offset_distance()
				var unprojected_position: Vector2 = _get_raw_unprojected_position()
				var viewport_width: float = get_viewport().size.x
				var viewport_height: float = get_viewport().size.y
				var camera_aspect: Camera3D.KeepAspect = get_viewport().get_camera_3d().keep_aspect
				var visible_rect_size: Vector2 = get_viewport().get_visible_rect().size

				unprojected_position = unprojected_position - visible_rect_size / 2
				if camera_aspect == Camera3D.KeepAspect.KEEP_HEIGHT:

					var aspect_ratio_scale: float = viewport_width / viewport_height
					unprojected_position.x = (unprojected_position.x / aspect_ratio_scale + 1) / 2
					unprojected_position.y = (unprojected_position.y + 1) / 2
				else:

					var aspect_ratio_scale: float = viewport_height / viewport_width
					unprojected_position.x = (unprojected_position.x + 1) / 2
					unprojected_position.y = (unprojected_position.y / aspect_ratio_scale + 1) / 2

				viewport_position = unprojected_position

		FollowMode.THIRD_PERSON:
			if not Engine.is_editor_hint():
				if not _has_follow_spring_arm: return
				follow_position = _get_target_position_offset()
				follow_target_node = _follow_spring_arm
			else:
				follow_position = _get_position_offset_distance()

	_interpolate_position(follow_position, delta, follow_target_node)


func _look_at(delta: float) -> void :
	match look_at_mode:
		LookAtMode.MIMIC:
			_interpolate_rotation(
				global_position - look_at_target.basis.z, 
				delta
			)

		LookAtMode.SIMPLE:
			_interpolate_rotation(
				look_at_target.global_position, 
				delta
			)

		LookAtMode.GROUP:
			if not _has_multiple_look_at_targets:
				_interpolate_rotation(
					look_at_targets[_look_at_targets_single_target_index].global_position, 
					delta
				)
			else:
				var bounds: AABB = AABB(look_at_targets[0].global_position, Vector3.ZERO)
				for node in look_at_targets:
					bounds = bounds.expand(node.global_position)
				_interpolate_rotation(
					bounds.get_center(), 
					delta
				)


func _get_target_position_offset() -> Vector3:
	return follow_target.global_position + follow_offset


func _get_position_offset_distance() -> Vector3:
	return _get_target_position_offset() + \
	transform.basis.z * Vector3(follow_distance, follow_distance, follow_distance)


func _set_follow_velocity(index: int, value: float) -> void :
	_follow_velocity_ref[index] = value


func _interpolate_position(target_position: Vector3, delta: float, camera_target: Node3D = self) -> void :
	if follow_damping:
		if not _is_third_person_follow:
			global_position = target_position
			for i in 3:
				_transform_output.origin[i] = _smooth_damp(
					global_position[i], 
					_transform_output.origin[i], 
					i, 
					_follow_velocity_ref[i], 
					_set_follow_velocity, 
					follow_damping_value[i], 
					delta
				)
		else:
			for i in 3:
				if _is_third_person_follow:
					camera_target.global_position[i] = _smooth_damp(
						target_position[i], 
						camera_target.global_position[i], 
						i, 
						_follow_velocity_ref[i], 
						_set_follow_velocity, 
						follow_damping_value[i], 
						delta
					)
					_transform_output.origin = global_position
					_transform_output.basis = global_basis
	else:
		camera_target.global_position = target_position
		_transform_output.origin = global_position


func _interpolate_rotation(target_trans: Vector3, delta: float) -> void :
	var direction: Vector3 = (target_trans - global_position + look_at_offset).normalized()
	var target_basis: Basis = Basis().looking_at(direction)
	var target_quat: Quaternion = target_basis.get_rotation_quaternion().normalized()
	if look_at_damping:
		var current_quat: Quaternion = quaternion.normalized()
		var damping_time: float = max(0.0001, look_at_damping_value)
		var t: float = min(1.0, delta / damping_time)

		var dot: float = current_quat.dot(target_quat)

		if dot < 0.0:
			target_quat = - target_quat
			dot = - dot

		dot = clampf(dot, -1.0, 1.0)

		var theta: float = acos(dot) * t
		var sin_theta: float = sin(theta)
		var sin_theta_total: float = sin(acos(dot))


		if sin_theta_total < 1e-05:
			return

		var ratio_a: float = cos(theta) - dot * sin_theta / sin_theta_total
		var ratio_b: float = sin_theta / sin_theta_total
		var output: Quaternion = current_quat * ratio_a + target_quat * ratio_b

		_transform_output.basis = Basis(output)
		quaternion = output
	else:
		_transform_output.basis = Basis(target_quat)
		quaternion = target_quat


func _smooth_damp(target_axis: float, self_axis: float, index: int, current_velocity: float, set_velocity: Callable, damping_time: float, delta: float) -> float:
	damping_time = maxf(0.0001, damping_time)
	var omega: float = 2 / damping_time
	var x: float = omega * delta
	var exponential: float = 1 / (1 + x + 0.48 * x * x + 0.235 * x * x * x)
	var diff: float = self_axis - target_axis
	var _target_axis: float = target_axis

	var max_change: float = INF * damping_time
	diff = clampf(diff, - max_change, max_change)
	target_axis = self_axis - diff

	var temp: float = (current_velocity + omega * diff) * delta
	set_velocity.call(index, (current_velocity - omega * temp) * exponential)
	var output: float = target_axis + (diff + temp) * exponential


	if (_target_axis - self_axis > 0.0) == (output > _target_axis):
		output = _target_axis
		set_velocity.call(index, (output - _target_axis) / delta)

	return output


func _get_raw_unprojected_position() -> Vector2:
	return get_viewport().get_camera_3d().unproject_position(follow_target.global_position + follow_offset)


func _on_dead_zone_changed() -> void :
	global_position = _get_position_offset_distance()


func _get_framed_side_offset() -> Vector2:
	var frame_out_bounds: Vector2

	if viewport_position.x < 0.5 - dead_zone_width / 2:

		frame_out_bounds.x = -1

	if viewport_position.y < 0.5 - dead_zone_height / 2:

		frame_out_bounds.y = 1

	if viewport_position.x > 0.5 + dead_zone_width / 2:

		frame_out_bounds.x = 1

	if viewport_position.y > 0.5001 + dead_zone_height / 2:

		frame_out_bounds.y = -1

	return frame_out_bounds


func _set_layer(current_layers: int, layer_number: int, value: bool) -> int:
	var mask: int = current_layers


	if layer_number < 1 or layer_number > 20:
		printerr("Render layer must be between 1 and 20.")
	else:
		if value:
			mask |= 1 << (layer_number - 1)
		else:
			mask &= ~ (1 << (layer_number - 1))

	return mask


func _has_valid_pcam_owner() -> bool:
	if not is_instance_valid(get_pcam_host_owner()): return false
	if not is_instance_valid(get_pcam_host_owner().camera_3d): return false
	return true


func _check_visibility() -> void :
	if not is_instance_valid(pcam_host_owner): return
	pcam_host_owner.refresh_pcam_list_priorty()


func _follow_target_tree_exiting(target: Node) -> void :
	if target == follow_target:
		_should_follow = false
	if _follow_targets.has(target):
		_follow_targets.erase(target)


func _should_follow_checker() -> void :
	if follow_mode == FollowMode.NONE:
		_should_follow = false
		return

	if not follow_mode == FollowMode.GROUP:
		if is_instance_valid(follow_target):
			_should_follow = true
		else:
			_should_follow = false


func _follow_targets_size_check() -> void :
	var targets_size: int = 0
	_follow_target_physics_based = false
	_follow_targets = []
	for i in follow_targets.size():
		if follow_targets[i] == null: continue
		if follow_targets[i].is_inside_tree():
			_follow_targets.append(follow_targets[i])
			targets_size += 1
			_follow_targets_single_target_index = i
			_check_physics_body(follow_targets[i])
			if not follow_targets[i].tree_exiting.is_connected(_follow_target_tree_exiting):
				follow_targets[i].tree_exiting.connect(_follow_target_tree_exiting.bind(follow_targets[i]))

	match targets_size:
		0:
			_should_follow = false
			_has_multiple_follow_targets = false
		1:
			_should_follow = true
			_has_multiple_follow_targets = false
		_:
			_should_follow = true
			_has_multiple_follow_targets = true


func _get_camera_shape() -> Shape3D:
	if not _has_valid_pcam_owner(): return

	var pyramid_shape_data = PhysicsServer3D.shape_get_data(
		get_pcam_host_owner().camera_3d.get_pyramid_shape_rid()
	)

	var shape = ConvexPolygonShape3D.new()
	shape.points = pyramid_shape_data

	return shape


func _look_at_target_tree_exiting(target: Node) -> void :
	if target == look_at_target:
		_should_look_at = false
	if look_at_targets.has(target):
		erase_look_at_targets(target)


func _look_at_targets_size_check() -> void :
	var targets_size: int = 0
	_look_at_target_physics_based = false

	for i in look_at_targets.size():
		if is_instance_valid(look_at_targets[i]):
			targets_size += 1
			_look_at_targets_single_target_index = i
			_check_physics_body(look_at_targets[i])
			if not look_at_targets[i].tree_exiting.is_connected(_look_at_target_tree_exiting):
				look_at_targets[i].tree_exiting.connect(_look_at_target_tree_exiting.bind(look_at_targets[i]))

	match targets_size:
		0:
			_should_look_at = false
			_has_multiple_look_at_targets = false
		1:
			_should_look_at = true
			_has_multiple_look_at_targets = false
		_:
			_should_look_at = true
			_has_multiple_look_at_targets = true


func _noise_emitted(emitter_noise_output: Transform3D, emitter_layer: int) -> void :
	if noise_emitter_layer & emitter_layer != 0:
		noise_emitted.emit(emitter_noise_output)


func _check_physics_body(target: Node3D) -> void :
	if target is PhysicsBody3D:

		if Engine.get_version_info().major == 4 and \
		Engine.get_version_info().minor < 4:
			if ProjectSettings.get_setting("phantom_camera/tips/show_jitter_tips"):
				print_rich("Following or Looking at a [b]PhysicsBody3D[/b] node will likely result in jitter - on lower physics ticks in particular.")
				print_rich("If possible, will recommend upgrading to Godot 4.4, as it has built-in support for 3D Physics Interpolation, which will mitigate this issue.")
				print_rich("Until then, try following the guide on the [url=https://phantom-camera.dev/support/faq#i-m-seeing-jitter-what-can-i-do]documentation site[/url] for better results.")
				print_rich("This tip can be disabled from within [code]Project Settings / Phantom Camera / Tips / Show Jitter Tips[/code]")
			return

		elif not ProjectSettings.get_setting("physics/common/physics_interpolation"):
			printerr("Physics Interpolation is disabled in the Project Settings, recommend enabling it to smooth out physics-based camera movement")
			print_rich("This tip can be disabled from within [code]Project Settings / Phantom Camera / Tips / Show Jitter Tips[/code]")
		_follow_target_physics_based = true
	else:
		_is_parents_physics(target)
	physics_target_changed.emit()


func _is_parents_physics(target: Node = self) -> void :
	var current_node: Node = target
	while current_node:
		current_node = current_node.get_parent()
		if not current_node is PhysicsBody3D: continue
		_follow_target_physics_based = true




























func get_transform_output() -> Transform3D:
	return _transform_output



func get_noise_transform() -> Transform3D:
	return _transform_noise




func emit_noise(value: Transform3D) -> void :
	noise_emitted.emit(value)






func set_tween_skip(caller: Node, value: bool) -> void :
	if is_instance_of(caller, PhantomCameraHost):
		_tween_skip = value
	else:
		printerr("Can only be called PhantomCameraHost class")

func get_tween_skip() -> bool:
	return _tween_skip





func set_pcam_host_owner(value: PhantomCameraHost) -> void :
	pcam_host_owner = value
	if is_instance_valid(pcam_host_owner):
		pcam_host_owner.pcam_added_to_scene(self)














func get_pcam_host_owner() -> PhantomCameraHost:
	return pcam_host_owner



func set_priority(value: int) -> void :
	priority = abs(value)
	if _has_valid_pcam_owner():
		get_pcam_host_owner().pcam_priority_updated(self)

func get_priority() -> int:
	return priority



func set_tween_resource(value: PhantomCameraTween) -> void :
	tween_resource = value


func get_tween_resource() -> PhantomCameraTween:
	return tween_resource



func set_tween_duration(value: float) -> void :
	tween_resource.duration = value


func get_tween_duration() -> float:
	return tween_resource.duration



func set_tween_transition(value: int) -> void :
	tween_resource.transition = value

func get_tween_transition() -> int:
	return tween_resource.transition



func set_tween_ease(value: int) -> void :
	tween_resource.ease = value

func get_tween_ease() -> int:
	return tween_resource.ease




func set_is_active(node: Node, value: bool) -> void :
	if node is PhantomCameraHost:
		_is_active = value
		if value:
			_should_follow_checker()
	else:
		printerr("PCams can only be set from the PhantomCameraHost")



func is_active() -> bool:
	return _is_active



func set_tween_on_load(value: bool) -> void :
	tween_on_load = value

func get_tween_on_load() -> bool:
	return tween_on_load





func get_follow_mode() -> int:
	return follow_mode



func set_follow_target(value: Node3D) -> void :
	if follow_mode == FollowMode.NONE or follow_mode == FollowMode.GROUP: return
	if follow_target == value: return
	follow_target = value
	_follow_target_physics_based = false
	if is_instance_valid(value):
		if follow_mode == FollowMode.PATH:
			if is_instance_valid(follow_path):
				_should_follow = true
			else:
				_should_follow = false
		else:
			_should_follow = true
		_check_physics_body(value)
		if not follow_target.tree_exiting.is_connected(_follow_target_tree_exiting):
			follow_target.tree_exiting.connect(_follow_target_tree_exiting.bind(follow_target))
	else:
		if not follow_mode == FollowMode.GROUP:
			_should_follow = false
	follow_target_changed.emit()
	notify_property_list_changed()

func erase_follow_target() -> void :
	follow_target = null

func get_follow_target() -> Node3D:
	return follow_target



func set_follow_path(value: Path3D) -> void :
	follow_path = value
	if is_instance_valid(follow_path):
		_should_follow_checker()
	else:
		_should_follow = false


func erase_follow_path() -> void :
	follow_path = null


func get_follow_path() -> Path3D:
	return follow_path



func set_follow_targets(value: Array[Node3D]) -> void :
	if not follow_mode == FollowMode.GROUP: return
	if follow_targets == value: return
	follow_targets = value
	_follow_targets_size_check()



func append_follow_targets(value: Node3D) -> void :
	if not is_instance_valid(value):
		printerr(value, " is not a valid Node3D instance")
		return

	if not follow_targets.has(value):
		follow_targets.append(value)
		_follow_targets_size_check()
	else:
		printerr(value, " is already part of Follow Group")


func append_follow_targets_array(value: Array[Node3D]) -> void :
	for target in value:
		if not is_instance_valid(target): continue
		if not follow_targets.has(target):
			follow_targets.append(target)
			_follow_targets_size_check()
		else:
			printerr(value, " is already part of Follow Group")


func erase_follow_targets(value: Node3D) -> void :
	follow_targets.erase(value)
	_follow_targets_size_check()



func get_follow_targets() -> Array[Node3D]:
	return follow_targets



func set_follow_offset(value: Vector3) -> void :
	follow_offset = value


func get_follow_offset() -> Vector3:
	return follow_offset



func set_follow_damping(value: bool) -> void :
	follow_damping = value
	notify_property_list_changed()


func get_follow_damping() -> bool:
	return follow_damping



func set_follow_damping_value(value: Vector3) -> void :

	if value.x < 0: value.x = 0
	elif value.y < 0: value.y = 0
	elif value.z < 0: value.z = 0
	follow_damping_value = value


func get_follow_damping_value() -> Vector3:
	return follow_damping_value



func set_follow_distance(value: float) -> void :
	follow_distance = value


func get_follow_distance() -> float:
	return follow_distance



func set_auto_follow_distance(value: bool) -> void :
	auto_follow_distance = value
	notify_property_list_changed()


func get_auto_follow_distance() -> bool:
	return auto_follow_distance



func set_auto_follow_distance_min(value: float) -> void :
	auto_follow_distance_min = value


func get_auto_follow_distance_min() -> float:
	return auto_follow_distance_min



func set_auto_follow_distance_max(value: float) -> void :
	auto_follow_distance_max = value

func get_auto_follow_distance_max() -> float:
	return auto_follow_distance_max



func set_auto_follow_distance_divisor(value: float) -> void :
	auto_follow_distance_divisor = value


func get_auto_follow_distance_divisor() -> float:
	return auto_follow_distance_divisor




func set_third_person_rotation(value: Vector3) -> void :
	_follow_spring_arm.rotation = value



func get_third_person_rotation() -> Vector3:
	return _follow_spring_arm.rotation




func set_third_person_rotation_degrees(value: Vector3) -> void :
	_follow_spring_arm.rotation_degrees = value



func get_third_person_rotation_degrees() -> Vector3:
	return _follow_spring_arm.rotation_degrees




func set_third_person_quaternion(value: Quaternion) -> void :
	_follow_spring_arm.quaternion = value



func get_third_person_quaternion() -> Quaternion:
	return _follow_spring_arm.quaternion



func set_spring_length(value: float) -> void :
	follow_distance = value
	if is_instance_valid(_follow_spring_arm):
		_follow_spring_arm.spring_length = value



func get_spring_length() -> float:
	return follow_distance




func set_collision_mask(value: int) -> void :
	collision_mask = value
	if is_instance_valid(_follow_spring_arm):
		_follow_spring_arm.collision_mask = collision_mask



func set_collision_mask_value(value: int, enabled: bool) -> void :
	collision_mask = _set_layer(collision_mask, value, enabled)
	if is_instance_valid(_follow_spring_arm):
		_follow_spring_arm.collision_mask = collision_mask



func get_collision_mask() -> int:
	return collision_mask




func set_shape(value: Shape3D) -> void :
	shape = value
	if is_instance_valid(_follow_spring_arm):
		if shape:
			_follow_spring_arm.shape = shape
		else:
			_follow_spring_arm.shape = _get_camera_shape()


func get_shape() -> Shape3D:
	return shape




func set_margin(value: float) -> void :
	margin = value
	if is_instance_valid(_follow_spring_arm):
		_follow_spring_arm.margin = margin



func get_margin() -> float:
	return margin





func get_look_at_mode() -> int:
	return look_at_mode



func set_look_at_target(value: Node3D) -> void :
	if look_at_mode == LookAtMode.NONE: return
	if look_at_target == value: return
	look_at_target = value
	if not look_at_mode == LookAtMode.GROUP:
		if is_instance_valid(look_at_target):
			_should_look_at = true
			_check_physics_body(value)
			if not look_at_target.tree_exiting.is_connected(_look_at_target_tree_exiting):
				look_at_target.tree_exiting.connect(_look_at_target_tree_exiting.bind(look_at_target))
		else:
			_should_look_at = false
	elif look_at_targets.size() == 0:
		_should_look_at = false

	look_at_target_changed.emit()
	notify_property_list_changed()


func get_look_at_target() -> Node3D:
	return look_at_target



func set_look_at_targets(value: Array[Node3D]) -> void :
	if not look_at_mode == LookAtMode.GROUP: return
	if look_at_targets == value: return
	look_at_targets = value

	_look_at_targets_size_check()
	notify_property_list_changed()


func append_look_at_target(value: Node3D) -> void :
	if not is_instance_valid(value):
		printerr(value, "is an invalid Node3D instance")
		return

	if not look_at_targets.has(value):
		look_at_targets.append(value)
		_look_at_targets_size_check()
	else:
		printerr(value, " is already part of Look At Group")



func append_look_at_targets_array(value: Array[Node3D]) -> void :
	for val in value:
		if not is_instance_valid(val): continue
		if not look_at_targets.has(val):
			look_at_targets.append(val)
			_look_at_targets_size_check()
		else:
			printerr(val, " is already part of Look At Group")


func erase_look_at_targets(value: Node3D) -> void :
	if look_at_targets.has(value):
		look_at_targets.erase(value)
		_look_at_targets_size_check()
	else:
		printerr(value, " is not part of Look At Group")




func erase_look_at_targets_member(value: Node3D) -> void :
	printerr("erase_look_at_targets_member is deprecated, use erase_look_at_targets instead")
	erase_look_at_targets(value)


func get_look_at_targets() -> Array[Node3D]:
	return look_at_targets



func set_look_at_offset(value: Vector3) -> void :
	look_at_offset = value


func get_look_at_offset() -> Vector3:
	return look_at_offset



func set_look_at_damping(value: bool) -> void :
	look_at_damping = value
	notify_property_list_changed()


func get_look_at_damping() -> bool:
	return look_at_damping



func set_look_at_damping_value(value: float) -> void :
	look_at_damping_value = value


func get_look_at_damping_value() -> float:
	return look_at_damping_value


func set_follow_axis_lock(value: FollowLockAxis) -> void :
	follow_axis_lock = value


	if not is_node_ready(): await ready


	if value != FollowLockAxis.NONE and not Engine.is_editor_hint():
		_follow_axis_is_locked = true
		match value:
			FollowLockAxis.X:
				_follow_axis_lock_value.x = _transform_output.origin.x
			FollowLockAxis.Y:
				_follow_axis_lock_value.y = _transform_output.origin.y
			FollowLockAxis.Z:
				_follow_axis_lock_value.z = _transform_output.origin.z
			FollowLockAxis.XY:
				_follow_axis_lock_value.x = _transform_output.origin.x
				_follow_axis_lock_value.y = _transform_output.origin.y
			FollowLockAxis.XZ:
				_follow_axis_lock_value.x = _transform_output.origin.x
				_follow_axis_lock_value.z = _transform_output.origin.z
			FollowLockAxis.YZ:
				_follow_axis_lock_value.y = _transform_output.origin.y
				_follow_axis_lock_value.z = _transform_output.origin.z
			FollowLockAxis.XYZ:
				_follow_axis_lock_value.x = _transform_output.origin.x
				_follow_axis_lock_value.y = _transform_output.origin.y
				_follow_axis_lock_value.z = _transform_output.origin.z
	else:
		_follow_axis_is_locked = false

func get_follow_axis_lock() -> FollowLockAxis:
	return follow_axis_lock



func set_noise(value: PhantomCameraNoise3D) -> void :
	noise = value
	if value != null:
		_has_noise_resource = true
		noise.set_trauma(1)
	else:
		_has_noise_resource = false
		_transform_noise = Transform3D()

func get_noise() -> PhantomCameraNoise3D:
	return noise



func set_noise_emitter_layer(value: int) -> void :
	noise_emitter_layer = value


func set_noise_emitter_layer_value(value: int, enabled: bool) -> void :
	noise_emitter_layer = _set_layer(noise_emitter_layer, value, enabled)


func get_noise_emitter_layer() -> int:
	return noise_emitter_layer



func set_inactive_update_mode(value: int) -> void :
	inactive_update_mode = value


func get_inactive_update_mode() -> int:
	return inactive_update_mode



func set_camera_3d_resource(value: Camera3DResource) -> void :
	camera_3d_resource = value


func get_camera_3d_resource() -> Camera3DResource:
	return camera_3d_resource





func set_cull_mask(value: int) -> void :
	camera_3d_resource.cull_mask = value
	if _is_active: get_pcam_host_owner().camera_3d.cull_mask = value




func set_cull_mask_value(layer_number: int, value: bool) -> void :
	var mask: int = _set_layer(get_cull_mask(), layer_number, value)
	camera_3d_resource.cull_mask = mask
	if _is_active: get_pcam_host_owner().camera_3d.cull_mask = mask


func get_cull_mask() -> int:
	return camera_3d_resource.cull_mask



func set_environment(value: Environment):
	environment = value


func get_environment() -> Environment:
	return environment



func set_attributes(value: CameraAttributes):
	attributes = value


func get_attributes() -> CameraAttributes:
	return attributes





func set_h_offset(value: float) -> void :
	camera_3d_resource.h_offset = value
	if _is_active: get_pcam_host_owner().camera_3d.h_offset = value


func get_h_offset() -> float:
	return camera_3d_resource.h_offset





func set_v_offset(value: float) -> void :
	camera_3d_resource.v_offset = value
	if _is_active: get_pcam_host_owner().camera_3d.v_offset = value


func get_v_offset() -> float:
	return camera_3d_resource.v_offset





func set_projection(value: int) -> void :
	camera_3d_resource.projection = value
	if _is_active: get_pcam_host_owner().camera_3d.projection = value


func get_projection() -> int:
	return camera_3d_resource.projection





func set_fov(value: float) -> void :
	camera_3d_resource.fov = value
	if _is_active: get_pcam_host_owner().camera_3d.fov = value


func get_fov() -> float:
	return camera_3d_resource.fov





func set_size(value: float) -> void :
	camera_3d_resource.size = value
	if _is_active: get_pcam_host_owner().camera_3d.size = value


func get_size() -> float:
	return camera_3d_resource.size





func set_frustum_offset(value: Vector2) -> void :
	camera_3d_resource.frustum_offset = value
	if _is_active: get_pcam_host_owner().camera_3d.frustum_offset = value


func get_frustum_offset() -> Vector2:
	return camera_3d_resource.frustum_offset





func set_near(value: float) -> void :
	camera_3d_resource.near = value
	if _is_active: get_pcam_host_owner().camera_3d.near = value


func get_near() -> float:
	return camera_3d_resource.near





func set_far(value: float) -> void :
	camera_3d_resource.far = value
	if _is_active: get_pcam_host_owner().camera_3d.far = value


func get_far() -> float:
	return camera_3d_resource.far


func get_follow_target_physics_based() -> bool:
	return _follow_target_physics_based


func get_class() -> String:
	return "PhantomCamera3D"


func is_class(value) -> bool:
	return value == "PhantomCamera3D"
