extends Control
## Minimal HUD for the endless runner game mode.
## Displays score, high score, and game state prompts.

@onready var score_label: Label = $ScoreContainer/ScoreLabel
@onready var high_score_label: Label = $ScoreContainer/HighScoreLabel
@onready var start_prompt: Label = $StartPrompt
@onready var game_over_prompt: Label = $GameOverPrompt


func _ready() -> void:
	# Connect to Events signals
	Events.score_updated.connect(_on_score_updated)
	Events.high_score_updated.connect(_on_high_score_updated)
	Events.game_started.connect(_on_game_started)
	Events.game_over.connect(_on_game_over)

	# Initialize UI state (waiting for game to start)
	_show_start_state()


func _show_start_state() -> void:
	"""Show the start prompt and hide game over prompt."""
	start_prompt.visible = true
	game_over_prompt.visible = false
	score_label.text = "0"


func _on_score_updated(current_score: int) -> void:
	"""Update the current score display."""
	score_label.text = str(current_score)


func _on_high_score_updated(high_score: int) -> void:
	"""Update the high score display."""
	high_score_label.text = "High: " + str(high_score)


func _on_game_started() -> void:
	"""Hide the start prompt when game begins."""
	start_prompt.visible = false
	game_over_prompt.visible = false


func _on_game_over() -> void:
	"""Show the game over prompt."""
	start_prompt.visible = false
	game_over_prompt.visible = true
