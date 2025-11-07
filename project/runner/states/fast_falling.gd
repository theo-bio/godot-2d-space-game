extends State

## FastFalling state - player is in the air and falling quickly.
## Triggered by pressing duck while airborne.

@onready var player: RunnerPlayerShip = owner


func enter(_msg: Dictionary = {}) -> void:
	# Start thruster effect for fast-fall
	player.start_thruster_effect()

	# Ensure normal collision shape is active
	player.disable_duck_collision()


func exit() -> void:
	# Stop thruster effect when landing or changing state
	player.stop_thruster_effect()


func physics_process(delta: float) -> void:
	# Apply additional downward gravity for fast-fall
	player.apply_fast_fall_gravity(delta)

	# Check if we've landed
	if player.is_on_ground:
		# If duck is still held, transition to ducking state
		if Input.is_action_pressed("runner_duck"):
			_state_machine.transition_to("Ducking")
		else:
			_state_machine.transition_to("Running")
