extends Node2D

func _ready() -> void :
	$Dust.emitting = true
	$Spark.emitting = true

func _on_dust_finished() -> void :
	queue_free()
