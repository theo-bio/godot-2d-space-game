extends CharacterBody2D
class_name RunnerPlayerShip

## Player ship for the endless runner game mode.
## Automatically moves right with jump, duck, and fast-fall mechanics.

# Exported physics parameters for easy tuning
@export var base_speed: float = 240.0  # Constant horizontal velocity (px/s)
@export var gravity: float = 1800.0  # Base gravity (px/s²)
@export var jump_impulse: float = 640.0  # Initial upward velocity on jump (px/s)
@export var jump_hold_acceleration: float = 1600.0  # Extra upward acceleration while holding jump
@export var jump_hold_max_time: float = 0.22  # Maximum time jump can be extended (seconds)
@export var fast_fall_gravity: float = 2200.0  # Additional downward acceleration during fast-fall (px/s²)

# References to child nodes
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var duck_collision_shape: CollisionShape2D = $DuckCollisionShape2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var thruster_trail: CPUParticles2D = $VFX/ThrusterTrail
@onready var state_machine: StateMachine = $StateMachine

# State tracking
var is_on_ground: bool = false
var is_ducking: bool = false

# Original collision shape size for ducking calculations
var original_collision_shape: Shape2D


func _ready() -> void:
	original_collision_shape = collision_shape.shape


func _physics_process(delta: float) -> void:
	# Constant horizontal movement to the right
	velocity.x = base_speed

	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Move and slide
	move_and_slide()

	# Update ground detection
	is_on_ground = is_on_floor()


## Switch to ducking collision shape (smaller hitbox)
func enable_duck_collision() -> void:
	collision_shape.disabled = true
	duck_collision_shape.disabled = false
	is_ducking = true


## Switch back to normal collision shape
func disable_duck_collision() -> void:
	collision_shape.disabled = false
	duck_collision_shape.disabled = true
	is_ducking = false


## Apply jump impulse (initial jump velocity)
func apply_jump_impulse() -> void:
	velocity.y = -jump_impulse


## Apply additional upward acceleration for variable jump height
func apply_jump_hold_acceleration(delta: float) -> void:
	velocity.y -= jump_hold_acceleration * delta


## Apply additional downward gravity for fast-fall
func apply_fast_fall_gravity(delta: float) -> void:
	velocity.y += fast_fall_gravity * delta


## Start thruster visual effect
func start_thruster_effect() -> void:
	thruster_trail.emitting = true


## Stop thruster visual effect
func stop_thruster_effect() -> void:
	thruster_trail.emitting = false
