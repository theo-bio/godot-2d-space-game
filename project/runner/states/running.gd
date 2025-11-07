extends State

## Running state - player is on the ground and moving forward.
## Can transition to Jumping or Ducking.

@onready var player: RunnerPlayerShip = owner


func enter(_msg: Dictionary = {}) -> void:
	# Ensure normal collision shape is active
	player.disable_duck_collision()
	player.stop_thruster_effect()


func physics_process(_delta: float) -> void:
	# Check for jump input
	if Input.is_action_just_pressed("runner_jump") and player.is_on_ground:
		_state_machine.transition_to("Jumping")
		return

	# Check for duck input
	if Input.is_action_pressed("runner_duck") and player.is_on_ground:
		_state_machine.transition_to("Ducking")
		return

	# If we leave the ground without jumping (e.g., running off edge), transition to jumping state
	if not player.is_on_ground:
		_state_machine.transition_to("Jumping")
