# Simple asteroid obstacle for the endless runner mode.
# Placed on the obstacles physics layer (layer 6).
extends StaticBody2D


@export var rotation_speed := 0.5


func _process(delta: float) -> void:
	rotation += rotation_speed * delta
