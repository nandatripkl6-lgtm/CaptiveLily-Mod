@icon("res://addons/phantom_camera/icons/phantom_camera_tween.svg")
class_name PhantomCameraTween
extends Resource







enum TransitionType{
	LINEAR = 0, 
	SINE = 1, 
	QUINT = 2, 
	QUART = 3, 
	QUAD = 4, 
	EXPO = 5, 
	ELASTIC = 6, 
	CUBIC = 7, 
	CIRC = 8, 
	BOUNCE = 9, 
	BACK = 10, 


}

enum EaseType{
	EASE_IN = 0, 
	EASE_OUT = 1, 
	EASE_IN_OUT = 2, 
	EASE_OUT_IN = 3, 
}


@export var duration: float = 1


@export var transition: TransitionType = TransitionType.LINEAR


@export var ease: EaseType = EaseType.EASE_IN_OUT
