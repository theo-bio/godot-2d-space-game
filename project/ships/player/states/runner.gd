# State for endless runner mode with platformer-style controls.
# Features auto-run, variable jump height, fast-fall/duck, coyote time, and jump buffering.
extends PlayerState

# Configurable time windows for polish features (in seconds)
@export var coyote_time_window := 0.08  # 80ms - grace period after leaving ground
@export var jump_buffer_window := 0.12  # 120ms - grace period before landing

# Jump physics parameters
@export var jump_velocity := -500.0
@export var gravity := 980.0
@export var fast_fall_multiplier := 2.0
@export var jump_release_damping := 0.5  # How much to reduce upward velocity when jump is released
@export var auto_run_speed := 200.0

# Internal state tracking
var _coyote_timer := 0.0  # Time since leaving ground
var _jump_buffer_timer := 0.0  # Time since jump input while airborne
var _is_jump_held := false  # Whether jump button is currently held
var _jump_was_released := false  # Whether jump was released during this jump
var _was_on_floor := false  # Track floor state from previous frame

# Vertical velocity for platformer movement
var vertical_velocity := 0.0


func _ready() -> void:
	super()


func enter(_msg := {}) -> void:
	vertical_velocity = 0.0
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_is_jump_held = false
	_jump_was_released = false
	_was_on_floor = ship.is_on_floor()


func physics_process(delta: float) -> void:
	# Track whether we were on floor in previous frame
	var currently_on_floor := ship.is_on_floor()

	# Update coyote time timer
	if _was_on_floor and not currently_on_floor:
		# Just left the ground, start coyote time
		_coyote_timer = coyote_time_window
	elif currently_on_floor:
		# On ground, reset coyote timer
		_coyote_timer = 0.0
	else:
		# In air, count down coyote timer
		_coyote_timer = max(0.0, _coyote_timer - delta)

	# Update jump buffer timer
	if _jump_buffer_timer > 0.0:
		_jump_buffer_timer = max(0.0, _jump_buffer_timer - delta)

	# Check if buffered jump should be executed
	if currently_on_floor and _jump_buffer_timer > 0.0:
		_execute_jump()
		_jump_buffer_timer = 0.0

	# Apply gravity
	if not currently_on_floor:
		var gravity_multiplier = 1.0

		# Apply fast fall if down/duck is held
		if Input.is_action_pressed("fast_fall"):
			gravity_multiplier = fast_fall_multiplier
		# Apply variable jump - reduce upward velocity if jump released early
		elif vertical_velocity < 0.0 and not _is_jump_held and not _jump_was_released:
			vertical_velocity *= jump_release_damping
			_jump_was_released = true

		vertical_velocity += gravity * gravity_multiplier * delta
	else:
		# On ground, reset vertical velocity and jump state
		vertical_velocity = 0.0
		_jump_was_released = false

	# Auto-run forward (assuming right is forward in a runner)
	_parent.linear_velocity.x = auto_run_speed
	_parent.linear_velocity.y = vertical_velocity

	# Apply movement
	ship.set_velocity(_parent.linear_velocity)
	ship.move_and_slide()
	_parent.linear_velocity = ship.velocity

	# Update vertical velocity from physics engine (for collisions)
	vertical_velocity = ship.velocity.y

	# Store floor state for next frame
	_was_on_floor = currently_on_floor


func unhandled_input(event: InputEvent) -> void:
	_parent.unhandled_input(event)

	if event.is_echo():
		return

	# Track jump button state
	if event.is_action_pressed("jump"):
		_is_jump_held = true
		_attempt_jump()
	elif event.is_action_released("jump"):
		_is_jump_held = false


func _attempt_jump() -> void:
	"""Attempts to execute a jump, considering coyote time and jump buffering."""
	var currently_on_floor := ship.is_on_floor()

	# Can jump if on floor OR within coyote time window
	if currently_on_floor or _coyote_timer > 0.0:
		_execute_jump()
		_coyote_timer = 0.0  # Consume coyote time
	else:
		# In air and no coyote time - buffer the jump
		_jump_buffer_timer = jump_buffer_window


func _execute_jump() -> void:
	"""Executes a jump immediately."""
	vertical_velocity = jump_velocity
	_jump_was_released = false
