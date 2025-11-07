# Global game manager that holds the current run state, including seed, score, and game speed.
# This is the single source of truth for game state during an endless runner session.
extends Node

# Current run seed for deterministic obstacle generation
var current_seed: int = 0

# Current player score
var current_score: int = 0

# Current game speed (base run speed)
var current_speed: float = 200.0

# Base speed that the game starts at
const BASE_SPEED: float = 200.0

# Maximum speed the game can reach
const MAX_SPEED: float = 600.0

# Speed increase rate per second
const SPEED_INCREASE_RATE: float = 5.0

# Time elapsed in current run
var run_time: float = 0.0

# Debug mode flag
var debug_mode: bool = false


func _ready() -> void:
	# Initialize with a random seed
	randomize()
	current_seed = randi()


# Starts a new run with optional seed
func start_new_run(seed: int = -1) -> void:
	if seed == -1:
		randomize()
		current_seed = randi()
	else:
		current_seed = seed

	current_score = 0
	current_speed = BASE_SPEED
	run_time = 0.0

	Events.run_started.emit(current_seed)


# Updates the game speed based on elapsed time
func update_game_speed(delta: float) -> void:
	run_time += delta

	# Gradually increase speed over time
	current_speed = min(BASE_SPEED + (run_time * SPEED_INCREASE_RATE), MAX_SPEED)


# Adds to the current score
func add_score(amount: int) -> void:
	current_score += amount
	Events.score_changed.emit(current_score)


# Resets the score
func reset_score() -> void:
	current_score = 0
	Events.score_changed.emit(current_score)


# Gets the current speed multiplier (for scaling difficulty)
func get_speed_multiplier() -> float:
	return current_speed / BASE_SPEED


# Toggles debug mode
func toggle_debug_mode() -> void:
	debug_mode = !debug_mode
