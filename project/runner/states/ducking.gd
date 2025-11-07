extends State

## Ducking state - player is on the ground with reduced hitbox.
## Can transition to Running when duck is released, or Jumping if jump is pressed.

@onready var player: RunnerPlayerShip = owner


func enter(_msg: Dictionary = {}) -> void:
	# Enable ducking collision shape (smaller hitbox)
	player.enable_duck_collision()


func exit() -> void:
	# Restore normal collision shape when leaving ducking state
	player.disable_duck_collision()


func physics_process(_delta: float) -> void:
	# Check if duck input is released
	if not Input.is_action_pressed("runner_duck"):
		_state_machine.transition_to("Running")
		return

	# Allow jumping from ducking state
	if Input.is_action_just_pressed("runner_jump") and player.is_on_ground:
		_state_machine.transition_to("Jumping")
		return

	# If we somehow leave the ground while ducking (e.g., ground disappeared)
	if not player.is_on_ground:
		_state_machine.transition_to("FastFalling")
