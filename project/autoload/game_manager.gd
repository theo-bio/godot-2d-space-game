extends Node
# Autoloaded singleton that manages the endless runner game state
# Responsible for tracking score, speed, and game progression

# Game state signals
signal game_started
signal game_over
signal score_changed(new_score: int)
signal speed_changed(new_speed: float)

# Game state variables
var current_score: int = 0
var current_speed: float = 300.0  # Base scrolling speed in pixels/second
var is_game_active: bool = false

# Game configuration
const BASE_SPEED: float = 300.0
const MAX_SPEED: float = 800.0
const SPEED_INCREMENT: float = 10.0  # Speed increase per score milestone
const SCORE_FOR_SPEED_INCREASE: int = 100


func _ready() -> void:
	reset_game()


# Start a new game
func start_game() -> void:
	reset_game()
	is_game_active = true
	game_started.emit()


# End the current game
func end_game() -> void:
	is_game_active = false
	game_over.emit()


# Reset game state to initial values
func reset_game() -> void:
	current_score = 0
	current_speed = BASE_SPEED
	is_game_active = false


# Add to the player's score
func add_score(points: int) -> void:
	if not is_game_active:
		return

	var old_score = current_score
	current_score += points
	score_changed.emit(current_score)

	# Increase speed based on score milestones
	var old_milestone = old_score / SCORE_FOR_SPEED_INCREASE
	var new_milestone = current_score / SCORE_FOR_SPEED_INCREASE

	if new_milestone > old_milestone:
		increase_speed()


# Increase the game speed
func increase_speed() -> void:
	current_speed = min(current_speed + SPEED_INCREMENT, MAX_SPEED)
	speed_changed.emit(current_speed)


# Get the current score
func get_score() -> int:
	return current_score


# Get the current speed
func get_speed() -> float:
	return current_speed


# Check if the game is currently active
func is_active() -> bool:
	return is_game_active
