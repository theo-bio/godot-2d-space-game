# Game Manager singleton for the endless runner mode.
# Manages game state, score, and handles game over/restart logic.
extends Node

enum GameState {
	PLAYING,
	GAME_OVER
}

var current_state: GameState = GameState.PLAYING
var score: int = 0
var game_speed: float = 1.0

# Reference to the obstacle spawner (set by the runner scene)
var obstacle_spawner: Node = null


func _ready() -> void:
	Events.player_died.connect(_on_player_died)


func reset_game() -> void:
	"""Reset the game state for a new run."""
	current_state = GameState.PLAYING
	score = 0
	game_speed = 1.0


func _on_player_died() -> void:
	"""Handle player death - transition to game over state."""
	if current_state == GameState.GAME_OVER:
		return  # Already in game over state

	current_state = GameState.GAME_OVER

	# Stop the obstacle spawner if it exists
	if obstacle_spawner and obstacle_spawner.has_method("stop_spawning"):
		obstacle_spawner.stop_spawning()

	# Trigger explosion event for camera shake
	Events.explosion_occurred.emit()


func _input(event: InputEvent) -> void:
	"""Handle restart input when in game over state."""
	if current_state == GameState.GAME_OVER:
		if event.is_action_pressed("ui_accept"):
			restart_game()


func restart_game() -> void:
	"""Restart the game by reloading the current scene."""
	reset_game()
	get_tree().reload_current_scene()


func set_obstacle_spawner(spawner: Node) -> void:
	"""Set the reference to the obstacle spawner."""
	obstacle_spawner = spawner


func increase_score(amount: int) -> void:
	"""Increase the player's score."""
	if current_state == GameState.PLAYING:
		score += amount


func set_game_speed(speed: float) -> void:
	"""Set the game speed multiplier."""
	game_speed = speed
