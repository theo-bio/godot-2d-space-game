## Test script to verify SFX Manager functionality.
##
## This script can be attached to any node in the scene tree to test
## the sound effects system by emitting the appropriate Events signals.
## Press keys to test each sound effect:
## - J: Test jump sound
## - D: Test duck sound
## - K: Test death sound
extends Node


func _ready() -> void:
	print("SFX Test script loaded. Press J (jump), D (duck), or K (death) to test sounds.")


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_J:
				print("Testing jump sound...")
				Events.player_jumped.emit()
			KEY_D:
				print("Testing duck sound...")
				Events.player_ducked.emit()
			KEY_K:
				print("Testing death sound...")
				Events.player_died.emit()
