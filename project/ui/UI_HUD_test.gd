extends Node
## Test script to verify UI_HUD functionality.
## This can be attached to a scene to simulate the game state signals.

var current_score := 0
var high_score := 0
var game_active := false


func _ready() -> void:
	print("UI_HUD Test initialized. Press keys to test:")
	print("  SPACE - Start game / Retry after game over")
	print("  UP - Increment score by 10")
	print("  DOWN - Trigger game over")
	print("  R - Reset to initial state")

	# Initialize high score
	Events.high_score_updated.emit(high_score)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):  # Space key
		if not game_active:
			_start_game()
		else:
			# If in game over state, restart
			_start_game()

	if event.is_action_pressed("ui_up"):
		if game_active:
			_increment_score()

	if event.is_action_pressed("ui_down"):
		if game_active:
			_trigger_game_over()

	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		_reset()


func _start_game() -> void:
	print("Starting game...")
	game_active = true
	current_score = 0
	Events.game_started.emit()
	Events.score_updated.emit(current_score)


func _increment_score() -> void:
	current_score += 10
	print("Score: ", current_score)
	Events.score_updated.emit(current_score)

	# Update high score if needed
	if current_score > high_score:
		high_score = current_score
		Events.high_score_updated.emit(high_score)


func _trigger_game_over() -> void:
	print("Game Over! Final score: ", current_score)
	game_active = false
	Events.game_over.emit()


func _reset() -> void:
	print("Resetting to initial state...")
	game_active = false
	current_score = 0
	high_score = 0
	Events.high_score_updated.emit(high_score)
	Events.score_updated.emit(current_score)
	# Simulate returning to start state
	await get_tree().create_timer(0.1).timeout
	get_tree().reload_current_scene()
