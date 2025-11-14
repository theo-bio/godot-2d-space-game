# Dead state for the player ship. This state is entered when the player
# collides with an obstacle in runner mode or takes fatal damage.
# The ship stops responding to input and remains inactive.
extends PlayerState


func enter(_msg: Dictionary = {}) -> void:
	# Disable input handling
	ship.set_physics_process(false)
	ship.set_process_input(false)


func physics_process(_delta: float) -> void:
	# Do nothing - player is dead
	pass


func unhandled_input(_event: InputEvent) -> void:
	# Ignore all input in this state
	pass
