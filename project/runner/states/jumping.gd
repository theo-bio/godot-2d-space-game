extends State

## Jumping state - player is in the air moving upward.
## Supports variable jump height by holding the jump button.

@onready var player: RunnerPlayerShip = owner

var jump_hold_timer: float = 0.0


func enter(_msg: Dictionary = {}) -> void:
	# Apply initial jump impulse
	player.apply_jump_impulse()
	jump_hold_timer = 0.0

	# Start thruster effect
	player.start_thruster_effect()

	# Ensure normal collision shape is active (in case we jumped while ducking)
	player.disable_duck_collision()


func exit() -> void:
	# Stop thruster effect when leaving jump state
	player.stop_thruster_effect()


func physics_process(delta: float) -> void:
	# Variable jump: apply extra upward acceleration while holding jump button
	if Input.is_action_pressed("runner_jump") and jump_hold_timer < player.jump_hold_max_time and player.velocity.y < 0:
		player.apply_jump_hold_acceleration(delta)
		jump_hold_timer += delta

	# Check for duck input (initiates fast-fall)
	if Input.is_action_just_pressed("runner_duck"):
		_state_machine.transition_to("FastFalling")
		return

	# If moving downward and not ducking, we're falling normally
	if player.velocity.y >= 0:
		# Check if we've landed
		if player.is_on_ground:
			_state_machine.transition_to("Running")
