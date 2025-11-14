# Autoloaded singleton that manages the game state, scoring, and high score persistence.
#
# Handles:
# - Current score calculation based on survival time and game speed
# - High score tracking and persistence using ConfigFile
# - Game speed progression
extends Node

# Path to the high score configuration file
const HIGH_SCORE_FILE := "user://high_score.cfg"
const CONFIG_SECTION := "game"
const HIGH_SCORE_KEY := "high_score"

# Current score for the active game session
var score: float = 0.0

# High score across all game sessions
var high_score: int = 0

# Current game speed multiplier (affects score rate)
var game_speed: float = 1.0

# Whether the game is currently active
var _is_game_active := false

# Configuration file for persistence
var _config_file: ConfigFile


func _ready() -> void:
	_config_file = ConfigFile.new()
	_load_high_score()

	# Connect to game state signals
	Events.game_started.connect(start_game)
	Events.player_died.connect(_on_game_over)


func _process(delta: float) -> void:
	if _is_game_active:
		# Score increases proportionally to game speed
		score += game_speed * delta * 10.0  # Multiplied by 10 for better visual feedback


# Called when a new game starts
func start_game() -> void:
	score = 0.0
	game_speed = 1.0
	_is_game_active = true


# Called when the game ends
func _on_game_over() -> void:
	if not _is_game_active:
		return

	_is_game_active = false

	# Emit game over signal
	Events.game_over.emit()

	# Check if we have a new high score
	var final_score := int(score)
	if final_score > high_score:
		high_score = final_score
		_save_high_score()


# Load the high score from the config file
func _load_high_score() -> void:
	var error := _config_file.load(HIGH_SCORE_FILE)

	if error == OK:
		high_score = _config_file.get_value(CONFIG_SECTION, HIGH_SCORE_KEY, 0)
	else:
		# File doesn't exist or couldn't be loaded, default to 0
		high_score = 0


# Save the high score to the config file
func _save_high_score() -> void:
	_config_file.set_value(CONFIG_SECTION, HIGH_SCORE_KEY, high_score)
	var error := _config_file.save(HIGH_SCORE_FILE)

	if error != OK:
		push_error("Failed to save high score: " + str(error))


# Get the current score as an integer for display
func get_current_score() -> int:
	return int(score)


# Reset the game manager (useful for testing or returning to main menu)
func reset() -> void:
	score = 0.0
	game_speed = 1.0
	_is_game_active = false
