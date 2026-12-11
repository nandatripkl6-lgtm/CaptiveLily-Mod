@tool
@icon("res://addons/phantom_camera/icons/phantom_camera_camera_3d_resource.svg")
class_name Camera3DResource
extends Resource







@export_flags_3d_render var cull_mask: int = 1048575


@export_range(0, 1, 0.001, "hide_slider", "suffix:m") var h_offset: float = 0


@export_range(0, 1, 0.001, "hide_slider", "suffix:m") var v_offset: float = 0


enum ProjectionType{
	PERSPECTIVE = 0, 
	ORTHOGONAL = 1, 
	FRUSTUM = 2, 
}


@export var projection: ProjectionType = ProjectionType.PERSPECTIVE:
	set(value):
		projection = value
		notify_property_list_changed()
	get:
		return projection


@export_range(1, 179, 0.1, "degrees") var fov: float = 75


@export_range(0.001, 100, 0.001, "suffix:m", "or_greater") var size: float = 1


@export var frustum_offset: Vector2 = Vector2.ZERO


@export_range(0.001, 10, 0.001, "suffix:m", "or_greater") var near: float = 0.05


@export_range(0.01, 4000, 0.001, "suffix:m", "or_greater") var far: float = 4000


func _validate_property(property: Dictionary) -> void :
	if property.name == "fov" and not projection == ProjectionType.PERSPECTIVE:
		property.usage = PROPERTY_USAGE_NO_EDITOR

	if property.name == "size" and projection == ProjectionType.PERSPECTIVE:
		property.usage = PROPERTY_USAGE_NO_EDITOR

	if property.name == "frustum_offset" and not projection == ProjectionType.FRUSTUM:
		property.usage = PROPERTY_USAGE_NO_EDITOR
