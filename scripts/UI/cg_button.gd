extends TextureButton

@export var cgs: Array[Texture2D] = []



func _ready() -> void :
	if not cgs.is_empty():
		texture_normal = cgs[0]
